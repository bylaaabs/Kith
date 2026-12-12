import SwiftUI
import UIKit

/// Único sitio con la marca (pack de #57, integración de #67). Azul Nova = tú y la acción;
/// la otra persona en blanco; noche de fondo. Sin teal, coral, ámbar, rojo ni morado.
enum Theme {
    static let appName = "Kith"

    // Fondo y superficies
    static let background = Color(hex: 0x050B14)
    static let surface = Color(hex: 0x0E1A2B)
    static let surface2 = Color(hex: 0x16263C)
    static let line = Color(hex: 0x16263C)
    static let lineStrong = Color(hex: 0x22364F)

    // Los dos lados del encaje
    /// Tú y la acción.
    static let accent = Color(hex: 0x1193FF)
    /// Texto sobre el acento (nunca blanco sobre azul).
    static let onAccent = Color(hex: 0x021325)
    static let accentSoft = Color(hex: 0x0B2440)
    /// Texto sobre `accentSoft`.
    static let onAccentSoft = Color(hex: 0x7FC4FF)
    /// La otra persona, en blanco.
    static let accentAlt = Color(hex: 0xF2F7FD)
    static let accentAltSoft = Color(hex: 0x16263C)
    /// Lo compartido.
    static let encaje = Color(hex: 0xF2F7FD)
    static let accentDeep = Color(hex: 0x0B6FC4)

    /// Faros: el color compartido para encontrarse en el bar.
    static let faro: [Color] = [0x1193FF, 0x7FC4FF, 0xF2F7FD, 0x0B6FC4, 0xB9DCFF].map { Color(hex: $0) }
    /// Colores de los avatares a ciegas.
    static let blindPalette: [Color] = faro

    static let textPrimary = Color(hex: 0xF2F7FD)
    static let textSecondary = Color(hex: 0xA9BCD3)
    /// No sobre `surface2`: baja de contraste.
    static let textTertiary = Color(hex: 0x7F93AB)

    // Medidas
    static let margin: CGFloat = 20
    static let buttonHeight: CGFloat = 50
    static let minTouch: CGFloat = 44
    static let controlRadius: CGFloat = 10
    static let cornerRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20

    // Tipografía: Allo en titulares, con respaldo redondeado del sistema si no carga.
    static let alloName = "Allo Variable"
    static let alloDisponible: Bool = UIFont(name: alloName, size: 12) != nil

    /// Titulares. Escala con Dynamic Type respecto a un estilo de texto.
    static func display(_ size: CGFloat, weight: Font.Weight = .bold, relativeTo style: Font.TextStyle = .title) -> Font {
        alloDisponible
            ? .custom(alloName, size: size, relativeTo: style).weight(weight)
            : .system(size: size, weight: weight, design: .rounded)
    }
    static func body(_ size: CGFloat = 17) -> Font { .system(size: size) }
    static func data(_ size: CGFloat) -> Font { .system(size: size, weight: .medium, design: .rounded).monospacedDigit() }

    // Movimiento
    static let encajeMotion = Animation.timingCurve(0.2, 0.9, 0.1, 1, duration: 0.72)
    static let estadoMotion = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.24)
    /// Muelle de las pulsaciones y apariciones.
    static let muelle = Animation.spring(response: 0.34, dampingFraction: 0.72)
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

/// Cristal de la guía: `glassEffect` en iOS 26, material en 17-18. Respeta Reducir transparencia.
private struct SuperficieCristal: ViewModifier {
    let tinte: Color?
    @Environment(\.accessibilityReduceTransparency) private var solido

    @ViewBuilder func body(content: Content) -> some View {
        if solido {
            content.background(tinte ?? Theme.surface2, in: .capsule)
        } else if #available(iOS 26.0, *) {
            content.glassEffect(tinte.map { Glass.regular.tint($0).interactive() } ?? Glass.regular.interactive(), in: .capsule)
        } else {
            content.background {
                Capsule().fill(.ultraThinMaterial)
                if let tinte { Capsule().fill(tinte.opacity(0.85)) }
            }
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.onAccent)
            .modifier(SuperficieCristal(tinte: Theme.accent))
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.muelle, value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .medium), trigger: configuration.isPressed) { _, pulsado in pulsado }
            .contentShape(.capsule)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.textPrimary)
            .modifier(SuperficieCristal(tinte: nil))
            .overlay(Capsule().strokeBorder(Theme.lineStrong))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.muelle, value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, pulsado in pulsado }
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
                    .strokeBorder(highlighted ? Theme.accent : Theme.lineStrong, lineWidth: highlighted ? 1.5 : 1)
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
