import SwiftUI

enum Theme {
    static let primary = Color(hex: 0x007EA8)
    static let primaryDark = Color(hex: 0x006688)
    static let secondary = Color(hex: 0x345752)
    static let secondaryDark = Color(hex: 0x284340)
    static let background = Color(hex: 0xF5F5F5)
    static let textPrimary = Color(hex: 0x333333)
    static let textSecondary = Color(hex: 0x666666)
    static let textLight = Color(hex: 0x888888)
    static let donationAccent = Color(hex: 0x007EA7)
    static let websiteButton = Color(hex: 0xF59E0B)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0
        )
    }
}

struct FilledButtonStyle: ButtonStyle {
    var color: Color = Theme.primary

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.45)
    }
}

struct OutlinedButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(Theme.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Theme.primary.opacity(0.6), lineWidth: 1)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
    }
}

struct AppCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
            )
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
    }
}

extension View {
    func appCard(padding: CGFloat = 16) -> some View {
        modifier(AppCard(padding: padding))
    }
}
