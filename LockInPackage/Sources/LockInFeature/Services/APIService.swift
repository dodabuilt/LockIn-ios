import Foundation
import Supabase

/// HTTP client for the Lock-In Express backend.
/// In mock mode, returns fake data from MockData without network calls.
@MainActor
public final class APIService: Sendable {
    private let baseURL: String
    private let session: URLSession
    private let authService: AuthService

    /// In-memory store for mock mode.
    private var mockActiveCommitment: Commitment?
    private var mockHistory: [Commitment] = []

    public init(authService: AuthService) {
        self.baseURL = AppConstants.apiBaseURL + AppConstants.apiVersion
        self.session = URLSession.shared
        self.authService = authService

        if AppEnvironment.isMockMode {
            mockHistory = MockData.historyCommitments
            // Start with no active commitment so user can test the create flow
            mockActiveCommitment = nil
        }
    }

    // MARK: - Commitments

    public func listCommitments() async throws -> [Commitment] {
        if AppEnvironment.isMockMode {
            try await mockDelay()
            var all = mockHistory
            if let active = mockActiveCommitment { all.insert(active, at: 0) }
            return all
        }
        let response: APIResponse<[Commitment]> = try await get("/commitments/")
        return response.data
    }

    public func getActiveCommitment() async throws -> Commitment? {
        if AppEnvironment.isMockMode {
            try await mockDelay()
            return mockActiveCommitment
        }
        let response: APIResponse<[Commitment]> = try await get("/commitments/active")
        return response.data.first
    }

    public func getCommitment(id: String) async throws -> Commitment {
        if AppEnvironment.isMockMode {
            try await mockDelay()
            if let active = mockActiveCommitment, active.id == id { return active }
            if let found = mockHistory.first(where: { $0.id == id }) { return found }
            throw APIError.badRequest("Commitment not found")
        }
        let response: APIResponse<Commitment> = try await get("/commitments/\(id)")
        return response.data
    }

    public func createCommitment(_ request: CreateCommitmentRequest) async throws -> Commitment {
        if AppEnvironment.isMockMode {
            try await mockDelay(seconds: 1.0)
            let commitment = Commitment(
                id: UUID().uuidString,
                type: request.type,
                frequency: request.frequency,
                duration: request.duration,
                sessionGoal: request.sessionGoal,
                startDate: ISO8601DateFormatter().string(from: Date()),
                endDate: ISO8601DateFormatter().string(
                    from: Date().addingTimeInterval(Double(request.duration.weeks) * 7 * 86400)
                ),
                stakeAmount: request.stakeAmount,
                lockedBonusAmount: request.lockedBonusAmount ?? 0,
                status: .active,
                gracePeriodEndsAt: ISO8601DateFormatter().string(
                    from: Date().addingTimeInterval(86400)
                )
            )
            mockActiveCommitment = commitment
            return commitment
        }
        let response: APIResponse<Commitment> = try await post("/commitments/", body: request)
        return response.data
    }

    public func cancelPreview(id: String) async throws -> CancelPreview {
        if AppEnvironment.isMockMode {
            try await mockDelay()
            return MockData.cancelPreviewForfeit
        }
        let response: APIResponse<CancelPreview> = try await get("/commitments/\(id)/cancel")
        return response.data
    }

    public func cancelCommitment(id: String) async throws -> CancelResult {
        if AppEnvironment.isMockMode {
            try await mockDelay(seconds: 0.8)
            let cancelled = mockActiveCommitment
            mockActiveCommitment = nil
            if let cancelled {
                mockHistory.insert(
                    Commitment(
                        id: cancelled.id,
                        type: cancelled.type,
                        frequency: cancelled.frequency,
                        duration: cancelled.duration,
                        sessionGoal: cancelled.sessionGoal,
                        startDate: cancelled.startDate,
                        endDate: cancelled.endDate,
                        stakeAmount: cancelled.stakeAmount,
                        lockedBonusAmount: cancelled.lockedBonusAmount,
                        status: .cancelled,
                        gracePeriodEndsAt: cancelled.gracePeriodEndsAt
                    ),
                    at: 0
                )
            }
            return MockData.cancelResult
        }
        let response: APIResponse<CancelResult> = try await post("/commitments/\(id)/cancel")
        return response.data
    }

    // MARK: - Users

    public func getCurrentUser() async throws -> User {
        if AppEnvironment.isMockMode {
            try await mockDelay()
            return MockData.user
        }
        let response: APIResponse<User> = try await get("/users/")
        return response.data
    }

    // MARK: - Mock Helpers

    private func mockDelay(seconds: Double = 0.4) async throws {
        try await Task.sleep(for: .seconds(seconds))
    }

    // MARK: - Private Network Helpers

    private func get<T: Codable & Sendable>(_ path: String) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        try await addAuthHeader(to: &request)
        return try await execute(request)
    }

    private func post<T: Codable & Sendable>(_ path: String) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        try await addAuthHeader(to: &request)
        return try await execute(request)
    }

    private func post<B: Encodable & Sendable, T: Codable & Sendable>(
        _ path: String,
        body: B
    ) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        try await addAuthHeader(to: &request)
        return try await execute(request)
    }

    private func addAuthHeader(to request: inout URLRequest) async throws {
        guard let token = try await authService.accessToken() else {
            throw APIError.unauthorized
        }
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }

    private func execute<T: Codable & Sendable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError("Invalid response")
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(error.localizedDescription)
            }
        case 401:
            throw APIError.unauthorized
        case 400...499:
            if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw APIError.badRequest(errorResponse.message ?? "Bad request")
            }
            throw APIError.badRequest("Request failed")
        case 500...599:
            if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw APIError.serverError(errorResponse.message ?? "Server error")
            }
            throw APIError.serverError("Server error")
        default:
            throw APIError.unknown("Unexpected status code: \(httpResponse.statusCode)")
        }
    }
}
