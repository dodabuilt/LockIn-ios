import Foundation
import PassKit

/// Handles Apple Pay payments for commitment stakes.
@MainActor @Observable
public final class PaymentService: NSObject, @preconcurrency PKPaymentAuthorizationControllerDelegate {
    public private(set) var isProcessing = false

    private var paymentContinuation: CheckedContinuation<Bool, Never>?

    public override init() {
        super.init()
    }

    // MARK: - Public API

    public static var canMakePayments: Bool {
        PKPaymentAuthorizationController.canMakePayments(
            usingNetworks: [.visa, .masterCard, .amex, .discover]
        )
    }

    /// Presents Apple Pay sheet and returns true if payment succeeded.
    public func requestPayment(amountCents: Int, description: String) async -> Bool {
        // Mock mode: simulate a short delay then auto-succeed
        if AppEnvironment.isMockMode {
            isProcessing = true
            try? await Task.sleep(for: .seconds(1.0))
            isProcessing = false
            return true
        }

        guard Self.canMakePayments else { return false }

        let amount = NSDecimalNumber(value: Double(amountCents) / 100.0)

        let paymentItem = PKPaymentSummaryItem(
            label: description,
            amount: amount
        )
        let totalItem = PKPaymentSummaryItem(
            label: "Lock In",
            amount: amount,
            type: .final
        )

        let request = PKPaymentRequest()
        request.merchantIdentifier = AppConstants.merchantIdentifier
        request.countryCode = AppConstants.countryCode
        request.currencyCode = AppConstants.currencyCode
        request.supportedNetworks = [.visa, .masterCard, .amex, .discover]
        request.merchantCapabilities = .capability3DS
        request.paymentSummaryItems = [paymentItem, totalItem]

        let controller = PKPaymentAuthorizationController(paymentRequest: request)

        controller.delegate = self
        isProcessing = true

        let success = await withCheckedContinuation { continuation in
            self.paymentContinuation = continuation
            controller.present { presented in
                if !presented {
                    Task { @MainActor in
                        self.isProcessing = false
                        self.paymentContinuation?.resume(returning: false)
                        self.paymentContinuation = nil
                    }
                }
            }
        }

        isProcessing = false
        return success
    }

    // MARK: - PKPaymentAuthorizationControllerDelegate

    nonisolated public func paymentAuthorizationController(
        _ controller: PKPaymentAuthorizationController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {
        // In production, send payment.token to your payment processor
        // For now, auto-approve
        completion(PKPaymentAuthorizationResult(status: .success, errors: nil))

        Task { @MainActor in
            self.paymentContinuation?.resume(returning: true)
            self.paymentContinuation = nil
        }
    }

    nonisolated public func paymentAuthorizationControllerDidFinish(
        _ controller: PKPaymentAuthorizationController
    ) {
        controller.dismiss {
            Task { @MainActor in
                if self.paymentContinuation != nil {
                    self.paymentContinuation?.resume(returning: false)
                    self.paymentContinuation = nil
                }
                self.isProcessing = false
            }
        }
    }
}
