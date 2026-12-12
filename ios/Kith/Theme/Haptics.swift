import CoreHaptics
import SwiftUI
import UIKit

/// Único sitio con las vibraciones y el movimiento del alta. Las intensidades suben con la importancia del momento:
/// ambiente (0,3-0,45) < toque (0,4-0,5) < confirmación (0,7) < sello (rígido) < cuenta del odómetro, que crece hasta un golpe.
///
/// | Vibración | Cuándo |
/// |---|---|
/// | `.selection` (`elegir`, `pestaña`) | Elegir: un chip, una pestaña. |
/// | `avanzar` / `aterriza` | Avanzar de pantalla o aceptar (la tarjeta aterriza). |
/// | `contacto` | Un evento físico: el sobre toca la isla, el sello. |
/// | `pico` | Solo finales de verdad: 100 % del alta, valor revelado, match mutuo, choque de iPhone. Nunca dos en <1 s. |
/// | `aviso` | Fallos suaves (nunca `.error` en flujos de usuario). |
enum Haptics {
    // MARK: Ambiente: casi no se nota, acompaña lo que aparece en pantalla.
    /// Cada golpe del sobre al abrirse (solapa, tope, carta que sube).
    static let golpeSuave = SensoryFeedback.impact(flexibility: .soft, intensity: 0.3)
    static let golpeMedio = SensoryFeedback.impact(flexibility: .soft, intensity: 0.45)

    // MARK: Toque: lo que hace el dedo.
    /// Hundir un botón principal (press down).
    static let pulsar = SensoryFeedback.impact(flexibility: .soft, intensity: 0.4)
    /// Elegir o quitar un chip.
    static let elegir = SensoryFeedback.selection

    // MARK: Confirmación.
    /// La acción del botón se ha lanzado (soltar el dedo).
    static let confirmar = SensoryFeedback.impact(weight: .medium, intensity: 0.7)
    /// El sello de Kith cae sobre el sobre.
    static let sello = SensoryFeedback.impact(flexibility: .rigid, intensity: 0.9)

    // MARK: Navegación.
    /// Cambiar de pestaña.
    static let pestaña = SensoryFeedback.selection
    /// Avance automático del alta y avanzar pantalla.
    static let avanzar = SensoryFeedback.impact(flexibility: .soft, intensity: 0.5)

    // MARK: Tiers de recompensa.
    /// Tier B: aceptar, tarjeta que aterriza.
    static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)
    /// Evento físico: el sobre toca la isla, el sello.
    static let contacto = SensoryFeedback.impact(weight: .medium, intensity: 0.8)
    /// Solo Tier S/A: 100 % del alta, valor revelado, match mutuo, choque de iPhone. Nunca dos en <1 s.
    static let pico = SensoryFeedback.success
    /// Fallos suaves (nunca `.error` en flujos de usuario).
    static let aviso = SensoryFeedback.warning

    /// Versión imperativa de `confirmar` para botones que cambian de pantalla (la vista se va antes de vibrar).
    static func confirmarAhora() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.7)
    }
}

/// Patrones propios de Core Haptics del alta: dos pulsos que suben (anillos) y la cuenta del odómetro, que crece hasta un golpe.
@MainActor
final class PatronAnillos {
    static let shared = PatronAnillos()
    private var engine: CHHapticEngine?

    func reproducir() { lanzar(Self.patron) }

    /// Pulsos cada ~55 ms cuya fuerza sube durante `duracion`, y un golpe final seco.
    func crecer(duracion: TimeInterval) {
        lanzar { try Self.patronCrecer(duracion: duracion) }
    }

    /// Golpecitos rígidos y ligeros cada ~0,12 s, como el mecanismo de una impresora.
    func imprimir(duracion: TimeInterval) {
        lanzar {
            let n = max(2, Int(duracion / 0.12))
            return try CHHapticPattern(events: (0..<n).map { Self.pulso(Double($0) * 0.12, 0.32, 0.85) }, parameters: [])
        }
    }

    /// La cuenta del odómetro: toques rápidos al principio y cada vez más espaciados, como el número que va frenando.
    func contar(duracion: TimeInterval) {
        lanzar {
            let n = 16
            var eventos = (0..<n).map { i -> CHHapticEvent in
                let u = Double(i) / Double(n - 1)
                return Self.pulso(duracion * u * u, Float(0.3 + 0.3 * u), 0.7)
            }
            eventos.append(Self.pulso(duracion + 0.1, 0.5, 0.4))
            return try CHHapticPattern(events: eventos, parameters: [])
        }
    }

    /// El sobre sube a la Dynamic Island: 3 pulsos suaves que suben (0,35/0,55/0,75) a 0, 0,12 y 0,24 s
    /// y un golpe seco (1,0 / nitidez 0,8) a 0,42 s al cerrarse la isla.
    func envioIsla() {
        lanzar {
            try CHHapticPattern(events: [
                Self.pulso(0, 0.35, 0.3), Self.pulso(0.12, 0.55, 0.35),
                Self.pulso(0.24, 0.75, 0.4), Self.pulso(0.42, 1.0, 0.8),
            ], parameters: [])
        }
    }

