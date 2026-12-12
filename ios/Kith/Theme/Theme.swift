import SwiftUI

/// Único sitio con la marca (azul Nova, ronda 3: `brand/kith/tokens.css`). Para rebrandear se cambia este archivo.
/// Sobre azul la tinta es noche (5,62:1); blanco sobre azul no pasa (3,16:1). Sobre noche: blanco, cielo o bruma.
enum Theme {
    static let appName = "Kith"

    // MARK: Paleta de marca
    static let azul = Color(hex: 0x1193FF)
    static let azul700 = Color(hex: 0x066ABD)
    static let noche = Color(hex: 0x03192E)
    static let cielo = Color(hex: 0xAAD8FF)
    static let hielo = Color(hex: 0xE4F0FB)
    static let niebla = Color(hex: 0xF6F8FB)
    static let pizarra = Color(hex: 0x4A5F75)
    static let bruma = Color(hex: 0xB4C6D9)
    /// Borde de campos sobre blanco (3,37:1).
    static let lineaFuerte = Color(hex: 0x7A8EA3)

    // MARK: Roles de la app (fondo noche)
    static let background = noche
    /// Superficies sobre noche: dos pasos hacia el azul oscuro de Nova (blue-900).
    static let surface = Color(hex: 0x0A2A47)
    static let surface2 = Color(hex: 0x123C60)
    static let line = Color(hex: 0x1F4D78)
    static let accent = azul
    static let onAccent = noche
    /// Segundo lado del encaje ("lo que gana la otra persona").
    static let accentAlt = cielo
    static let accentDeep = azul700
    /// Colores de los avatares a ciegas (todos de la paleta).
    static let blindPalette: [Color] = [azul, cielo, azul700, bruma, hielo, Color(hex: 0x003B6C)]
    static let textPrimary = Color.white
    static let textSecondary = bruma

    static let margin: CGFloat = 20
    static let buttonHeight: CGFloat = 50
    static let minTouch: CGFloat = 44
    static let cornerRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20
}

// MARK: - Tipografía

extension Font {
    /// Gabarito (titulares, 700/800).
    static func kithDisplay(_ size: CGFloat, _ weight: Font.Weight = .heavy, relativeTo: Font.TextStyle = .title) -> Font {
        .custom("Gabarito", size: size, relativeTo: relativeTo).weight(weight)
    }
    /// Onest (texto y interfaz, 400-600).
    static func kithTexto(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo: Font.TextStyle = .body) -> Font {
        .custom("Onest", size: size, relativeTo: relativeTo).weight(weight)
    }
    /// Martian Mono (cifras y datos).
    static func kithDato(_ size: CGFloat, _ weight: Font.Weight = .medium, relativeTo: Font.TextStyle = .body) -> Font {
        .custom("Martian Mono", size: size, relativeTo: relativeTo).weight(weight)
    }

    /// Los estilos de sistema, en la tipografía de la marca: títulos en Gabarito, el resto en Onest.
    static func kith(_ estilo: Font.TextStyle, _ peso: Font.Weight? = nil) -> Font {
        switch estilo {
        case .largeTitle: .kithDisplay(34, peso ?? .heavy, relativeTo: estilo)
        case .title: .kithDisplay(28, peso ?? .heavy, relativeTo: estilo)
        case .title2: .kithDisplay(22, peso ?? .bold, relativeTo: estilo)
        case .title3: .kithDisplay(20, peso ?? .bold, relativeTo: estilo)
        case .headline: .kithTexto(17, peso ?? .semibold, relativeTo: estilo)
        case .callout: .kithTexto(16, peso ?? .regular, relativeTo: estilo)
        case .subheadline: .kithTexto(15, peso ?? .regular, relativeTo: estilo)
        case .footnote: .kithTexto(13, peso ?? .regular, relativeTo: estilo)
        case .caption: .kithTexto(12, peso ?? .regular, relativeTo: estilo)
        case .caption2: .kithTexto(11, peso ?? .regular, relativeTo: estilo)
        default: .kithTexto(17, peso ?? .regular, relativeTo: .body)
        }
    }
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
    /// Sobre fondos azules o claros el botón es noche con texto blanco; sobre noche, azul con texto noche.
    var sobreClaro = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(sobreClaro ? Color.white : Theme.onAccent)
            .background((sobreClaro ? Theme.noche : Theme.accent).opacity(isEnabled ? 1 : 0.35), in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(.capsule)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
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
    /// Botón principal sobre azul o fondo claro: noche con texto blanco.
    static var kithPrimarySobreClaro: PrimaryButtonStyle { PrimaryButtonStyle(sobreClaro: true) }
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
        font(.kith(.caption, .semibold))
            .textCase(.uppercase)
            .foregroundStyle(Theme.cielo)
    }
}
