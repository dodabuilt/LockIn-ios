import SwiftUI

public struct ProfileView: View {
    @Bindable var authViewModel: AuthViewModel
    @Bindable var commitmentVM: CommitmentViewModel
    @Bindable var notificationService: NotificationService
    var userName: String
    var userEmail: String?

    public init(
        authViewModel: AuthViewModel,
        commitmentVM: CommitmentViewModel,
        notificationService: NotificationService,
        userName: String,
        userEmail: String?
    ) {
        self.authViewModel = authViewModel
        self.commitmentVM = commitmentVM
        self.notificationService = notificationService
        self.userName = userName
        self.userEmail = userEmail
    }

    public var body: some View {
        NavigationStack {
            List {
                // User Info
                Section {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(AppColors.primaryLight)
                            .frame(width: 56, height: 56)
                            .overlay {
                                Text(String(userName.prefix(1)).uppercased())
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundStyle(AppColors.primary)
                            }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(userName)
                                .font(AppFonts.subheading())
                                .foregroundStyle(AppColors.textPrimary)

                            if let email = userEmail {
                                Text(email)
                                    .font(AppFonts.caption())
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Stats
                Section("Statistics") {
                    let completed = commitmentVM.commitmentHistory.filter { $0.status == .completed }.count
                    let forfeited = commitmentVM.commitmentHistory.filter { $0.status == .forfeited }.count
                    let totalStaked = commitmentVM.commitmentHistory.reduce(0) { $0 + $1.stakeAmount }

                    StatRow(label: "Commitments Completed", value: "\(completed)", icon: "checkmark.circle.fill", color: .green)
                    StatRow(label: "Commitments Forfeited", value: "\(forfeited)", icon: "xmark.circle.fill", color: .red)
                    StatRow(label: "Total Staked", value: totalStaked.asDollars, icon: "dollarsign.circle.fill", color: AppColors.primary)
                }

                // History
                if !commitmentVM.commitmentHistory.isEmpty {
                    Section("History") {
                        ForEach(commitmentVM.commitmentHistory) { commitment in
                            CommitmentHistoryRow(commitment: commitment)
                        }
                    }
                }

                // Settings
                Section {
                    NavigationLink {
                        NotificationSettingsView(notificationService: notificationService)
                    } label: {
                        HStack {
                            Label("Notifications", systemImage: "bell.fill")

                            Spacer()

                            if !notificationService.isAuthorized {
                                Text("Off")
                                    .font(AppFonts.caption())
                                    .foregroundStyle(.orange)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.orange.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                // Sign Out
                Section {
                    Button(role: .destructive) {
                        Task { await authViewModel.signOut() }
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .font(AppFonts.body())
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .refreshable {
                await commitmentVM.fetchCommitmentHistory()
            }
            .task {
                await commitmentVM.fetchCommitmentHistory()
            }
        }
    }
}

// MARK: - Stat Row

private struct StatRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(label)
                .font(AppFonts.body())
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            Text(value)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}

// MARK: - History Row

private struct CommitmentHistoryRow: View {
    let commitment: Commitment

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: commitment.type.icon)
                .foregroundStyle(AppColors.primary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(commitment.type.displayName)
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textPrimary)

                Text("\(commitment.frequency.displayName) • \(commitment.duration.displayName)")
                    .font(AppFonts.caption())
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(commitment.stakeAmount.asDollars)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)

                StatusBadge(status: commitment.status)
            }
        }
    }
}
