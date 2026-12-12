import Foundation

/// Detecta un "agitar": varios picos de aceleración seguidos en poco tiempo, con pausa entre detecciones.
nonisolated struct ShakeDetector: Sendable {
    var threshold: Double = 1.8          // g de aceleración del usuario (sin gravedad)
    var peaksNeeded: Int = 3
    var window: TimeInterval = 0.8
    var cooldown: TimeInterval = 2.0

    private var peaks: [TimeInterval] = []
    private var lastShake: TimeInterval = -.infinity
    private var aboveThreshold = false

    init(threshold: Double = 1.8, peaksNeeded: Int = 3, window: TimeInterval = 0.8, cooldown: TimeInterval = 2.0) {
        self.threshold = threshold
        self.peaksNeeded = peaksNeeded
        self.window = window
        self.cooldown = cooldown
    }

    /// Añade una muestra (módulo de la aceleración en g y su instante). Devuelve `true` al detectar un agitado.
    mutating func add(magnitude: Double, at time: TimeInterval) -> Bool {
        let isAbove = magnitude >= threshold
        defer { aboveThreshold = isAbove }
        guard isAbove, !aboveThreshold else { return false }   // solo cuenta el flanco de subida
        guard time - lastShake >= cooldown else { return false }
        peaks.append(time)
        peaks.removeAll { time - $0 > window }
        if peaks.count >= peaksNeeded {
            peaks.removeAll()
            lastShake = time
            return true
        }
        return false
    }

    static func magnitude(x: Double, y: Double, z: Double) -> Double {
        (x * x + y * y + z * z).squareRoot()
    }
}

/// Decide cuándo dos iPhone se han "tocado".
nonisolated struct TapDetector: Sendable {
    var threshold: Float = 0.10          // metros
    var samplesNeeded: Int = 2           // lecturas seguidas por debajo del umbral, para no disparar por ruido
    private var closeSamples = 0

    init(threshold: Float = 0.10, samplesNeeded: Int = 2) {
        self.threshold = threshold
        self.samplesNeeded = samplesNeeded
    }

    /// Lectura de NearbyInteraction. Devuelve `true` cuando hay tap.
    mutating func update(distance: Float?) -> Bool {
        guard let distance else { closeSamples = 0; return false }
        if distance < threshold { closeSamples += 1 } else { closeSamples = 0 }
        return closeSamples >= samplesNeeded
    }

    /// Sin UWB: hay tap cuando los dos están conectados por Multipeer y se pulsa "Estamos juntos".
    static func manualTap(peerConnected: Bool, confirmed: Bool) -> Bool {
        peerConnected && confirmed
    }
}

/// Convierte la dirección de NearbyInteraction (marco del iPhone: x a la derecha, y arriba,
/// z hacia la cara del usuario) en el giro de la flecha y en texto.
nonisolated enum Bearing {
    /// Ángulo en radianes para rotar una flecha que apunta hacia arriba. 0 = de frente, positivo = derecha.
    static func arrowAngle(x: Float, y: Float, z: Float) -> Double {
        Double(atan2(x, -z))
    }

    static func text(angle: Double) -> String {
        let deg = angle * 180 / .pi
        switch deg {
        case -25...25: return "de frente"
        case 25...70: return "delante, a tu derecha"
        case 70...120: return "a tu derecha"
        case -70 ... -25: return "delante, a tu izquierda"
        case -120 ... -70: return "a tu izquierda"
        default: return "detrás de ti"
        }
    }

    static func distanceText(meters: Float) -> String {
        if meters < 1 { return "\(Int((meters * 100).rounded())) cm" }
        if meters < 10 { return "\(meters.formatted(.number.precision(.fractionLength(1)))) m" }
        return "\(Int(meters.rounded())) m"
    }
}
