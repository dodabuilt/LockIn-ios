import SwiftUI

/// Full-screen modal showing active session stats.
public struct SessionActiveView: View {
    @Bindable var sessionVM: SessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showStopConfirmation = false

    public init(sessionVM: SessionViewModel) {
        self.sessionVM = sessionVM
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()
                Text("Session Active")
                    .font(AppFonts.subheading())
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
            }
            .padding(.top, 20)
            .padding(.bottom, 12)

            // Live indicator
            HStack(spacing: 8) {
                Circle()
                    .fill(.red)
                    .frame(width: 10, height: 10)
                    .modifier(PulsingModifier())

                Text("Recording")
                    .font(AppFonts.caption())
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(.bottom, 32)

            Spacer()

            // Timer
            Text(sessionVM.stats.elapsedTime.formattedTimer)
                .font(.system(size: 64, weight: .bold, design: .monospaced))
                .foregroundStyle(AppColors.textPrimary)
                .padding(.bottom, 48)

            // Stats Grid
            HStack(spacing: 0) {
                StatColumn(
                    value: "\(sessionVM.stats.steps)",
                    label: "Steps",
                    icon: "shoeprints.fill"
                )

                Divider()
                    .frame(height: 60)

                StatColumn(
                    value: sessionVM.stats.distanceFormatted,
                    label: "Miles",
                    icon: "map"
                )

                Divider()
                    .frame(height: 60)

                StatColumn(
                    value: sessionVM.stats.paceFormatted,
                    label: "Pace (min/mi)",
                    icon: "speedometer"
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 20)

            Spacer()

            // Stop Button
            Button {
                showStopConfirmation = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "stop.fill")
                    Text("Stop Session")
                }
                .destructiveButton()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(AppColors.background)
        .interactiveDismissDisabled()
        .confirmationDialog(
            "Stop Session?",
            isPresented: $showStopConfirmation,
            titleVisibility: .visible
        ) {
            Button("Stop & Save", role: .destructive) {
                sessionVM.stopSession()
                dismiss()
            }
            Button("Keep Going", role: .cancel) {}
        } message: {
            Text("Your session will be saved and submitted for verification.")
        }
    }
}

// MARK: - Stat Column

private struct StatColumn: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(AppColors.primary)

            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(AppColors.textPrimary)

            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pulsing Modifier

private struct PulsingModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .opacity(isPulsing ? 0.3 : 1.0)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}
