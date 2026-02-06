import Foundation

// MARK: - Enums matching backend schema

public enum CommitmentType: String, Codable, Sendable, CaseIterable {
    case walk
    case run

    public var displayName: String {
        switch self {
        case .walk: "Walking"
        case .run: "Running"
        }
    }

    public var icon: String {
        switch self {
        case .walk: "figure.walk"
        case .run: "figure.run"
        }
    }

    public var defaultGoal: SessionGoalType {
        switch self {
        case .walk: .steps
        case .run: .miles
        }
    }
}

public enum WorkoutFrequency: String, Codable, Sendable, CaseIterable {
    case threeTimesAWeek = "three_times_a_week"
    case fourTimesAWeek = "four_times_a_week"
    case fiveTimesAWeek = "five_times_a_week"
    case sixTimesAWeek = "six_times_a_week"
    case sevenTimesAWeek = "seven_times_a_week"

    public var sessionsPerWeek: Int {
        switch self {
        case .threeTimesAWeek: 3
        case .fourTimesAWeek: 4
        case .fiveTimesAWeek: 5
        case .sixTimesAWeek: 6
        case .sevenTimesAWeek: 7
        }
    }

    public var displayName: String {
        "\(sessionsPerWeek)x/week"
    }
}

public enum CommitmentDuration: String, Codable, Sendable, CaseIterable {
    case oneWeek = "one_weeks"
    case twoWeeks = "two_weeks"
    case threeWeeks = "three_weeks"
    case fourWeeks = "four_weeks"

    public var weeks: Int {
        switch self {
        case .oneWeek: 1
        case .twoWeeks: 2
        case .threeWeeks: 3
        case .fourWeeks: 4
        }
    }

    public var displayName: String {
        weeks == 1 ? "1 week" : "\(weeks) weeks"
    }

    public func totalSessions(frequency: WorkoutFrequency) -> Int {
        weeks * frequency.sessionsPerWeek
    }
}

public enum SessionGoalType: String, Codable, Sendable {
    case steps
    case miles
    case screenTime = "screen_time"
    case sleepTime = "sleep_time"
}

public enum CommitmentStatus: String, Codable, Sendable {
    case active
    case completed
    case forfeited
    case cancelled

    public var displayName: String {
        rawValue.capitalized
    }

    public var color: String {
        switch self {
        case .active: "blue"
        case .completed: "green"
        case .forfeited: "red"
        case .cancelled: "gray"
        }
    }
}

// MARK: - Commitment Model

public struct Commitment: Codable, Sendable, Identifiable {
    public let id: String
    public let type: CommitmentType
    public let frequency: WorkoutFrequency
    public let duration: CommitmentDuration
    public let sessionGoal: SessionGoalType
    public let startDate: String
    public let endDate: String?
    public let stakeAmount: Int
    public let lockedBonusAmount: Int
    public let status: CommitmentStatus
    public let gracePeriodEndsAt: String

    public var totalSessions: Int {
        duration.totalSessions(frequency: frequency)
    }

    public var startDateParsed: Date? {
        startDate.toDate()
    }

    public var endDateParsed: Date? {
        endDate?.toDate()
    }

    public var gracePeriodEndsParsed: Date? {
        gracePeriodEndsAt.toDate()
    }

    public var isInGracePeriod: Bool {
        guard let graceEnd = gracePeriodEndsParsed else { return false }
        return Date() < graceEnd
    }

    public var daysRemaining: Int {
        guard let end = endDateParsed else { return 0 }
        return Date().daysRemaining(until: end)
    }
}

// MARK: - Create Commitment Request

public struct CreateCommitmentRequest: Codable, Sendable {
    public let type: CommitmentType
    public let frequency: WorkoutFrequency
    public let duration: CommitmentDuration
    public let sessionGoal: SessionGoalType
    public let stakeAmount: Int
    public let lockedBonusAmount: Int?

    public init(
        type: CommitmentType,
        frequency: WorkoutFrequency,
        duration: CommitmentDuration,
        sessionGoal: SessionGoalType,
        stakeAmount: Int,
        lockedBonusAmount: Int? = nil
    ) {
        self.type = type
        self.frequency = frequency
        self.duration = duration
        self.sessionGoal = sessionGoal
        self.stakeAmount = stakeAmount
        self.lockedBonusAmount = lockedBonusAmount
    }
}

// MARK: - Cancel Models

public struct CancelPreview: Codable, Sendable {
    public let id: String
    public let refundable: Bool
    public let forfeitAmount: Double
    public let stakeAmount: Double
    public let gracePeriodEndsAt: String?
}

public struct CancelResult: Codable, Sendable {
    public let id: String
    public let refunded: Bool
    public let forfeitedAmount: Double
    public let status: CommitmentStatus
}
