import SwiftUI

/// La red comparte los colores del resto de pantallas claras.
enum Red {
    static let fondo = Theme.cielo
    static let tarjeta = Color.white.opacity(0.95)
    static let capa = Theme.hielo
    static let linea = Theme.cielo
    static let accion = Theme.accent
    static let sobreAccion = Theme.noche
    static let texto = Theme.noche
    static let textoSecundario = Theme.noche
    static let textoTerciario = Theme.pizarra
    static let accentSoft = Theme.hielo
    static let sobreAccentSoft = Theme.noche
    static let otro = Theme.noche
    static let otroSoft = Theme.hielo

    static let cardRadius: CGFloat = 20
    static let margin: CGFloat = 20
    static let minTouch: CGFloat = 44

    // Tipografía con estilos de texto (escala con Dynamic Type). Cuando entre Allo se cambia solo aquí.
    static let titular = Font.kith(.title2)
    static let titularPantalla = Font.kith(.title)
    static let cuerpo = Font.kith(.body)
    static let secundario = Font.kith(.subheadline)
    static let rotulo = Font.kith(.footnote).weight(.semibold)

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
            .font(.kith(.headline))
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
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(Red.texto)
            .background(Red.capa, in: .capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == BotonPrincipal { static var redPrincipal: BotonPrincipal { BotonPrincipal() } }
extension ButtonStyle where Self == BotonSecundario { static var redSecundario: BotonSecundario { BotonSecundario() } }
