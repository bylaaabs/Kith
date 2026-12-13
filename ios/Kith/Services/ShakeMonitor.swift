import CoreMotion
import Foundation
import UIKit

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

// MARK: - Agitar desde cualquier pantalla

/// Recoge el agitado del sistema (`UIWindow.motionEnded`) en toda la app y decide qué hacer con él:
/// nada (sin sesión, rebote o con el encuentro a pantalla completa), volver a buscar en la hoja abierta,
/// pasárselo a la pantalla del evento (que agita ella misma) o abrir la hoja "Agitar para conectar".
@MainActor
final class AgitarGlobal {
    static let shared = AgitarGlobal()

    enum Destino: Equatable { case nada, receptor, hoja, abrir }

    /// Solo con la sesión hecha (lo pone `MainTabView`): nunca en el alta.
    var activo = false
    /// Abre la pantalla del evento para agitar o, sin evento o sin check-in, la hoja que lo explica (lo pone `MainTabView`).
    var abrir: ((Date) -> Void)?
    /// La hoja está abierta: otro agitado vuelve a buscar.
    var enHoja: ((Date) -> Void)?
    /// Pantallas que recogen el agitar ellas mismas (EventView); manda la última.
    private var receptores: [(id: UUID, accion: () -> Void)] = []
    private var ultimo: Date = .distantPast

    /// Separación mínima entre dos agitados: el sistema y CoreMotion pueden avisar del mismo.
    nonisolated static let rebote: TimeInterval = 1.2

    nonisolated static func decidir(activo: Bool, desdeUltimo: TimeInterval, pantallaCompleta: Bool,
                                    hayReceptor: Bool, hojaAbierta: Bool) -> Destino {
        guard activo, desdeUltimo >= rebote, !pantallaCompleta else { return .nada }
        if hojaAbierta { return .hoja }
        return hayReceptor ? .receptor : .abrir
    }

    func registrar(_ accion: @escaping () -> Void) -> UUID {
        let id = UUID()
        receptores.append((id, accion))
        return id
    }

    func quitar(_ id: UUID?) {
        receptores.removeAll { $0.id == id }
    }

    /// Un agitado (del sistema, o forzado desde el botón de accesibilidad y `-kithAgitar 1`).
    @discardableResult
    func agitado(forzado: Bool = false, ahora: Date = .now) -> Destino {
        let destino = Self.decidir(activo: activo, desdeUltimo: forzado ? .infinity : ahora.timeIntervalSince(ultimo),
                                   pantallaCompleta: Self.hayPantallaCompleta(),
                                   hayReceptor: !receptores.isEmpty, hojaAbierta: enHoja != nil)
        guard destino != .nada else { return .nada }
        ultimo = ahora
        switch destino {
        case .receptor: receptores.last?.accion()
        case .hoja: golpe(); enHoja?(ahora)
        case .abrir: golpe(); abrir?(ahora)
        case .nada: break
        }
        return destino
    }

    /// Vibración fuerte: se nota aunque el móvil esté en movimiento.
    private func golpe() {
        let g = UIImpactFeedbackGenerator(style: .heavy)
        g.impactOccurred(intensity: 1)
    }

    /// Hay algo a pantalla completa (el encuentro, el match, la ruta): ahí no se interrumpe.
    static func hayPantallaCompleta() -> Bool {
        let escenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        for ventana in escenas.flatMap(\.windows) where !ventana.isHidden {
            var vc = ventana.rootViewController?.presentedViewController
            // La pantalla de agitar no cuenta (otro agitado vuelve a buscar); lo que se abra encima (el encuentro), sí.
            if ventana === AgitarVentana.shared.ventana { vc = vc?.presentedViewController }
            while let p = vc {
                if (p.modalPresentationStyle == .fullScreen || p.modalPresentationStyle == .overFullScreen), !p.isBeingDismissed {
                    return true
                }
                vc = p.presentedViewController
            }
        }
        return false
    }
}

extension UIWindow {
    /// El agitado del sistema llega aquí desde cualquier pantalla (también en el simulador: Device › Shake).
    override open func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake { AgitarGlobal.shared.agitado() }
        super.motionEnded(motion, with: event)
    }
}
