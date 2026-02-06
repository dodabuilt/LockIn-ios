import SwiftUI

/// Displays a commitment summary card.
public struct CommitmentCard: View {
    let commitment: Commitment
    var sessionsCompleted: Int = 0
    var compact: Bool = false

    public init(commitment: Commitment, sessionsCompleted: Int = 0, compact: Bool = false) {
        self.commitment = commitment
        self.sessionsCompleted = sessionsCompleted
        self.compact = compact
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: compact ? 12 : 16) {
            // Header: Type + Status
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: commitment.type.icon)
                        .font(.system(size: compact ? 20 : 24))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 40, height: 40)
                        .background(AppColors.primaryLight)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(commitment.type.displayName)
                            .font(AppFonts.subheading())
                            .foregroundStyle(AppColors.textPrimary)

                        Text("\(commitment.frequency.displayName) • \(commitment.duration.displayName)")
                            .font(AppFonts.caption())
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }

                Spacer()

                StatusBadge(status: commitment.status)
            }

            if !compact {
                // Stake Info
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Staked")
                            .font(AppFonts.caption())
                            .foregroundStyle(AppColors.textSecondary)
                        Text(commitment.stakeAmount.asDollars)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(AppColors.textPrimary)
                    }

                    Spacer()

                    if commitment.status == .active {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Sessions")
                                .font(AppFonts.caption())
                                .foregroundStyle(AppColors.textSecondary)
                            Text("\(sessionsCompleted) / \(commitment.totalSessions)")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(AppColors.primary)
                        }
                    }
                }

                // Progress Bar (only for active)
                if commitment.status == .active {
                    VStack(alignment: .leading, spacing: 6) {
                        ProgressView(
                            value: Double(sessionsCompleted),
                            total: Double(commitment.totalSessions)
                        )
                        .tint(AppColors.primary)

                        if commitment.daysRemaining > 0 {
                            Text("\(commitment.daysRemaining) days remaining")
                                .font(AppFonts.caption())
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                }
            }
        }
        .lockInCard()
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let status: CommitmentStatus

    var body: some View {
        Text(status.displayName)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(backgroundColor)
            .clipShape(Capsule())
    }

    private var foregroundColor: Color {
        switch status {
        case .active: AppColors.primary
        case .completed: .green
        case .forfeited: .red
        case .cancelled: .gray
        }
    }

    private var backgroundColor: Color {
        foregroundColor.opacity(0.12)
    }
}
