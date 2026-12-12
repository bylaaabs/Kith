import SwiftUI

/// Tokens de la marca azul (issue #57, rama `.propia` de Ángel) para esta pantalla.
/// `Theme.swift` de esta rama sigue siendo el teal viejo y no se toca desde aquí, así que toda la pantalla
/// lee SOLO de este enum (ningún hex fuera). Cuando `Theme.swift` traiga los tokens, se sustituye cada
/// valor por su `Theme.*` en este único sitio.
enum Red {
    static let fondo = Color(hex: 0x050B14)
    static let tarjeta = Color(hex: 0x0E1A2B)
    static let capa = Color(hex: 0x16263C)
    static let linea = Color(hex: 0x22364F)
    /// Tú y la acción.
    static let accion = Color(hex: 0x1193FF)
    /// Texto sobre azul (nunca blanco sobre #1193FF).
    static let sobreAccion = Color(hex: 0x021325)
    static let texto = Color(hex: 0xF2F7FD)
    static let textoSecundario = Color(hex: 0xA9BCD3)
    /// No usar sobre `capa`: baja de contraste.
    static let textoTerciario = Color(hex: 0x7F93AB)
    /// Chip "Te aporta": fondo y texto.
    static let accentSoft = Color(hex: 0x0B2440)
    static let sobreAccentSoft = Color(hex: 0x7FC4FF)
    /// La otra persona y lo compartido, en blanco. Chip "Le aportas": fondo `otroSoft`.
    static let otro = Color(hex: 0xF2F7FD)
    static let otroSoft = Color(hex: 0x16263C)

    static let cardRadius: CGFloat = 20
    static let margin: CGFloat = 20
    static let minTouch: CGFloat = 44

    // Tipografía con estilos de texto (escala con Dynamic Type). Cuando entre Allo se cambia solo aquí.
    static let titular = Font.system(.title2, design: .rounded, weight: .bold)
    static let titularPantalla = Font.system(.title, design: .rounded, weight: .bold)
    static let cuerpo = Font.system(.body)
    static let secundario = Font.system(.subheadline)
    static let rotulo = Font.system(.footnote, weight: .semibold)

    // Movimiento de marca.
    static let encaje = Animation.timingCurve(0.2, 0.9, 0.1, 1, duration: 0.72)
    static let estado = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.24)
}

/// Aparición escalonada: opacidad y subida de 16 pt, 50 ms entre elementos. Con Reducir movimiento, solo fundido.
struct AparicionEscalonada: ViewModifier {
    let indice: Int
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || reducirMovimiento ? 0 : 16)
            .onAppear {
                withAnimation(reducirMovimiento
                    ? .easeIn(duration: 0.2)
                    : .smooth(duration: 0.5).delay(0.05 * Double(indice))) {
                    visible = true
                }
            }
    }
}

extension View {
    func aparicion(_ indice: Int) -> some View { modifier(AparicionEscalonada(indice: indice)) }
}

/// Botón principal de la pantalla (50 pt, cápsula azul con texto oscuro).
struct BotonPrincipal: ButtonStyle {
    @Environment(\.isEnabled) private var activo

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(Red.sobreAccion)
            .background(Red.accion.opacity(activo ? 1 : 0.4), in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(.capsule)
    }
}

/// Botón secundario: cápsula de capa, sin borde.
struct BotonSecundario: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(Red.texto)
            .background(Red.capa, in: .capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == BotonPrincipal { static var redPrincipal: BotonPrincipal { BotonPrincipal() } }
extension ButtonStyle where Self == BotonSecundario { static var redSecundario: BotonSecundario { BotonSecundario() } }
