import CoreLocation
import Observation

/// Ubicación "mientras se usa" para saber si estás dentro del evento. Solo se pide cuando hay un evento con geocerca.
@Observable
final class UbicacionEvento: NSObject, CLLocationManagerDelegate {
    private(set) var latitud: Double?
    private(set) var longitud: Double?
    /// Precisión horizontal de la última lectura, en metros.
    private(set) var precision: Double?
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

    /// Aún no ha dicho ni sí ni no al permiso.
    var sinDecidir: Bool { manager.authorizationStatus == .notDetermined }

    /// Para agitar fuera de un evento: pide la ubicación si hace falta y espera una lectura (mientras el permiso
    /// está en pantalla, espera a que conteste). Nil si la deniega o no llega a tiempo.
    func esperarPosicion(segundos: Double = 5) async -> PosicionGPS? {
        vigilar()
        var fin = Date.now.addingTimeInterval(segundos)
        while posicion == nil, !denegada, !Task.isCancelled {
            if sinDecidir { fin = Date.now.addingTimeInterval(segundos) }
            if Date.now >= fin { break }
            try? await Task.sleep(for: .milliseconds(150))
        }
        return posicion
    }

    func parar() {
        activa = false
        manager.stopUpdatingLocation()
    }

    /// La última posición conocida, para que el servidor compruebe la geocerca en el check-in.
    var posicion: PosicionGPS? {
        guard let latitud, let longitud else { return nil }
        return PosicionGPS(lat: latitud, lon: longitud, precision: precision ?? 100)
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
        guard let l = locations.last, l.horizontalAccuracy >= 0 else { return }
        let lat = l.coordinate.latitude, lon = l.coordinate.longitude, acc = l.horizontalAccuracy
        MainActor.assumeIsolated {
            latitud = lat
            longitud = lon
            precision = acc
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {}
}
