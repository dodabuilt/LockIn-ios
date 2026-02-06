import Foundation

/// Provides sample data for mock mode testing.
public enum MockData {

    // MARK: - User

    public static let user = User(
        id: "550e8400-e29b-41d4-a716-446655440000",
        firstName: "David",
        lastName: "M",
        email: "david@lock-in.io",
        phone: nil,
        isPremium: false
    )

    // MARK: - Active Commitment

    public static let activeCommitment = Commitment(
        id: "660e8400-e29b-41d4-a716-446655440001",
        type: .run,
        frequency: .threeTimesAWeek,
        duration: .twoWeeks,
        sessionGoal: .miles,
        startDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-3 * 86400)),
        endDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(11 * 86400)),
        stakeAmount: 2000,
        lockedBonusAmount: 0,
        status: .active,
        gracePeriodEndsAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-2 * 86400))
    )

    // MARK: - History

    public static let completedCommitment = Commitment(
        id: "770e8400-e29b-41d4-a716-446655440002",
        type: .walk,
        frequency: .fiveTimesAWeek,
        duration: .oneWeek,
        sessionGoal: .steps,
        startDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-21 * 86400)),
        endDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-14 * 86400)),
        stakeAmount: 1000,
        lockedBonusAmount: 200,
        status: .completed,
        gracePeriodEndsAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-20 * 86400))
    )

    public static let forfeitedCommitment = Commitment(
        id: "880e8400-e29b-41d4-a716-446655440003",
        type: .run,
        frequency: .fourTimesAWeek,
        duration: .threeWeeks,
        sessionGoal: .miles,
        startDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-45 * 86400)),
        endDate: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-24 * 86400)),
        stakeAmount: 5000,
        lockedBonusAmount: 0,
        status: .forfeited,
        gracePeriodEndsAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-44 * 86400))
    )

    public static let allCommitments: [Commitment] = [
        activeCommitment,
        completedCommitment,
        forfeitedCommitment,
    ]

    public static let historyCommitments: [Commitment] = [
        completedCommitment,
        forfeitedCommitment,
    ]

    // MARK: - Cancel Preview

    public static let cancelPreviewRefundable = CancelPreview(
        id: activeCommitment.id,
        refundable: true,
        forfeitAmount: 0,
        stakeAmount: 20.00,
        gracePeriodEndsAt: activeCommitment.gracePeriodEndsAt
    )

    public static let cancelPreviewForfeit = CancelPreview(
        id: activeCommitment.id,
        refundable: false,
        forfeitAmount: 16.00,
        stakeAmount: 20.00,
        gracePeriodEndsAt: activeCommitment.gracePeriodEndsAt
    )

    public static let cancelResult = CancelResult(
        id: activeCommitment.id,
        refunded: false,
        forfeitedAmount: 16.00,
        status: .cancelled
    )

    // MARK: - Sessions completed count (mock)

    public static let sessionsCompleted = 2
}
