import SwiftUI

public struct HomeView: View {
    @Bindable var commitmentVM: CommitmentViewModel
    @Bindable var sessionVM: SessionViewModel
    var userName: String

    public init(commitmentVM: CommitmentViewModel, sessionVM: SessionViewModel, userName: String) {
        self.commitmentVM = commitmentVM
        self.sessionVM = sessionVM
        self.userName = userName
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hey \(userName)")
                                .font(AppFonts.title())
                                .foregroundStyle(AppColors.textPrimary)

                            Text(commitmentVM.hasActiveCommitment
                                 ? "Keep going, you're doing great!"
                                 : "Ready to lock in?")
                                .font(AppFonts.body())
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    if let commitment = commitmentVM.activeCommitment {
                        // Active Commitment
                        activeCommitmentSection(commitment)
                    } else {
                        // Empty State
                        emptyState
                    }
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .refreshable {
                await commitmentVM.fetchActiveCommitment()
            }
            .sheet(isPresented: .init(
                get: { sessionVM.isSessionActive },
                set: { if !$0 { sessionVM.stopSession() } }
            )) {
                SessionActiveView(sessionVM: sessionVM)
            }
            .confirmationDialog(
                "Cancel Commitment",
                isPresented: $commitmentVM.showCancelConfirmation,
                titleVisibility: .visible
            ) {
                Button("Cancel Commitment", role: .destructive) {
                    Task { await commitmentVM.confirmCancel() }
                }
                Button("Keep Going", role: .cancel) {
                    commitmentVM.showCancelConfirmation = false
                }
            } message: {
                if let preview = commitmentVM.cancelPreview {
                    if preview.refundable {
                        Text("You're within the grace period. You'll receive a full refund of \(Int(preview.stakeAmount).asDollars).")
                    } else {
                        Text("You will forfeit \(Int(preview.forfeitAmount).asDollars) of your \(Int(preview.stakeAmount).asDollars) stake.")
                    }
                }
            }
        }
        .toast(message: $commitmentVM.toastMessage)
    }

    // MARK: - Active Commitment Section

    @ViewBuilder
    private func activeCommitmentSection(_ commitment: Commitment) -> some View {
        VStack(spacing: 16) {
            CommitmentCard(
                commitment: commitment,
                sessionsCompleted: commitmentVM.sessionsCompleted
            )
            .padding(.horizontal, 20)

            // Start Session Button
            if !sessionVM.isSessionActive {
                Button {
                    sessionVM.startSession()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("Start Session")
                    }
                    .primaryButton()
                }
                .padding(.horizontal, 20)

                if let error = sessionVM.errorMessage {
                    Text(error)
                        .font(AppFonts.caption())
                        .foregroundStyle(AppColors.destructive)
                        .padding(.horizontal, 20)
                }
            }

            // Cancel option
            Button {
                Task { await commitmentVM.loadCancelPreview() }
            } label: {
                Text("Cancel Commitment")
                    .font(AppFonts.caption())
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(.top, 8)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
                .frame(height: 40)

            Image(systemName: "figure.walk.motion")
                .font(.system(size: 72))
                .foregroundStyle(AppColors.primary.opacity(0.4))

            VStack(spacing: 8) {
                Text("No Active Commitment")
                    .font(AppFonts.heading())
                    .foregroundStyle(AppColors.textPrimary)

                Text("Lock in a walking or running goal\nand put your money on the line.")
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            // Stats summary
            if !commitmentVM.commitmentHistory.isEmpty {
                let completed = commitmentVM.commitmentHistory.filter { $0.status == .completed }.count
                let total = commitmentVM.commitmentHistory.count

                HStack(spacing: 32) {
                    StatBubble(label: "Completed", value: "\(completed)")
                    StatBubble(label: "Total", value: "\(total)")
                }
                .padding(.top, 8)
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Stat Bubble

private struct StatBubble: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppFonts.statNumber())
                .foregroundStyle(AppColors.primary)
            Text(label)
                .font(AppFonts.caption())
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(width: 100)
        .padding(.vertical, 16)
        .background(AppColors.primaryLight)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
