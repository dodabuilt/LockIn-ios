import Foundation
import UserNotifications
import UIKit

/// Manages push notification registration and handling.
@MainActor @Observable
public final class NotificationService: NSObject, @preconcurrency UNUserNotificationCenterDelegate {
    public private(set) var isAuthorized = false
    public private(set) var deviceToken: String?

    public override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: - Permission & Registration

    public func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            isAuthorized = granted
            if granted {
                await registerForRemoteNotifications()
            }
        } catch {
            isAuthorized = false
        }
    }

    public func checkCurrentStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    private func registerForRemoteNotifications() async {
        UIApplication.shared.registerForRemoteNotifications()
    }

    /// Called from AppDelegate when device token is received.
    public func didRegisterForRemoteNotifications(deviceToken token: Data) {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        self.deviceToken = tokenString
        // TODO: Send token to backend for APN targeting
    }

    public func didFailToRegisterForRemoteNotifications(error: Error) {
        // Registration failed — push notifications won't work
        deviceToken = nil
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// Handle notification when app is in foreground.
    nonisolated public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .badge, .sound])
    }

    /// Handle notification tap.
    nonisolated public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping @Sendable () -> Void
    ) {
        let notificationType = response.notification.request.content.userInfo["type"] as? String
        Task { @MainActor in
            self.handleNotificationTap(type: notificationType)
        }
        completionHandler()
    }

    // MARK: - Notification Handling

    private func handleNotificationTap(type: String?) {
        // Handle deep links from push notifications
        // e.g., navigate to active commitment or session
        switch type {
        case "reminder":
            // Navigate to home / start session
            break
        case "progress":
            // Navigate to active commitment
            break
        case "urgency":
            // Navigate to active commitment with emphasis
            break
        default:
            break
        }
    }
}
