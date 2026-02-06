import SwiftUI

// MARK: - Date Formatting

extension DateFormatter {
    static let iso8601Full: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

extension String {
    func toDate() -> Date? {
        let decoder = ISO8601DateFormatter()
        decoder.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return decoder.date(from: self) ?? ISO8601DateFormatter().date(from: self)
    }
}

extension Date {
    func daysRemaining(until endDate: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self, to: endDate)
        return max(0, components.day ?? 0)
    }

    func relativeDescription() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - Currency Formatting

extension Int {
    /// Formats cents as dollar string: 2000 -> "$20.00"
    var asDollars: String {
        let dollars = Double(self) / 100.0
        return String(format: "$%.2f", dollars)
    }
}

// MARK: - View Extensions

extension View {
    func lockInCard() -> some View {
        self
            .padding(20)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    func primaryButton() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppColors.primary)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    func secondaryButton() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(AppColors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppColors.primaryLight)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    func destructiveButton() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppColors.destructive)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - TimeInterval Formatting

extension TimeInterval {
    var formattedTimer: String {
        let totalSeconds = Int(self)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
