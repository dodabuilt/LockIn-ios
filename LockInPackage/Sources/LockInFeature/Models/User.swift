import Foundation

public struct User: Codable, Sendable, Identifiable {
    public let id: String
    public let firstName: String?
    public let lastName: String?
    public let email: String?
    public let phone: String?
    public let isPremium: Bool?

    public var displayName: String {
        if let firstName, !firstName.isEmpty {
            return firstName
        }
        if let email, !email.isEmpty {
            return email.components(separatedBy: "@").first ?? email
        }
        return "there"
    }
}
