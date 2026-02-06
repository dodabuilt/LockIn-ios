import AuthenticationServices
import Foundation
import Supabase

/// Handles Apple Sign-In + Supabase authentication.
@MainActor @Observable
public final class AuthService {
    public private(set) var isAuthenticated = false
    public private(set) var isLoading = false
    public private(set) var currentUserID: String?

    private let client: SupabaseClient
    private var currentNonce: String?

    public init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: AppConstants.supabaseURL)!,
            supabaseKey: AppConstants.supabaseAnonKey
        )
    }

    // MARK: - Session Management

    public func checkExistingSession() async {
        if AppEnvironment.isMockMode {
            // Auto-authenticate in mock mode
            currentUserID = MockData.user.id
            isAuthenticated = true
            return
        }
        do {
            let session = try await client.auth.session
            currentUserID = session.user.id.uuidString
            isAuthenticated = true
        } catch {
            // No existing session — expected on first launch
            isAuthenticated = false
            currentUserID = nil
        }
    }

    public func accessToken() async throws -> String? {
        if AppEnvironment.isMockMode {
            return "mock-jwt-token"
        }
        return try await client.auth.session.accessToken
    }

    // MARK: - Apple Sign-In

    public func generateNonce() -> String {
        let nonce = randomNonceString()
        currentNonce = nonce
        return nonce
    }

    public func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        isLoading = true
        defer { isLoading = false }

        guard let identityTokenData = credential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            throw APIError.unknown("Missing Apple identity token")
        }

        let session = try await client.auth.signInWithIdToken(
            credentials: .init(
                provider: .apple,
                idToken: identityToken,
                nonce: currentNonce
            )
        )

        currentUserID = session.user.id.uuidString
        isAuthenticated = true
        currentNonce = nil
    }

    // MARK: - Sign Out

    public func signOut() async throws {
        if AppEnvironment.isMockMode {
            isAuthenticated = false
            currentUserID = nil
            return
        }
        try await client.auth.signOut()
        isAuthenticated = false
        currentUserID = nil
    }

    // MARK: - Nonce Generation

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
        }
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }
}
