import CoreLocation
import Observation

/// Ubicación "mientras se usa" y orientación del móvil para la ruta y la brújula. Solo mientras la pantalla está abierta.
@Observable
final class GuiaRuta: NSObject, CLLocationManagerDelegate {
    /// `sinSenal`: hay permiso pero CoreLocation no da posición (Localización apagada en el iPhone, interior, modo avión).
    enum Permiso { case pendiente, concedido, denegado, sinSenal }

    private(set) var latitud: Double?
    private(set) var longitud: Double?
    /// Radio de error de la última posición, en metros.
    private(set) var precision: Double?
    /// Grados desde el norte hacia donde mira el móvil. `nil` sin brújula (simulador) o mientras calibra.
    private(set) var orientacion: Double?
    private(set) var permiso: Permiso = .pendiente
    /// La Localización está apagada para todo el iPhone (no solo para Kith).
    private(set) var localizacionApagada = false
    let hayBrujula = CLLocationManager.headingAvailable()

    /// Peor precisión que se acepta: más allá, la posición no sirve para guiar.
    static let precisionMaxima = 100.0

    @ObservationIgnored private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.headingFilter = 1
        manager.activityType = .fitness
        permiso = Self.permiso(manager.authorizationStatus)
    }

    var tieneUbicacion: Bool { latitud != nil && longitud != nil }

    func empezar() {
        if permiso == .sinSenal { permiso = .concedido }
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: arrancarSensores()
        default: permiso = .denegado
        }
        // Fuera del hilo principal (Apple avisa de que puede bloquear la interfaz).
        Task {
            let encendida = await Task.detached { CLLocationManager.locationServicesEnabled() }.value
            localizacionApagada = !encendida
            if !encendida, permiso != .denegado { permiso = .sinSenal }
        }
    }

    /// Ha pasado el tiempo sin posición: lo decimos en vez de dejar el spinner para siempre.
    func sinRespuesta() {
        guard !tieneUbicacion, permiso == .concedido else { return }
        permiso = .sinSenal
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
        guard let l = locations.last, l.horizontalAccuracy >= 0 else { return }
        let lat = l.coordinate.latitude, lon = l.coordinate.longitude, prec = l.horizontalAccuracy
        MainActor.assumeIsolated {
            // Una posición mala solo vale para empezar (algo que enseñar); después se ignora para no saltar.
            if prec > Self.precisionMaxima, tieneUbicacion { return }
            latitud = lat
            longitud = lon
            precision = prec
            if permiso == .sinSenal { permiso = .concedido }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let grados = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        MainActor.assumeIsolated { orientacion = grados }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let codigo = (error as? CLError)?.code
        MainActor.assumeIsolated {
            switch codigo {
            case .denied?:
                permiso = .denegado
                parar()
            // Desconocida por ahora: CoreLocation sigue intentándolo; el tiempo de espera de la vista decide.
            case .locationUnknown?, .headingFailure?: break
            default:
                if !tieneUbicacion { permiso = .sinSenal }
            }
        }
    }
}
