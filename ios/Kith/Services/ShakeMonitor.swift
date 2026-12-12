import CoreMotion
import Foundation

/// Escucha el acelerómetro y avisa cuando se agita el móvil (lógica en `ShakeDetector`).
@Observable
final class ShakeMonitor {
    private(set) var isAvailable: Bool
    var onShake: (() -> Void)?

    @ObservationIgnored private let manager = CMMotionManager()
    @ObservationIgnored private var detector = ShakeDetector()

    init() {
        isAvailable = manager.isDeviceMotionAvailable
    }

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        detector = ShakeDetector()
        manager.deviceMotionUpdateInterval = 1.0 / 50
        manager.startDeviceMotionUpdates(to: .main, withHandler: ShakeBridge.handler { [weak self] magnitude, time in
            self?.sample(magnitude: magnitude, time: time)
        })
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }

    /// También se usa desde el simulador (botón) y desde los tests.
    func sample(magnitude: Double, time: TimeInterval) {
        if detector.add(magnitude: magnitude, at: time) { onShake?() }
    }
}

private nonisolated enum ShakeBridge {
    /// La cola es `.main`, así que el cierre se ejecuta en el hilo principal.
    static func handler(_ body: @escaping @MainActor (Double, TimeInterval) -> Void) -> CMDeviceMotionHandler {
        { motion, _ in
            guard let motion else { return }
            let a = motion.userAcceleration
            let magnitude = ShakeDetector.magnitude(x: a.x, y: a.y, z: a.z)
            let time = motion.timestamp
            MainActor.assumeIsolated { body(magnitude, time) }
        }
    }
}
