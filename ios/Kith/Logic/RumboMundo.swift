import Foundation

/// Flecha anclada al mundo, como la de Buscar con un AirTag. NearbyInteraction solo da la dirección cuando el otro
/// iPhone está más o menos delante del tuyo (y con la cámara, a ratos). Cada vez que llega, se guarda como un rumbo
/// fijo en el mundo (`objetivo`), usando hacia dónde apunta tu iPhone en ese momento (`rumbo`, del giroscopio).
/// Entre lecturas, o si el otro queda detrás, la flecha se calcula con el giroscopio: si giras el iPhone, la flecha
/// gira al revés y sigue apuntando al mismo sitio.
///
/// Convenios: `rumbo` crece al girar a la izquierda (sentido antihorario visto desde arriba, como el yaw de
/// CoreMotion). El ángulo de la flecha es positivo a la derecha, como `Bearing.arrowAngle`.
nonisolated struct RumboMundo: Sendable {
    /// Peso de cada lectura nueva de NearbyInteraction sobre el objetivo (unas 10 por segundo).
    var alfa = 0.3
    /// Cuánto se fía del objetivo sin lecturas nuevas: al andar, el rumbo real cambia poco a poco.
    var caducidad: TimeInterval = 25
    private var x = 0.0
    private var y = 0.0
    private(set) var objetivo: Double?
    private var ultima: TimeInterval?

    init(alfa: Double = 0.3, caducidad: TimeInterval = 25) {
        self.alfa = alfa
        self.caducidad = caducidad
    }

    /// Una lectura de NearbyInteraction: `relativo` (positivo a la derecha) con tu iPhone apuntando a `rumbo`.
    mutating func lectura(relativo: Double, rumbo: Double, en t: TimeInterval) {
        let o = rumbo - relativo
        if objetivo != nil, let u = ultima, t - u <= caducidad {
            x += alfa * (cos(o) - x)
            y += alfa * (sin(o) - y)
        } else {
            x = cos(o)
            y = sin(o)
        }
        objetivo = (x == 0 && y == 0) ? o : atan2(y, x)
        ultima = t
    }

    /// Ángulo de la flecha con tu iPhone apuntando ahora a `rumbo`; nil si aún no hay objetivo o ya caducó.
    func flecha(rumbo: Double, en t: TimeInterval) -> Double? {
        guard let objetivo, let u = ultima, t - u <= caducidad else { return nil }
        return Angulo.normalizado(rumbo - objetivo)
    }

    mutating func reiniciar() {
        x = 0; y = 0; objetivo = nil; ultima = nil
    }

    /// Hacia dónde apunta el iPhone en el plano horizontal, con la matriz de actitud de CoreMotion
    /// (filas = ejes del iPhone en el marco de referencia, con z vertical).
    /// «Apuntar» es lo mismo que en `Bearing.arrowAngle`: la parte de arriba con el iPhone plano y la trasera
    /// con el iPhone de pie (`y - z`), así que vale para cualquier inclinación. nil si no se puede saber
    /// (vector casi vertical).
    static func rumbo(ejeY: (Double, Double, Double), ejeZ: (Double, Double, Double)) -> Double? {
        let vx = ejeY.0 - ejeZ.0, vy = ejeY.1 - ejeZ.1
        guard vx * vx + vy * vy > 0.01 else { return nil }
        return atan2(vy, vx)
    }
}
