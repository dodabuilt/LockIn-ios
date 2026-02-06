import AuthenticationServices
import SwiftUI

public struct SignInView: View {
    @Bindable var authViewModel: AuthViewModel

    public init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Logo & Branding
            VStack(spacing: 16) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(AppColors.primary)

                Text("Lock In")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)

                Text("Put your money where\nyour mouth is")
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // Value Proposition
            VStack(spacing: 12) {
                FeatureRow(icon: "dollarsign.circle.fill", text: "Stake money on your goals")
                FeatureRow(icon: "figure.run", text: "Walk or run to earn it back")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Complete commitments, earn more")
            }
            .padding(.horizontal, 32)

            Spacer()

            // Sign In Button
            VStack(spacing: 16) {
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                    request.nonce = authViewModel.generateNonce()
                } onCompletion: { result in
                    Task {
                        await authViewModel.handleAppleSignIn(result: result)
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 14))

                if authViewModel.isLoading {
                    ProgressView()
                        .tint(AppColors.primary)
                }

                if let error = authViewModel.errorMessage {
                    Text(error)
                        .font(AppFonts.caption())
                        .foregroundStyle(AppColors.destructive)
                        .multilineTextAlignment(.center)
                }

                Text("By signing in, you agree to our Terms of Service and Privacy Policy")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(AppColors.background)
    }
}

// MARK: - Feature Row

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(AppColors.primary)
                .frame(width: 32)

            Text(text)
                .font(AppFonts.body())
                .foregroundStyle(AppColors.textPrimary)

            Spacer()
        }
    }
}
