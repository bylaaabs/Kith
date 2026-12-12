import CoreHaptics
import SwiftUI
import UIKit

/// Único sitio con las vibraciones y el movimiento del alta. Las intensidades suben con la importancia del momento:
/// ambiente (0,2-0,3) < toque (0,4-0,5) < confirmación (0,7) < grabar (rígido) < éxito.
enum Haptics {
    // MARK: Ambiente: casi no se nota, acompaña lo que aparece en pantalla.
    /// Los dos anillos de la bienvenida terminan de juntarse.
    static let anillosAsentados = SensoryFeedback.impact(flexibility: .soft, intensity: 0.3)
    /// Cada mensaje nuevo del agente en la entrevista.
    static let mensajeAgente = SensoryFeedback.impact(flexibility: .soft, intensity: 0.3)
    /// Cada bloque del perfil importado que aparece, en cascada (sube un poco en cada bloque).
    static func bloquePerfil(_ indice: Int) -> SensoryFeedback {
        .impact(flexibility: .soft, intensity: min(0.2 + Double(indice) * 0.05, 0.4))
    }

    // MARK: Toque: lo que hace el dedo.
    /// Hundir un botón principal (press down).
    static let pulsar = SensoryFeedback.impact(flexibility: .soft, intensity: 0.4)
    /// Enviar una respuesta escrita.
    static let enviar = SensoryFeedback.impact(weight: .light, intensity: 0.5)

    // MARK: Confirmación y voz.
    /// La acción del botón se ha lanzado (soltar el dedo).
    static let confirmar = SensoryFeedback.impact(weight: .medium, intensity: 0.7)
    static let grabarEmpieza = SensoryFeedback.impact(flexibility: .rigid, intensity: 0.8)
    static let grabarPara = SensoryFeedback.impact(flexibility: .rigid, intensity: 0.55)

    /// Versión imperativa de `confirmar` para botones que cambian de pantalla (la vista se va antes de vibrar).
    static func confirmarAhora() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.7)
    }

    /// Lo pone la bienvenida al aparecer; el perfil lo consume para celebrar la entrada solo si se viene de entrar
    /// (y no al reabrir la app con la sesión guardada).
    static var vieneDeBienvenida = false
}

/// Patrón propio de Core Haptics para cerrar el alta: dos pulsos suaves que suben, como los dos anillos que se juntan.
@MainActor
final class PatronAnillos {
    static let shared = PatronAnillos()
    private var engine: CHHapticEngine?

    func reproducir() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            let engine = try motor()
            try engine.start()
            try engine.makePlayer(with: Self.patron()).start(atTime: CHHapticTimeImmediate)
        } catch {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func motor() throws -> CHHapticEngine {
        if let engine { return engine }
        let nuevo = try CHHapticEngine()
        // Solo vibración: no toca la sesión de audio que usa la voz de la entrevista.
        nuevo.playsHapticsOnly = true
        nuevo.isAutoShutdownEnabled = true
        engine = nuevo
        return nuevo
    }

    private static func patron() throws -> CHHapticPattern {
        func pulso(_ t: TimeInterval, intensidad: Float, nitidez: Float) -> CHHapticEvent {
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensidad),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: nitidez),
            ], relativeTime: t)
        }
        return try CHHapticPattern(events: [
            pulso(0, intensidad: 0.45, nitidez: 0.2),
            pulso(0.13, intensidad: 0.85, nitidez: 0.4),
        ], parameters: [])
    }
}

// MARK: - Movimiento

/// Botón que se hunde un poco al pulsar y vuelve con un muelle suave. Envuelve el estilo de la marca.
struct SoftPressStyle<Base: ButtonStyle>: ButtonStyle {
    let base: Base
    /// Para botones sin estilo de marca: atenúa cuando están desactivados, como el estilo por defecto.
    var atenuarDesactivado = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        base.makeBody(configuration: configuration)
            .opacity(atenuarDesactivado && !isEnabled ? 0.45 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.spring(duration: 0.3, bounce: 0.2), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in pulsado }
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

/// Cambio de paso del alta (bienvenida → perfil → entrevista): fade con un desplazamiento corto.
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
