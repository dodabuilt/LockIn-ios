import Foundation

// MARK: - Generic API Response Envelope

public struct APIResponse<T: Codable & Sendable>: Codable, Sendable {
    public let success: Bool
    public let data: T
}

// MARK: - API Error Response

public struct APIErrorResponse: Codable, Sendable {
    public let success: Bool
    public let statusCode: Int?
    public let name: String?
    public let message: String?
    public let detail: String?
}

// MARK: - API Error

public enum APIError: LocalizedError, Sendable {
    case unauthorized
    case badRequest(String)
    case serverError(String)
    case networkError(String)
    case decodingError(String)
    case unknown(String)

    public var errorDescription: String? {
        switch self {
        case .unauthorized:
            "Please sign in again."
        case .badRequest(let message):
            message
        case .serverError(let message):
            message
        case .networkError(let message):
            message
        case .decodingError(let message):
            "Data error: \(message)"
        case .unknown(let message):
            message
        }
    }
}
