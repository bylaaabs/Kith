import Foundation

/// Cuentas de la brújula, sin MapKit ni CoreLocation: grados y metros entre dos coordenadas.
nonisolated enum Rumbo {
    private static let radioTierra = 6_371_000.0

    /// Rumbo inicial (gran círculo) de A a B, en grados de 0 a 360 desde el norte, en el sentido de las agujas.
    static func rumbo(latA: Double, lonA: Double, latB: Double, lonB: Double) -> Double {
        let f1 = latA * .pi / 180, f2 = latB * .pi / 180
        let dl = (lonB - lonA) * .pi / 180
        let y = sin(dl) * cos(f2)
        let x = cos(f1) * sin(f2) - sin(f1) * cos(f2) * cos(dl)
        return normalizar(atan2(y, x) * 180 / .pi)
    }

    /// Distancia en metros (haversine).
    static func distancia(latA: Double, lonA: Double, latB: Double, lonB: Double) -> Double {
        let f1 = latA * .pi / 180, f2 = latB * .pi / 180
        let df = f2 - f1, dl = (lonB - lonA) * .pi / 180
        let a = sin(df / 2) * sin(df / 2) + cos(f1) * cos(f2) * sin(dl / 2) * sin(dl / 2)
        return 2 * radioTierra * atan2(sqrt(a), sqrt(1 - a))
    }

    /// Ángulo de la flecha en pantalla: rumbo al sitio menos hacia dónde mira el móvil, entre -180 y 180.
    /// Sin orientación (simulador), la flecha marca el rumbo respecto al norte.
    static func relativo(rumbo: Double, orientacion: Double?) -> Double {
        let r = normalizar(rumbo - (orientacion ?? 0))
        return r > 180 ? r - 360 : r
    }

    /// La flecha apunta al frente (con margen): es el momento de seguir recto.
    static func alineado(_ relativo: Double, margen: Double = 12) -> Bool {
        abs(relativo) <= margen
    }

    /// Siguiente ángulo para animar la flecha por el camino corto (de 359° a 1° gira 2°, no 358°).
    static func acumular(anterior: Double, nuevo: Double) -> Double {
        var delta = normalizar(nuevo - anterior)
        if delta > 180 { delta -= 360 }
        return anterior + delta
    }

    static func normalizar(_ grados: Double) -> Double {
        let r = grados.truncatingRemainder(dividingBy: 360)
        return r < 0 ? r + 360 : r
    }

    /// "850 m" o "1,2 km".
    static func textoDistancia(_ metros: Double) -> String {
        if metros < 1000 { return "\(max(0, Int((metros / 10).rounded()) * 10)) m" }
        let km = (metros / 100).rounded() / 10
        return String(format: "%.1f km", km).replacingOccurrences(of: ".", with: ",")
    }

    /// "1 min", "12 min" o "1 h 05 min".
    static func textoMinutos(_ segundos: Double) -> String {
        let min = max(1, Int((segundos / 60).rounded()))
        if min < 60 { return "\(min) min" }
        return String(format: "%d h %02d min", min / 60, min % 60)
    }
}
