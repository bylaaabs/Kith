import Foundation

/// ¿Estás dentro del radio del evento? Distancia por haversine, sin CoreLocation para poder probarla.
nonisolated enum Geocerca {
    static let radioPorDefecto: Double = 250

    static func metros(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let r = 6_371_000.0
        let dLat = (lat2 - lat1) * .pi / 180, dLon = (lon2 - lon1) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2) + cos(lat1 * .pi / 180) * cos(lat2 * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * atan2(sqrt(a), sqrt(1 - a))
    }

    static func distancia(a evento: Evento, lat: Double, lon: Double) -> Double? {
        guard let eLat = evento.lat, let eLon = evento.lon else { return nil }
        return metros(lat1: lat, lon1: lon, lat2: eLat, lon2: eLon)
    }

    static func dentro(de evento: Evento, lat: Double, lon: Double) -> Bool {
        guard let d = distancia(a: evento, lat: lat, lon: lon) else { return false }
        return d <= (evento.radioM ?? radioPorDefecto)
    }
}

/// Cuenta atrás hasta la próxima tirada (los lunes).
nonisolated enum Tirada {
    static func diasHastaLunes(desde fecha: Date = .now, calendario: Calendar = Calendar(identifier: .iso8601)) -> Int {
        let dia = calendario.component(.weekday, from: fecha) // 1 = domingo, 2 = lunes
        let faltan = (9 - dia) % 7
        return faltan == 0 ? 7 : faltan
    }

    static func textoCuentaAtras(desde fecha: Date = .now) -> String {
        switch diasHastaLunes(desde: fecha) {
        case 1: "Nuevas mañana"
        case 7: "Nuevas el próximo lunes"
        case let n: "Nuevas el lunes · \(n) días"
        }
    }
}
