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

    /// Con histéresis para que el ruido de la brújula no haga parpadear ni vibrar: entra a 12°, sale a 25°.
    static func alineado(_ relativo: Double, antes: Bool, entra: Double = 12, sale: Double = 25) -> Bool {
        abs(relativo) <= (antes ? sale : entra)
    }

    /// Has llegado: a menos de 35 m (o del radio de error del GPS si es mayor, hasta 100 m).
    /// Con una posición de peor precisión no se decide nada. Una vez dentro, se queda dentro.
    static func llegado(distancia: Double, precision: Double?, antes: Bool, umbral: Double = 35, precisionMaxima: Double = 100) -> Bool {
        if antes { return true }
        guard let precision, precision >= 0, precision <= precisionMaxima else { return false }
        return distancia < max(umbral, precision)
    }

    /// Hacia dónde queda el sitio, dicho con palabras (VoiceOver): "Delante de ti", "A tu derecha, a las 3"…
    static func textoDireccion(_ relativo: Double) -> String {
        let a = abs(relativo)
        let lado = relativo > 0 ? "derecha" : "izquierda"
        let base: String
        switch a {
        case ...15: base = "Delante de ti"
        case ...60: base = "Ligeramente a la \(lado)"
        case ...120: base = "A tu \(lado)"
        case ...165: base = "Detrás, a la \(lado)"
        default: base = "Detrás de ti"
        }
        let h = hora(relativo)
        return "\(base), \(h == 1 ? "a la" : "a las") \(h)"
    }

    /// Posición de reloj: 12 al frente, 3 a la derecha, 6 detrás, 9 a la izquierda.
    static func hora(_ relativo: Double) -> Int {
        let h = Int((normalizar(relativo) / 30).rounded()) % 12
        return h == 0 ? 12 : h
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
