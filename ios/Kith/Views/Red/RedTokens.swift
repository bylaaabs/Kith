import SwiftUI

/// La red vive sobre el azul de Kith: listas en cristal con texto blanco y "documentos" en tarjeta blanca.
enum Red {
    /// Nada en cielo plano: el fondo es el azul (y encima, `FondoKith`).
    static let fondo = Theme.azul
    static let tarjeta = Color.white.opacity(0.94)
    static let capa = Theme.hielo
    /// Visible sobre blanco.
    static let linea = Theme.bruma
    static let accion = Theme.accent
    static let sobreAccion = Theme.noche
    static let texto = Theme.noche
    static let textoSecundario = Theme.pizarra
    static let textoTerciario = Theme.lineaFuerte
    static let accentSoft = Theme.cieloSuave
    static let sobreAccentSoft = Theme.azul700
    static let otro = Theme.noche
    static let otroSoft = Theme.hielo

    static let cardRadius: CGFloat = Theme.cardRadius
    static let margin: CGFloat = 20
    static let minTouch: CGFloat = 44

    // Tipografía Allo vía Font.kith, con estilos de texto (escala con Dynamic Type).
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

/// Botón secundario sobre el azul: cápsula de cristal con texto blanco y filo blanco, con el mismo hundido y vibración que el principal.
struct BotonSecundario: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(.white)
            .kithGlass(in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.55), lineWidth: 1.5))
            .scaleEffect(configuration.isPressed && !reducirMovimiento ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in pulsado }
            .contentShape(.capsule)
    }
}

/// El botón principal sobre el azul: blanco con texto noche, muelle y vibración (el mismo que en la bienvenida).
extension ButtonStyle where Self == BotonBlancoKith { static var redPrincipal: BotonBlancoKith { BotonBlancoKith() } }
extension ButtonStyle where Self == BotonSecundario { static var redSecundario: BotonSecundario { BotonSecundario() } }

/// Brillo de carga: una pasada de luz cada 1,4 s sobre las filas fantasma. Quieto con Reducir movimiento.
struct BrilloCarga: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var fase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                if !reducirMovimiento {
                    GeometryReader { geo in
                        LinearGradient(colors: [.clear, Color.white.opacity(0.25), .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: geo.size.width)
                            .offset(x: fase * geo.size.width)
                    }
                    .allowsHitTesting(false)
                    .onAppear {
                        withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { fase = 1 }
                    }
                }
            }
            .clipShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}

extension View {
    func brilloCarga() -> some View { modifier(BrilloCarga()) }
}
