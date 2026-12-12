import SwiftUI

/// Único sitio con la marca. Para rebrandear (o para que Nova lo adopte) se cambia este archivo.
enum Theme {
    static let appName = "kith"

    static let background = Color(hex: 0x000000)
    static let surface = Color(hex: 0x1C1C1E)
    static let surface2 = Color(hex: 0x2C2C2E)
    static let line = Color(hex: 0x38383A)
    static let accent = Color(hex: 0x0EB0A4)
    static let onAccent = Color(hex: 0x02221F)
    /// Segundo lado del encaje ("lo que gana la otra persona").
    static let accentAlt = Color(hex: 0xFF8A5B)
    static let accentDeep = Color(hex: 0x0B5E8C)
    /// Colores de los avatares a ciegas (derivados del acento).
    static let blindPalette: [Color] = [
        accent, Color(hex: 0x2E6BFF), Color(hex: 0x7A5CFF), accentAlt, Color(hex: 0xF5C451), Color(hex: 0x3DDC97), accentDeep,
    ]
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.62)

    static let margin: CGFloat = 20
    static let buttonHeight: CGFloat = 50
    static let minTouch: CGFloat = 44
    static let cornerRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent.opacity(isEnabled ? 1 : 0.4), in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(.capsule)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.textPrimary)
            .background(Theme.surface2, in: .capsule)
            .overlay(Capsule().strokeBorder(Theme.line))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var kithPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var kithSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

struct CardModifier: ViewModifier {
    var highlighted = false

    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius)
                    .strokeBorder(highlighted ? Theme.accent : Theme.line, lineWidth: highlighted ? 1.5 : 1)
            )
    }
}

extension View {
    func kithCard(highlighted: Bool = false) -> some View {
        modifier(CardModifier(highlighted: highlighted))
    }

    func sectionLabel() -> some View {
        font(.caption.weight(.semibold))
            .textCase(.uppercase)
            .foregroundStyle(Theme.accent)
    }
}
