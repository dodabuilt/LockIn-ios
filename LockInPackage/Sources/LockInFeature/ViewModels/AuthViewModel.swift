import AuthenticationServices
import Foundation
import SwiftUI

/// Manages authentication state and Apple Sign-In flow.
@MainActor @Observable
public final class AuthViewModel {
    public var isAuthenticated = false
    public var isLoading = false
    public var errorMessage: String?

    public let authService: AuthService

    public init(authService: AuthService) {
        self.authService = authService
    }

    // MARK: - Session Check

    public func checkSession() async {
        isLoading = true
        await authService.checkExistingSession()
        isAuthenticated = authService.isAuthenticated
        isLoading = false
    }

    // MARK: - Apple Sign-In

    public func handleAppleSignIn(result: Result<ASAuthorization, Error>) async {
        isLoading = true
        errorMessage = nil

        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                errorMessage = "Invalid credential type"
                isLoading = false
                return
            }
            do {
                try await authService.signInWithApple(credential: credential)
                isAuthenticated = true
            } catch {
                errorMessage = error.localizedDescription
            }
        case .failure(let error):
            // User cancelled is not an error
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }

        isLoading = false
    }

    // MARK: - Sign Out

    public func signOut() async {
        do {
            try await authService.signOut()
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Nonce for Apple Sign-In

    public func generateNonce() -> String {
        authService.generateNonce()
    }
}
