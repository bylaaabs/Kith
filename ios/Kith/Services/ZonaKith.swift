import CoreLocation
import Foundation

/// Zona aproximada para que el servidor calcule los minutos andando a cada café.
/// Nunca pide permiso por su cuenta: solo la manda si Kith ya puede usar la ubicación (ruta o evento),
/// redondeada a ~100 m en el iPhone (el servidor la deja en ~200 m) y como mucho cada 30 min si no cambia.
final class ZonaKith: NSObject, CLLocationManagerDelegate {
    static let shared = ZonaKith()

    private let manager = CLLocationManager()
    private var esperando: [CheckedContinuation<CLLocation?, Never>] = []
    private var ultima: (lat: Double, lon: Double, en: Date, token: String)?
    private static let cada: TimeInterval = 30 * 60

    override private init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    private var hayPermiso: Bool {
        let e = manager.authorizationStatus
        return e == .authorizedWhenInUse || e == .authorizedAlways
    }

    /// Pide una posición (si hay permiso) y la manda. `true` si el servidor tiene una zona nueva: toca recargar.
    @discardableResult
    func actualizar(_ app: AppModel) async -> Bool {
        guard hayPermiso, let p = await posicion() else { return false }
        return await enviar(lat: p.coordinate.latitude, lon: p.coordinate.longitude, app)
    }

    /// Manda una posición que ya se tiene (la ruta). `true` si se envió.
    @discardableResult
    func enviar(lat: Double, lon: Double, _ app: AppModel) async -> Bool {
        let r = (lat: (lat * 1000).rounded() / 1000, lon: (lon * 1000).rounded() / 1000)
        guard let token = app.token else { return false }
        if let u = ultima, u.token == token, u.lat == r.lat, u.lon == r.lon, Date().timeIntervalSince(u.en) < Self.cada { return false }
        guard await app.intentar(reintentos: 0, silencioso: true, { try await $0.compartirZona(lat: r.lat, lon: r.lon) }) != nil
        else { return false }
        ultima = (r.lat, r.lon, Date(), token)
        return true
    }

    private func posicion() async -> CLLocation? {
        if let l = manager.location, -l.timestamp.timeIntervalSinceNow < 300, l.horizontalAccuracy >= 0, l.horizontalAccuracy <= 500 { return l }
        return await withCheckedContinuation { c in
            esperando.append(c)
            if esperando.count == 1 { manager.requestLocation() }
            // Sin respuesta en 10 s (interior, sin señal): seguimos sin zona.
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(10))
                self?.terminar(nil)
            }
        }
    }

    private func terminar(_ l: CLLocation?) {
        let cs = esperando
        esperando = []
        cs.forEach { $0.resume(returning: l) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let l = locations.last
        MainActor.assumeIsolated { terminar(l) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        MainActor.assumeIsolated { terminar(nil) }
    }
}
