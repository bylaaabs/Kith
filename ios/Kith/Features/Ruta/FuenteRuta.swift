import Observation

/// De dónde salen la posición y la orientación de la ruta: los sensores de verdad (`GuiaRuta`)
/// o un paseo simulado para el escenario (`PaseoSimulado`).
@MainActor
protocol FuenteRuta: AnyObject, Observable {
    var latitud: Double? { get }
    var longitud: Double? { get }
    var orientacion: Double? { get }
    var tieneUbicacion: Bool { get }
    var simulada: Bool { get }
    func empezar()
    func parar()
}

extension GuiaRuta: FuenteRuta {
    var simulada: Bool { false }
}
