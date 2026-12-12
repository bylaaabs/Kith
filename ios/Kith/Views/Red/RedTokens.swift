import SwiftUI

/// Alias de Mi red sobre `Theme` (marca azul, issue #57). No lleva valores propios salvo el azul claro del chip.
enum Red {
    static let fondo = Theme.background
    static let tarjeta = Theme.surface
    static let capa = Theme.surface2
    static let linea = Theme.lineStrong
    /// Tú y la acción.
    static let accion = Theme.accent
    /// Texto sobre azul (nunca blanco sobre #1193FF).
    static let sobreAccion = Theme.onAccent
    static let texto = Theme.textPrimary
    static let textoSecundario = Theme.textSecondary
    /// No usar sobre `capa`: baja de contraste.
    static let textoTerciario = Theme.textTertiary
    /// Chip "Te aporta": fondo y texto.
    static let accentSoft = Theme.accentSoft
    static let sobreAccentSoft = Theme.onAccentSoft
    /// La otra persona y lo compartido, en blanco. Chip "Le aportas": fondo `otroSoft`.
    static let otro = Theme.accentAlt
    static let otroSoft = Theme.accentAltSoft

    static let cardRadius = Theme.cardRadius
    static let margin = Theme.margin
    static let minTouch = Theme.minTouch

    // Tipografía: titulares en Allo (vía Theme), el resto con estilos del sistema (escala con Dynamic Type).
    static let titular = Theme.display(22, relativeTo: .title2)
    static let titularPantalla = Theme.display(28, relativeTo: .title)
    static let cuerpo = Font.system(.body)
    static let secundario = Font.system(.subheadline)
    static let rotulo = Font.system(.footnote, weight: .semibold)

    // Movimiento de marca.
    static let encaje = Theme.encajeMotion
    static let estado = Theme.estadoMotion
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
