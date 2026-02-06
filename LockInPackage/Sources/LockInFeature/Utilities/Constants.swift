import SwiftUI

public enum AppConstants {
    // MARK: - API
    static let apiBaseURL = "https://api.lock-in.io"
    static let apiVersion = "/api/v1"

    // MARK: - Supabase
    // TODO: Replace with your actual Supabase credentials
    static let supabaseURL = "https://placeholder.supabase.co"
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.placeholder"

    // MARK: - Apple Pay
    static let merchantIdentifier = "merchant.io.lock-in"
    static let countryCode = "US"
    static let currencyCode = "USD"

    // MARK: - Timing
    static let gpsUpdateInterval: TimeInterval = 5.0
    static let motionUpdateInterval: TimeInterval = 1.0 / 10.0
    static let toastDuration: TimeInterval = 3.0
}

public enum AppColors {
    public static let primary = Color(red: 0.24, green: 0.68, blue: 0.35)       // #3EAD5A
    public static let primaryLight = Color(red: 0.24, green: 0.68, blue: 0.35).opacity(0.12)
    public static let background = Color(.systemBackground)
    public static let secondaryBackground = Color(.secondarySystemBackground)
    public static let destructive = Color.red
    public static let textPrimary = Color(.label)
    public static let textSecondary = Color(.secondaryLabel)
}

public enum AppFonts {
    public static func title() -> Font { .system(size: 28, weight: .bold) }
    public static func heading() -> Font { .system(size: 22, weight: .semibold) }
    public static func subheading() -> Font { .system(size: 17, weight: .semibold) }
    public static func body() -> Font { .system(size: 17, weight: .regular) }
    public static func caption() -> Font { .system(size: 13, weight: .regular) }
    public static func largeNumber() -> Font { .system(size: 48, weight: .bold, design: .rounded) }
    public static func statNumber() -> Font { .system(size: 32, weight: .bold, design: .rounded) }
}
