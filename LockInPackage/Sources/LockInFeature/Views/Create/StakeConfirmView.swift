import SwiftUI

/// Confirmation sheet before Apple Pay payment.
public struct StakeConfirmView: View {
    @Bindable var commitmentVM: CommitmentViewModel
    @Environment(\.dismiss) private var dismiss

    public init(commitmentVM: CommitmentViewModel) {
        self.commitmentVM = commitmentVM
    }

    public var body: some View {
        VStack(spacing: 24) {
            // Handle bar
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(.systemGray4))
                .frame(width: 40, height: 5)
                .padding(.top, 12)

            // Header
            VStack(spacing: 8) {
                Image(systemName: "lock.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(AppColors.primary)

                Text("Confirm Your Commitment")
                    .font(AppFonts.heading())
                    .foregroundStyle(AppColors.textPrimary)

                Text("You're about to stake real money.\nComplete your sessions to earn it back.")
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            // Commitment Summary
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: commitmentVM.selectedType.icon)
                        .foregroundStyle(AppColors.primary)
                    Text(commitmentVM.selectedType.displayName)
                        .font(AppFonts.subheading())
                    Spacer()
                }

                Divider()

                detailRow("Frequency", commitmentVM.selectedFrequency.displayName)
                detailRow("Duration", commitmentVM.selectedDuration.displayName)
                detailRow("Total Sessions", "\(commitmentVM.totalRequiredSessions)")

                Divider()

                HStack {
                    Text("Stake Amount")
                        .font(AppFonts.body())
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                    Text(commitmentVM.selectedStakeAmountCents.asDollars)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(AppColors.primary)
                }
            }
            .lockInCard()
            .padding(.horizontal, 20)

            Spacer()

            // Action Buttons
            VStack(spacing: 12) {
                if commitmentVM.isLoading {
                    ProgressView("Processing...")
                        .tint(AppColors.primary)
                } else {
                    Button {
                        Task {
                            let success = await commitmentVM.createCommitment()
                            if success {
                                dismiss()
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "apple.logo")
                            Text("Pay \(commitmentVM.selectedStakeAmountCents.asDollars) with Apple Pay")
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Button("Cancel") {
                        dismiss()
                    }
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textSecondary)
                }

                if let error = commitmentVM.errorMessage {
                    Text(error)
                        .font(AppFonts.caption())
                        .foregroundStyle(AppColors.destructive)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .presentationDetents([.large])
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(AppFonts.body())
                .foregroundStyle(AppColors.textSecondary)
            Spacer()
            Text(value)
                .font(AppFonts.body())
                .foregroundStyle(AppColors.textPrimary)
        }
    }
}
