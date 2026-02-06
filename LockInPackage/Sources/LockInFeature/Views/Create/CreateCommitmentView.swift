import SwiftUI

public struct CreateCommitmentView: View {
    @Bindable var commitmentVM: CommitmentViewModel
    @State private var showConfirmation = false

    public init(commitmentVM: CommitmentViewModel) {
        self.commitmentVM = commitmentVM
    }

    public var body: some View {
        NavigationStack {
            Group {
                if commitmentVM.hasActiveCommitment {
                    alreadyActiveView
                } else {
                    commitmentBuilder
                }
            }
            .navigationTitle("New Commitment")
            .navigationBarTitleDisplayMode(.large)
        }
        .toast(message: $commitmentVM.toastMessage)
    }

    // MARK: - Already Active

    private var alreadyActiveView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header badge
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(AppColors.primaryLight)
                            .frame(width: 88, height: 88)

                        Image(systemName: "lock.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(AppColors.primary)
                    }

                    Text("You're Locked In")
                        .font(AppFonts.title())
                        .foregroundStyle(AppColors.textPrimary)

                    Text("Complete your current commitment\nto start a new one.")
                        .font(AppFonts.body())
                        .foregroundStyle(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)

                // Current commitment card
                if let commitment = commitmentVM.activeCommitment {
                    VStack(spacing: 16) {
                        // Type & Status header
                        HStack {
                            HStack(spacing: 10) {
                                Image(systemName: commitment.type.icon)
                                    .font(.system(size: 24))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(AppColors.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(commitment.type.displayName)
                                        .font(AppFonts.subheading())
                                    Text("\(commitment.frequency.displayName) • \(commitment.duration.displayName)")
                                        .font(AppFonts.caption())
                                        .foregroundStyle(AppColors.textSecondary)
                                }
                            }
                            Spacer()
                            StatusBadge(status: commitment.status)
                        }

                        Divider()

                        // Stats row
                        HStack(spacing: 0) {
                            ActiveStatItem(
                                value: commitment.stakeAmount.asDollars,
                                label: "Staked",
                                icon: "dollarsign.circle.fill"
                            )
                            ActiveStatItem(
                                value: "\(commitmentVM.sessionsCompleted)/\(commitment.totalSessions)",
                                label: "Sessions",
                                icon: "checkmark.circle.fill"
                            )
                            ActiveStatItem(
                                value: "\(commitment.daysRemaining)",
                                label: "Days Left",
                                icon: "calendar.circle.fill"
                            )
                        }

                        // Progress bar
                        VStack(alignment: .leading, spacing: 6) {
                            ProgressView(
                                value: Double(commitmentVM.sessionsCompleted),
                                total: Double(max(1, commitment.totalSessions))
                            )
                            .tint(AppColors.primary)
                            .scaleEffect(y: 1.5)

                            let pct = commitment.totalSessions > 0
                                ? Int(Double(commitmentVM.sessionsCompleted) / Double(commitment.totalSessions) * 100)
                                : 0
                            Text("\(pct)% complete")
                                .font(AppFonts.caption())
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        .padding(.top, 4)
                    }
                    .lockInCard()

                    // Motivational message
                    HStack(spacing: 12) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(.orange)

                        Text(motivationalMessage(for: commitment))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(AppColors.textPrimary)

                        Spacer()
                    }
                    .padding(16)
                    .background(Color.orange.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                // What's at stake reminder
                if let commitment = commitmentVM.activeCommitment {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("What's at Stake")
                            .font(AppFonts.subheading())

                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("If you complete all sessions")
                                    .font(AppFonts.caption())
                                    .foregroundStyle(AppColors.textSecondary)
                                Text("You get \(commitment.stakeAmount.asDollars) back + bonus")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.green)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.green)
                        }

