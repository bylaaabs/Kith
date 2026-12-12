import CoreLocation
import Observation

/// Ubicación "mientras se usa" para saber si estás dentro del evento. Solo se pide cuando hay un evento con geocerca.
@Observable
final class UbicacionEvento: NSObject, CLLocationManagerDelegate {
    private(set) var latitud: Double?
    private(set) var longitud: Double?
    private(set) var denegada = false

    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private var activa = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = 25
    }

    func vigilar() {
        activa = true
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.startUpdatingLocation()
        default: denegada = true
        }
    }

    func parar() {
        activa = false
        manager.stopUpdatingLocation()
    }

    func dentro(de evento: Evento) -> Bool {
        guard let latitud, let longitud else { return false }
        return Geocerca.dentro(de: evento, lat: latitud, lon: longitud)
    }

    func distancia(a evento: Evento) -> Double? {
        guard let latitud, let longitud else { return nil }
        return Geocerca.distancia(a: evento, lat: latitud, lon: longitud)
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let estado = manager.authorizationStatus
        MainActor.assumeIsolated {
            denegada = estado == .denied || estado == .restricted
            if activa, estado == .authorizedWhenInUse || estado == .authorizedAlways { self.manager.startUpdatingLocation() }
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

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {}
}
