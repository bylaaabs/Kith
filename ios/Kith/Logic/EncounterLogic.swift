import Foundation

/// Detecta un "agitar": varios picos de aceleración seguidos en poco tiempo, con pausa entre detecciones.
/// Un pico cuenta al cruzar el umbral hacia arriba; para contar el siguiente la señal tiene que bajar antes
/// de `rearm × threshold` (histéresis) y pasar al menos `minPeakGap`. Así un golpe en la mesa, que vibra
/// muy rápido, cuenta como uno o dos picos y no como un agitado.
nonisolated struct ShakeDetector: Sendable {
    var threshold: Double = 1.4          // g de aceleración del usuario (sin gravedad)
    var rearm: Double = 0.6
    var minPeakGap: TimeInterval = 0.06
    var peaksNeeded: Int = 3
    var window: TimeInterval = 0.8
    var cooldown: TimeInterval = 2.0

    private var peaks: [TimeInterval] = []
    private var lastShake: TimeInterval = -.infinity
    private var armed = true

    init(threshold: Double = 1.4, peaksNeeded: Int = 3, window: TimeInterval = 0.8, cooldown: TimeInterval = 2.0) {
        self.threshold = threshold
        self.peaksNeeded = peaksNeeded
        self.window = window
        self.cooldown = cooldown
    }

    /// Añade una muestra (módulo de la aceleración en g y su instante). Devuelve `true` al detectar un agitado.
    mutating func add(magnitude: Double, at time: TimeInterval) -> Bool {
        guard armed else {
            if magnitude < threshold * rearm { armed = true }
            return false
        }
        guard magnitude >= threshold else { return false }
        armed = false
        guard time - lastShake >= cooldown else { return false }
        if let last = peaks.last, time - last < minPeakGap { return false }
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
/// Con UWB las lecturas a pocos centímetros se quedan pegadas en ~0,05-0,3 m, así que el umbral es 0,20 m.
/// Si el otro iPhone se pierde justo cuando estaba a menos de `lossThreshold`, también cuenta como tap
/// (a esa distancia NearbyInteraction a veces deja de medir).
nonisolated struct TapDetector: Sendable {
    var threshold: Float = 0.20          // metros
    var samplesNeeded: Int = 2           // lecturas seguidas por debajo del umbral, para no disparar por ruido
    var lossThreshold: Float = 0.30
    private var closeSamples = 0
    private var lastDistance: Float?
    /// Tras un tap que no ha salido: no se rearma hasta que los iPhone se separan (si no, con los dos aún pegados
    /// dispararía otra vez al instante, en bucle y con háptico).
    var esperaSeparacion = false

    init(threshold: Float = 0.20, samplesNeeded: Int = 2) {
        self.threshold = threshold
        self.samplesNeeded = samplesNeeded
    }

    /// Lectura de NearbyInteraction (una por actualización). Devuelve `true` cuando hay tap.
    mutating func update(distance: Float?) -> Bool {
        guard let distance else { closeSamples = 0; return false }
        lastDistance = distance
        if esperaSeparacion {
            if distance > lossThreshold { esperaSeparacion = false }
            closeSamples = 0
            return false
        }
        if distance < threshold { closeSamples += 1 } else { closeSamples = 0 }
        return closeSamples >= samplesNeeded
    }

    /// NearbyInteraction ha perdido al otro iPhone. Devuelve `true` si estaba pegado al nuestro.
    mutating func objectLost() -> Bool {
        defer { lastDistance = nil; closeSamples = 0 }
        guard !esperaSeparacion, let lastDistance else { return false }
        return lastDistance < lossThreshold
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
    /// «De frente» es -z con el iPhone de pie y +y con el iPhone plano (como una brújula): se usa `y - z`,
    /// que vale para los dos y para cualquier inclinación intermedia. Antes solo se usaba -z y, con el iPhone
    /// plano (z ≈ 0), la flecha saltaba entre delante y detrás.
    static func arrowAngle(x: Float, y: Float, z: Float) -> Double {
        Double(atan2(x, y - z))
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
