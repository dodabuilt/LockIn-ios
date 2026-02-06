import Foundation

/// Controls whether the app runs with real services or mock data.
/// Set `isMockMode = true` to test the full app flow without a backend or Apple Pay.
public enum AppEnvironment {
    /// Toggle this to `true` to run the app in mock mode.
    /// All API calls return fake data, auth is bypassed, payments auto-succeed.
    public static var isMockMode: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-mock")
            || _forceMockMode
        #else
        return false
        #endif
    }

    /// Programmatic override for mock mode (useful for previews).
    nonisolated(unsafe) public static var _forceMockMode = true // Set to false for real mode
}