    /// Dos corazones: un pulso suave y otro fuerte a 0,13 s (fusión del reveal y del match). Alias de `reproducir()`.
    func dosCorazones() { reproducir() }

    private func lanzar(_ patron: () throws -> CHHapticPattern) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            let engine = try motor()
            try engine.start()
            try engine.makePlayer(with: patron()).start(atTime: CHHapticTimeImmediate)
        } catch {
            // Un patrón propio que falla no gasta un `.success`.
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    private func motor() throws -> CHHapticEngine {
        if let engine { return engine }
        let nuevo = try CHHapticEngine()
        nuevo.playsHapticsOnly = true
        nuevo.isAutoShutdownEnabled = true
        engine = nuevo
        return nuevo
    }

    private static func pulso(_ t: TimeInterval, _ intensidad: Float, _ nitidez: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensidad),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: nitidez),
        ], relativeTime: t)
    }

    private static func patron() throws -> CHHapticPattern {
        try CHHapticPattern(events: [pulso(0, 0.45, 0.2), pulso(0.13, 0.85, 0.4)], parameters: [])
    }

    private static func patronCrecer(duracion: TimeInterval) throws -> CHHapticPattern {
        let paso = 0.055
        let n = max(2, Int(duracion / paso))
        var eventos = (0..<n).map { i -> CHHapticEvent in
            let t = Float(i) / Float(n - 1)
            return pulso(Double(i) * paso, 0.15 + 0.6 * t * t, 0.2 + 0.4 * t)
        }
        eventos.append(pulso(duracion + 0.08, 1, 0.9))
        return try CHHapticPattern(events: eventos, parameters: [])
    }
}

// MARK: - Movimiento

/// Botón que se hunde un poco al pulsar y vuelve con un muelle suave. Envuelve el estilo de la marca.
struct SoftPressStyle<Base: ButtonStyle>: ButtonStyle {
    let base: Base
    /// Para botones sin estilo de marca: atenúa cuando están desactivados, como el estilo por defecto.
    var atenuarDesactivado = false
    /// Vibra al hundir. El estilo de marca ya vibra: entonces no, para no dar dos golpes.
    var vibrar = true
    /// Se hunde al pulsar. El estilo de marca ya se hunde: entonces no.
    var hundir = true
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        base.makeBody(configuration: configuration)
            .opacity(atenuarDesactivado && !isEnabled ? 0.45 : 1)
            .scaleEffect(hundir && configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(Theme.Movimiento.pulsar, value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in vibrar && pulsado }
    }
}

extension SoftPressStyle where Base == PrimaryButtonStyle {
    /// El estilo de marca ya se hunde y vibra: el envoltorio no añade nada (un solo golpe por pulsación).
    init(base: Base) {
        self.base = base
        self.vibrar = false
        self.hundir = false
    }
}

/// La etiqueta tal cual (`PlainButtonStyle` es primitivo y no se puede envolver).
struct LabelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

extension ButtonStyle where Self == SoftPressStyle<LabelButtonStyle> {
    /// Botón redondo o de icono: sin estilo de marca, con hundido y vibración al pulsar.
    static var softPlain: SoftPressStyle<LabelButtonStyle> {
        SoftPressStyle(base: LabelButtonStyle(), atenuarDesactivado: true)
    }
}

/// Entrada escalonada: fade + 12 pt hacia arriba con un muelle suave, 50 ms entre elementos.
/// Con "Reducir movimiento" solo hay fade.
private struct EntradaSuave: ViewModifier {
    let visible: Bool
    let orden: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 12)
            .animation(reduceMotion
                       ? .easeOut(duration: 0.3)
                       : .spring(duration: 0.5, bounce: 0.15).delay(Double(orden) * 0.05),
                       value: visible)
    }
}

/// Cambio de pantalla del alta (bienvenida → preguntas): fade con un desplazamiento corto.
private struct TransicionPaso: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.transition(reduceMotion
                           ? .opacity
                           : .asymmetric(insertion: .opacity.combined(with: .offset(x: 24)),
                                         removal: .opacity.combined(with: .offset(x: -24))))
    }
}

extension View {
    func entradaSuave(_ visible: Bool, orden: Int) -> some View {
        modifier(EntradaSuave(visible: visible, orden: orden))
    }

    func transicionPaso() -> some View {
        modifier(TransicionPaso())
    }
}

// MARK: - Red (presentaciones e hitos)

extension Haptics {
    /// Algo bueno y social se ha completado (presentación hecha o aceptada, hito de red). Solo con el sí del servidor.
    static let presentado = SensoryFeedback.success
    /// Algo no ha salido (nunca .error).
    static let aviso = SensoryFeedback.warning
}

// MARK: - Quedadas

extension Haptics {
    /// Tier B: aceptar, proponer, una tarjeta que aterriza.
    static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)
    /// Tier A: la quedada queda confirmada por los dos / ya sois kith. Solo ahí.
    static let pico = SensoryFeedback.success
}
