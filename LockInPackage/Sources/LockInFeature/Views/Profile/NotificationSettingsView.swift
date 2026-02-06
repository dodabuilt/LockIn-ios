import SwiftUI

/// Notification preferences screen with granular toggles.
public struct NotificationSettingsView: View {
    @State private var remindersEnabled = true
    @State private var progressEnabled = true
    @State private var urgencyEnabled = true
    @State private var reminderTime = Date()
    @State private var showSystemSettings = false

    @Bindable var notificationService: NotificationService

    public init(notificationService: NotificationService) {
        self.notificationService = notificationService
    }

    public var body: some View {
        List {
            // System status
            if !notificationService.isAuthorized {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "bell.slash.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.orange)
                            .frame(width: 40)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notifications Disabled")
                                .font(AppFonts.subheading())
                                .foregroundStyle(AppColors.textPrimary)

                            Text("Enable notifications in Settings to receive reminders and alerts about your commitments.")
                                .font(AppFonts.caption())
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                    .padding(.vertical, 8)

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack {
                            Spacer()
                            Text("Open Settings")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppColors.primary)
                            Spacer()
                        }
                    }
                }
            }

            // Reminder notifications
            Section {
                Toggle(isOn: $remindersEnabled) {
                    NotificationTypeRow(
                        icon: "bell.badge.fill",
                        color: .blue,
                        title: "Session Reminders",
                        subtitle: "Get reminded when you have a session due today"
                    )
                }
                .tint(AppColors.primary)
            } header: {
                Text("Reminders")
            } footer: {
                Text("We'll remind you on days when you need to complete a session to stay on track.")
            }

            // Progress notifications
            Section {
                Toggle(isOn: $progressEnabled) {
                    NotificationTypeRow(
                        icon: "chart.bar.fill",
                        color: AppColors.primary,
                        title: "Progress Updates",
                        subtitle: "Celebrate milestones along the way"
                    )
                }
                .tint(AppColors.primary)
            } header: {
                Text("Progress")
            } footer: {
                Text("Receive updates like \"3 of 6 sessions completed!\" and \"You're on track to earn back your stake!\"")
            }

            // Urgency notifications
            Section {
                Toggle(isOn: $urgencyEnabled) {
                    NotificationTypeRow(
                        icon: "exclamationmark.triangle.fill",
                        color: .red,
                        title: "Urgency Alerts",
                        subtitle: "Critical alerts before you miss a deadline"
                    )
                }
                .tint(AppColors.primary)
            } header: {
                Text("Urgency")
            } footer: {
                Text("Time-sensitive alerts like \"Last chance! Complete your session by midnight or forfeit $20.\" These are the most important notifications to keep enabled.")
            }

            // Info section
            Section {
                HStack(spacing: 14) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Why notifications matter")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)

                        Text("Users with notifications enabled are 3x more likely to complete their commitments and earn back their stake.")
                            .font(AppFonts.caption())
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await notificationService.checkCurrentStatus()
        }
    }
}

// MARK: - Notification Type Row

private struct NotificationTypeRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppColors.textPrimary)

                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
    }
}
