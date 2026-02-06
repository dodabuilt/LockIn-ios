import SwiftUI

/// Toast notification that slides in from the top.
public struct ToastView: View {
    let message: String
    let isError: Bool

    public init(message: String, isError: Bool = false) {
        self.message = message
        self.isError = isError
    }

    public var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isError ? "xmark.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 20))

            Text(message)
                .font(.system(size: 15, weight: .medium))

            Spacer()
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(isError ? Color.red : AppColors.primary)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        .padding(.horizontal, 16)
    }
}

// MARK: - Toast Modifier

struct ToastModifier: ViewModifier {
    @Binding var message: String?
    var isError: Bool = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message {
                    ToastView(message: message, isError: isError)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onAppear {
                            Task { @MainActor in
                                try? await Task.sleep(for: .seconds(AppConstants.toastDuration))
                                withAnimation(.easeInOut) {
                                    self.message = nil
                                }
                            }
                        }
                        .padding(.top, 8)
                }
            }
            .animation(.spring(duration: 0.4), value: message)
    }
}

extension View {
    public func toast(message: Binding<String?>, isError: Bool = false) -> some View {
        modifier(ToastModifier(message: message, isError: isError))
    }
}
