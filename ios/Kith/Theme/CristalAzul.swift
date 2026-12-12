import SwiftUI

/// Contenido sobre el azul de marca: tinta blanca, cristal con tinte noche y un único radio.
/// Archivo aparte para no pisar `Theme.swift` ni `Haptics.swift`.
extension Theme {
    /// Texto sobre el azul: blanco. El texto pequeño, solo en semibold o más (blanco sobre #1193FF ≈ 3,2:1).
    static let tinta = Color.white
    static let tintaSuave = Color.white.opacity(0.85)
    /// Tinte del cristal sobre el azul: sube el contraste del blanco sin volver al bloque noche.
    static let cristalTinte = noche.opacity(0.22)
    static let cristalBorde = Color.white.opacity(0.24)

    /// Muelles de la tirada. El rebote solo sube en el match.
    enum Motion {
        /// Momentos normales (rebote ≤ 0,3).
        static let aterriza = Animation.spring(duration: 0.35, bounce: 0.2)
        /// Escalonado del texto.
        static let linea = Animation.spring(duration: 0.5, bounce: 0.12)
        /// Solo el match mutuo.
        static let pico = Animation.spring(duration: 0.6, bounce: 0.45)
        /// Con «Reducir movimiento».
        static let fundido = Animation.easeInOut(duration: 0.2)
        /// 80 ms entre líneas.
        static let escalon: Double = 0.08
        /// El segundo tiempo llega 280 ms después del primero.
        static let segundoLatido: Double = 0.28
    }
}

extension Haptics {
    /// La carta llega, el sí se ha enviado.
    static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)
    /// SOLO el match mutuo.
    static let pico = SensoryFeedback.success
    /// Algo no ha salido; nunca `.error`.
    static let aviso = SensoryFeedback.warning
}

/// Tarjeta sobre el azul: tinte noche + cristal del sistema + filo blanco, un solo radio.
struct KithCristal<S: InsettableShape>: ViewModifier {
    let shape: S
    func body(content: Content) -> some View {
        content
            .background(Theme.cristalTinte, in: shape)
            .kithGlass(in: shape)
            .overlay(shape.strokeBorder(Theme.cristalBorde, lineWidth: 1))
    }
}

extension View {
    func kithCristal<S: InsettableShape>(in shape: S) -> some View { modifier(KithCristal(shape: shape)) }
}

/// Acción principal sobre el azul: cápsula blanca con tinta azul700 (alto contraste).
struct BotonBlancoStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.azul700)
            .background(Color.white.opacity(isEnabled ? 1 : 0.5), in: .capsule)
            .shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 6)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == BotonBlancoStyle {
    static var kithBlanco: BotonBlancoStyle { .init() }
}

/// La gota del logo (la «i») encajada en su propio marco: `KithArtwork(.drop)` la dibuja en el marco del wordmark.
nonisolated struct GotaKith: Shape {
    func path(in rect: CGRect) -> Path {
        let base = KithArtwork(mark: .drop).path(in: CGRect(x: 0, y: 0, width: 976, height: 383))
        let caja = base.boundingRect
        guard caja.width > 0, caja.height > 0 else { return base }
        let escala = min(rect.width / caja.width, rect.height / caja.height)
        let t = CGAffineTransform(translationX: -caja.midX, y: -caja.midY)
            .concatenating(CGAffineTransform(scaleX: escala, y: escala))
            .concatenating(CGAffineTransform(translationX: rect.midX, y: rect.midY))
        return base.applying(t)
    }
}
