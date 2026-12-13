import Foundation

/// Ángulos en radianes: normalizar a (-π, π] y seguir girando sin saltos cuando se cruza ±π.
nonisolated enum Angulo {
    static func normalizado(_ a: Double) -> Double {
        var r = a.truncatingRemainder(dividingBy: 2 * .pi)
        if r > .pi { r -= 2 * .pi }
        if r <= -.pi { r += 2 * .pi }
        return r
    }

    /// El giro acumulado más cercano a `anterior` que apunta igual que `nuevo`: la flecha da la vuelta corta
    /// (de 170° a -170° gira 20°, no 340°).
    static func continuo(desde anterior: Double, hacia nuevo: Double) -> Double {
        anterior + normalizado(nuevo - anterior)
    }
}

/// Suaviza el rumbo hacia el otro iPhone. Promedia el vector (cos, sin) y no el ángulo, así que cruzar ±π no
/// da un salto. Si una lectura llega sin dirección se mantiene la última durante `caducidad` segundos (la
/// dirección de NearbyInteraction va y viene); pasado ese tiempo no hay rumbo y la vista enseña solo la distancia.
nonisolated struct RumboSuave: Sendable {
    /// Peso de cada lectura nueva (unas 10 por segundo): constante de tiempo de ~0,25 s.
    var alfa = 0.35
    var caducidad: TimeInterval = 1.5
    private var x = 0.0
    private var y = 0.0
    private var ultima: TimeInterval?
    private(set) var angulo: Double?

    init(alfa: Double = 0.35, caducidad: TimeInterval = 1.5) {
        self.alfa = alfa
        self.caducidad = caducidad
    }

    mutating func lectura(_ a: Double?, en t: TimeInterval) -> Double? {
        if let a {
            if angulo != nil, let u = ultima, t - u <= caducidad {
                x += alfa * (cos(a) - x)
                y += alfa * (sin(a) - y)
            } else {
                x = cos(a)
                y = sin(a)
            }
            ultima = t
            angulo = (x == 0 && y == 0) ? a : atan2(y, x)
        } else if let u = ultima, t - u > caducidad {
            reiniciar()
        }
        return angulo
    }

    mutating func reiniciar() {
        x = 0; y = 0; ultima = nil; angulo = nil
    }
}

/// Cuándo se está «en la misma mesa», con histéresis: se entra por debajo de `entrar` y solo se sale con
/// `lecturasParaSalir` lecturas seguidas por encima de `salir`.
/// - 1,2 m: el ancho de una mesa de café; UWB mide con un error de ~10 cm, así que no entra desde 2 m.
/// - 2,5 m: más de lo que se mueve alguien sentado o de pie junto a la mesa, y lejos del ruido de la medida:
///   si se supera varias veces seguidas es que de verdad os habéis separado y vuelve la flecha.
nonisolated struct CercaniaEncuentro: Sendable {
    static let entrar: Float = 1.2
    static let salir: Float = 2.5
    var lecturasParaSalir = 3
    private(set) var cerca = false
    private var lejos = 0

    init(cerca: Bool = false, lecturasParaSalir: Int = 3) {
        self.cerca = cerca
        self.lecturasParaSalir = lecturasParaSalir
    }

    /// Una lectura de distancia (nil si no hay medida: no cambia nada). Devuelve si se está cerca.
    @discardableResult
    mutating func lectura(_ d: Float?) -> Bool {
        guard let d else { return cerca }
        if cerca {
            if d > Self.salir {
                lejos += 1
                if lejos >= lecturasParaSalir { cerca = false; lejos = 0 }
            } else {
                lejos = 0
            }
        } else if d < Self.entrar {
            cerca = true
            lejos = 0
        }
        return cerca
    }

    mutating func fijar(cerca: Bool) {
        self.cerca = cerca
        lejos = 0
    }
}

/// Guion del encuentro simulado (Yo › Demo › «Simular el encuentro», o un servidor DEMO=1 sin el otro iPhone).
/// Recorre todo lo que hay que pulir sin el otro iPhone: lejos con la flecha girando (cruza ±π), acercamiento,
/// la mesa, alejarse otra vez (vuelve la flecha por la histéresis, con un tramo sin dirección), volver y
/// quedarse a un paso para juntar los iPhone. Pasado `duracion` se queda en el último punto.
nonisolated enum SimulacionEncuentro {
    struct Punto: Sendable {
        var t: Double
        var distancia: Float
        /// Ángulo acumulado (puede pasar de π); nil = tramo sin dirección.
        var angulo: Double?
    }

    static let guion: [Punto] = [
        Punto(t: 0, distancia: 14, angulo: 2.6),     // detrás, a la derecha
        Punto(t: 6, distancia: 11, angulo: 3.7),     // te giras: cruza ±π
        Punto(t: 12, distancia: 6, angulo: 2 * .pi), // de frente
        Punto(t: 18, distancia: 0.8, angulo: 2 * .pi + 0.2),
        Punto(t: 24, distancia: 0.7, angulo: 2 * .pi - 0.1),   // en la mesa
        Punto(t: 27, distancia: 3, angulo: nil),     // te alejas: vuelve la flecha, aún sin dirección
        Punto(t: 30, distancia: 4.5, angulo: nil),
        Punto(t: 31, distancia: 4.5, angulo: 2.2),   // dirección otra vez: detrás, a la derecha
        Punto(t: 40, distancia: 0.5, angulo: 0.1),   // vuelves
        Punto(t: 44, distancia: 0.45, angulo: 0),
    ]

    /// Solo el acercamiento (servidor DEMO=1 sin «Simular el encuentro»): en una demo en directo no se aleja.
    static let acercamiento: [Punto] = [
        Punto(t: 0, distancia: 14, angulo: 1.1),
        Punto(t: 8, distancia: 5, angulo: 0.3),
        Punto(t: 14, distancia: 0.6, angulo: 0),
    ]

    static var duracion: Double { guion.last?.t ?? 0 }

    /// Distancia y ángulo (normalizado) en el segundo `t`, con un pequeño vaivén para que la aguja se vea viva.
    static func muestra(en t: Double, guion g: [Punto] = guion) -> (distancia: Float, angulo: Double?) {
        guard let primero = g.first, let ultimo = g.last else { return (1, nil) }
        if t <= primero.t { return (primero.distancia, primero.angulo.map(Angulo.normalizado)) }
        if t >= ultimo.t {
            return (ultimo.distancia, ultimo.angulo.map { Angulo.normalizado($0 + 0.06 * sin(t * 1.3)) })
        }
        let i = g.lastIndex { $0.t <= t } ?? 0
        let a = g[i], b = g[min(i + 1, g.count - 1)]
        let f = b.t > a.t ? (t - a.t) / (b.t - a.t) : 1
        let s = f * f * (3 - 2 * f)
        let d = a.distancia + (b.distancia - a.distancia) * Float(s)
        var angulo: Double?
        if let aa = a.angulo, let bb = b.angulo {
            angulo = Angulo.normalizado(aa + (bb - aa) * s + 0.08 * sin(t * 1.7))
        }
        return (d, angulo)
    }
}
