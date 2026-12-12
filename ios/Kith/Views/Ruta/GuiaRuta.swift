import CoreLocation
import Observation

/// Ubicación "mientras se usa" y orientación del móvil para la ruta y la brújula. Solo mientras la pantalla está abierta.
@Observable
final class GuiaRuta: NSObject, CLLocationManagerDelegate {
    enum Permiso { case pendiente, concedido, denegado }

    private(set) var latitud: Double?
    private(set) var longitud: Double?
    /// Grados desde el norte hacia donde mira el móvil. `nil` sin brújula (simulador) o mientras calibra.
    private(set) var orientacion: Double?
    private(set) var permiso: Permiso = .pendiente
    let hayBrujula = CLLocationManager.headingAvailable()

    @ObservationIgnored private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.headingFilter = 1
        permiso = Self.permiso(manager.authorizationStatus)
    }

    var tieneUbicacion: Bool { latitud != nil && longitud != nil }

    func empezar() {
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: arrancarSensores()
        default: permiso = .denegado
        }
    }

    func parar() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
    }

    private func arrancarSensores() {
        manager.startUpdatingLocation()
        if hayBrujula { manager.startUpdatingHeading() }
    }

    private static func permiso(_ estado: CLAuthorizationStatus) -> Permiso {
        switch estado {
        case .authorizedWhenInUse, .authorizedAlways: .concedido
        case .denied, .restricted: .denegado
        default: .pendiente
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let estado = manager.authorizationStatus
        MainActor.assumeIsolated {
            permiso = Self.permiso(estado)
            if permiso == .concedido { arrancarSensores() }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.last?.coordinate else { return }
        let lat = c.latitude, lon = c.longitude
        MainActor.assumeIsolated {
            latitud = lat
            longitud = lon
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let grados = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        MainActor.assumeIsolated { orientacion = grados }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {}
}
