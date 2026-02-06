import Foundation

/// Manages commitment data — fetching, creating, cancelling.
@MainActor @Observable
public final class CommitmentViewModel {
    // MARK: - State

    public var activeCommitment: Commitment?
    public var commitmentHistory: [Commitment] = []
    public var isLoading = false
    public var errorMessage: String?
    public var toastMessage: String?
    public var sessionsCompleted: Int = 0

    // MARK: - Create Commitment Form State

    public var selectedType: CommitmentType = .walk
    public var selectedFrequency: WorkoutFrequency = .threeTimesAWeek
    public var selectedDuration: CommitmentDuration = .twoWeeks
    public var selectedStakeAmountCents: Int = 2000 // $20 default

    // MARK: - Cancel State

    public var cancelPreview: CancelPreview?
    public var showCancelConfirmation = false

    private let apiService: APIService
    private let paymentService: PaymentService

    public init(apiService: APIService, paymentService: PaymentService) {
        self.apiService = apiService
        self.paymentService = paymentService
    }

    // MARK: - Computed

    public var hasActiveCommitment: Bool {
        activeCommitment != nil
    }

    public var totalRequiredSessions: Int {
        selectedDuration.totalSessions(frequency: selectedFrequency)
    }

    public var stakePresetOptions: [Int] {
        [500, 1000, 2000, 5000] // cents: $5, $10, $20, $50
    }

    public var sessionGoalForSelectedType: SessionGoalType {
        selectedType.defaultGoal
    }

    // MARK: - Fetch

    public func fetchActiveCommitment() async {
        isLoading = true
        errorMessage = nil
        do {
            activeCommitment = try await apiService.getActiveCommitment()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    public func fetchCommitmentHistory() async {
        do {
            let all = try await apiService.listCommitments()
            commitmentHistory = all.filter { $0.status != .active }
        } catch {
            // Silently fail for history
        }
    }

    // MARK: - Create

    public func createCommitment() async -> Bool {
        isLoading = true
        errorMessage = nil

        // Step 1: Apple Pay
        let description = "\(selectedType.displayName) - \(selectedFrequency.displayName) for \(selectedDuration.displayName)"
        let paid = await paymentService.requestPayment(
            amountCents: selectedStakeAmountCents,
            description: description
        )

        guard paid else {
            isLoading = false
            return false
        }

        // Step 2: Create commitment on backend
        let request = CreateCommitmentRequest(
            type: selectedType,
            frequency: selectedFrequency,
            duration: selectedDuration,
            sessionGoal: sessionGoalForSelectedType,
            stakeAmount: selectedStakeAmountCents
        )

        do {
            let commitment = try await apiService.createCommitment(request)
            activeCommitment = commitment
            toastMessage = "You locked in to your commitment"
            resetForm()
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: - Cancel

    public func loadCancelPreview() async {
        guard let id = activeCommitment?.id else { return }
        do {
            cancelPreview = try await apiService.cancelPreview(id: id)
            showCancelConfirmation = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func confirmCancel() async {
        guard let id = activeCommitment?.id else { return }
        isLoading = true
        do {
            let result = try await apiService.cancelCommitment(id: id)
            activeCommitment = nil
            cancelPreview = nil
            showCancelConfirmation = false
            if result.refunded {
                toastMessage = "Commitment cancelled — full refund"
            } else {
                toastMessage = "Commitment cancelled — \(Int(result.forfeitedAmount).asDollars) forfeited"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Private

    private func resetForm() {
        selectedType = .walk
        selectedFrequency = .threeTimesAWeek
        selectedDuration = .twoWeeks
        selectedStakeAmountCents = 2000
    }
}
