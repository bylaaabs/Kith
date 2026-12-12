import CoreHaptics
import Foundation

/// Un latido de Buscar: cada cuánto suena, con qué fuerza y qué tan seco.
nonisolated struct Latido: Equatable, Sendable {
    let intervalo: TimeInterval
    let intensidad: Float
    let nitidez: Float
}

/// Distancia → latido, como en la app Buscar: cuanto más cerca, más rápido y más fuerte.
/// - Más de 10 m: un pulso muy suave cada 2 s (sabes que la búsqueda sigue viva).
/// - De 10 a 1,5 m: el intervalo baja de 1,2 a 0,4 s y la intensidad sube de 0,3 a 0,8.
/// - 1,5 m o menos (cara a cara): se queda en el tope, 0,4 s y 0,8.
nonisolated enum LatidoEncuentro {
    static let lejos: Float = 10
    static let caraACara: Float = 1.5

    static func latido(distancia: Float?) -> Latido? {
        guard let d = distancia, d.isFinite, d >= 0 else { return nil }
        if d > lejos { return Latido(intervalo: 2.0, intensidad: 0.2, nitidez: 0.15) }
        if d <= caraACara { return Latido(intervalo: 0.4, intensidad: 0.8, nitidez: 0.7) }
        let t = Double((lejos - d) / (lejos - caraACara)) // 0 a 10 m, 1 a 1,5 m
        return Latido(
            intervalo: 1.2 - 0.8 * t,
            intensidad: Float(0.3 + 0.5 * t),
            nitidez: Float(0.3 + 0.4 * t))
    }
}

/// Tiempos del revelado (desde que aparece la pantalla). La vista y el patrón háptico leen los mismos.
nonisolated enum TiempoRevelado {
    /// Tres pulsos que suben mientras los anillos se acercan y se solapan.
    static let pulsos: [TimeInterval] = [0, 0.35, 0.7]
    /// Los anillos se funden (offset 0) y salta el destello.
    static let fundido: TimeInterval = 0.55
    /// Aparece la foto; el nombre llega `escalon` después, con el golpe final.
    static let persona: TimeInterval = 0.95
    static let escalon: TimeInterval = 0.05
    static var nombre: TimeInterval { persona + escalon }
}

/// Hápticos del encuentro (Buscar, cara a cara, tap y revelado) con Core Haptics.
/// El motor se arranca y se para con la pantalla del encuentro y se recupera solo si el sistema lo
/// resetea o lo para (llamada, segundo plano). Sin hápticos en el dispositivo no hace nada.
final class HapticsEncuentro {
    private let soportado = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private var engine: CHHapticEngine?
    private var activo = false
    private var enMarcha = false
    private var ultimoPulso: ContinuousClock.Instant?

    /// Tiempo desde el último pulso pedido, de cualquier tipo (nil si aún no ha habido ninguno).
    var desdeUltimoPulso: Duration? { ultimoPulso.map { .now - $0 } }

    func arrancar() {
        activo = true
        guard soportado else { return }
        if engine == nil { crearMotor() }
        encender()
    }

    func parar() {
        activo = false
        enMarcha = false
        engine?.stop()
        engine = nil
        ultimoPulso = nil
    }

    /// Un latido de Buscar.
    func latido(_ l: Latido) {
        reproducir([transient(l.intensidad, l.nitidez)])
    }

    /// Al entrar en cara a cara: pulso doble marcado.
    func caraACara() {
        reproducir([transient(0.85, 0.6), transient(1.0, 0.7, en: 0.13)])
    }

    /// Al detectar el tap: golpe seco con un poco de cuerpo detrás.
    func tap() {
        reproducir([
            transient(1.0, 0.9),
            CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.55),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15),
            ], relativeTime: 0.01, duration: 0.14),
        ])
    }

    /// Revelado: tres pulsos que suben y un golpe al aparecer el nombre. Con «Reducir movimiento», uno solo.
    func revelado(reducirMovimiento: Bool) {
        if reducirMovimiento {
            reproducir([transient(0.8, 0.5)])
            return
        }
        let subida: [(Float, Float)] = [(0.35, 0.3), (0.55, 0.45), (0.75, 0.6)]
        var eventos = zip(TiempoRevelado.pulsos, subida).map { t, p in transient(p.0, p.1, en: t) }
        eventos.append(transient(1.0, 0.85, en: TiempoRevelado.nombre))
        reproducir(eventos)
    }

    // MARK: - Motor

    private func crearMotor() {
        do {
            let e = try CHHapticEngine()
            e.playsHapticsOnly = true
            e.isAutoShutdownEnabled = false
            // Core Haptics llama a estos bloques desde su propia cola: se saltan al hilo principal.
            e.resetHandler = { @Sendable [weak self] in
                guard let self else { return }
                Task { @MainActor in self.recuperar() }
            }
            e.stoppedHandler = { @Sendable [weak self] _ in
                guard let self else { return }
                Task { @MainActor in self.enMarcha = false }
            }
            engine = e
        } catch {
            engine = nil
        }
    }

    private func encender() {
        guard activo, let engine, !enMarcha else { return }
        do {
            try engine.start()
            enMarcha = true
        } catch {
            enMarcha = false
        }
    }

    /// Tras un reset del servidor de hápticos hay que volver a arrancar (los players se crean en cada pulso).
    private func recuperar() {
        enMarcha = false
        encender()
    }

    private func reproducir(_ eventos: [CHHapticEvent]) {
        guard activo else { return }
        // Cuenta aunque el dispositivo no vibre: el pulso visual va con el mismo reloj.
        ultimoPulso = .now
        guard soportado else { return }
        encender()
        guard let engine, enMarcha else { return }
        do {
            let player = try engine.makePlayer(with: CHHapticPattern(events: eventos, parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Si el motor se cayó entre medias, el siguiente pulso lo vuelve a arrancar.
            enMarcha = false
        }
    }

    private func transient(_ intensidad: Float, _ nitidez: Float, en t: TimeInterval = 0) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensidad),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: nitidez),
        ], relativeTime: t)
    }
}