                        Divider()

                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("If you don't finish")
                                    .font(AppFonts.caption())
                                    .foregroundStyle(AppColors.textSecondary)
                                Text("You forfeit your \(commitment.stakeAmount.asDollars) stake")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(AppColors.destructive)
                            }
                            Spacer()
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(AppColors.destructive)
                        }
                    }
                    .lockInCard()
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func motivationalMessage(for commitment: Commitment) -> String {
        let remaining = commitment.totalSessions - commitmentVM.sessionsCompleted
        if remaining <= 0 {
            return "You're almost done! Finish strong."
        } else if remaining == 1 {
            return "Just 1 more session to go!"
        } else if remaining <= 3 {
            return "Only \(remaining) sessions left. You got this!"
        } else {
            return "Stay consistent. \(remaining) sessions to complete."
        }
    }

    // MARK: - Commitment Builder

    private var commitmentBuilder: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Step 1: Activity Type
                sectionHeader("What are you committing to?")
                activityTypePicker

                // Step 2: Frequency
                sectionHeader("How often?")
                frequencyPicker

                // Step 3: Duration
                sectionHeader("For how long?")
                durationPicker

                // Step 4: Stake Amount
                sectionHeader("How much are you staking?")
                stakeAmountPicker

                // Summary
                summaryCard

                // Lock In Button
                Button {
                    showConfirmation = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                        Text("Lock In")
                    }
                    .primaryButton()
                }
                .disabled(commitmentVM.isLoading)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showConfirmation) {
            StakeConfirmView(commitmentVM: commitmentVM)
        }
    }

    // MARK: - Section Header

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(AppFonts.subheading())
                .foregroundStyle(AppColors.textPrimary)
            Spacer()
        }
    }

    // MARK: - Activity Type Picker

    private var activityTypePicker: some View {
        HStack(spacing: 12) {
            ForEach(CommitmentType.allCases, id: \.self) { type in
                ActivityTypeCard(
                    type: type,
                    isSelected: commitmentVM.selectedType == type
                ) {
                    withAnimation(.spring(duration: 0.3)) {
                        commitmentVM.selectedType = type
                    }
                }
            }
        }
    }

    // MARK: - Frequency Picker

    private var frequencyPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(WorkoutFrequency.allCases, id: \.self) { freq in
                    PillButton(
                        title: freq.displayName,
                        isSelected: commitmentVM.selectedFrequency == freq
                    ) {
                        withAnimation(.spring(duration: 0.3)) {
                            commitmentVM.selectedFrequency = freq
                        }
                    }
                }
            }
        }
    }

    // MARK: - Duration Picker

    private var durationPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(CommitmentDuration.allCases, id: \.self) { dur in
                    PillButton(
                        title: dur.displayName,
                        isSelected: commitmentVM.selectedDuration == dur
                    ) {
                        withAnimation(.spring(duration: 0.3)) {
                            commitmentVM.selectedDuration = dur
                        }
                    }
                }
            }
        }
    }

    // MARK: - Stake Amount Picker

    private var stakeAmountPicker: some View {
        HStack(spacing: 10) {
            ForEach(commitmentVM.stakePresetOptions, id: \.self) { amount in
                PillButton(
                    title: amount.asDollars,
                    isSelected: commitmentVM.selectedStakeAmountCents == amount
                ) {
                    withAnimation(.spring(duration: 0.3)) {
                        commitmentVM.selectedStakeAmountCents = amount
                    }
                }
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Summary")
                    .font(AppFonts.subheading())
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
            }

            SummaryRow(label: "Activity", value: commitmentVM.selectedType.displayName)
            SummaryRow(label: "Frequency", value: commitmentVM.selectedFrequency.displayName)
            SummaryRow(label: "Duration", value: commitmentVM.selectedDuration.displayName)
            SummaryRow(
                label: "Total Sessions",
                value: "\(commitmentVM.totalRequiredSessions)"
            )

            Divider()

            SummaryRow(
                label: "Your Stake",
                value: commitmentVM.selectedStakeAmountCents.asDollars,
                isHighlighted: true
            )
        }
        .lockInCard()
    }
}

// MARK: - Activity Type Card

private struct ActivityTypeCard: View {
    let type: CommitmentType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: type.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(isSelected ? .white : AppColors.primary)

                Text(type.displayName)
                    .font(AppFonts.subheading())
                    .foregroundStyle(isSelected ? .white : AppColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(isSelected ? AppColors.primary : AppColors.primaryLight)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Pill Button

private struct PillButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isSelected ? .white : AppColors.textPrimary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(isSelected ? AppColors.primary : Color(.tertiarySystemBackground))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Summary Row

private struct SummaryRow: View {
    let label: String
    let value: String
    var isHighlighted: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(AppFonts.body())
                .foregroundStyle(AppColors.textSecondary)
            Spacer()
            Text(value)
                .font(isHighlighted
                      ? .system(size: 20, weight: .bold, design: .rounded)
                      : AppFonts.body())
                .foregroundStyle(isHighlighted ? AppColors.primary : AppColors.textPrimary)
        }
    }
}
