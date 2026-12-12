import CoreLocation
import Foundation
import Observation

/// Un paseo de mentira por la ruta, para la demo en el escenario: sin GPS, sin red y con el mapa girando igual.
/// Avanza `velocidad · paso` metros por tick a lo largo de la polilínea y mira hacia donde va el tramo.
@Observable
final class PaseoSimulado: FuenteRuta {
    private(set) var latitud: Double?
    private(set) var longitud: Double?
    private(set) var orientacion: Double?
    private(set) var terminado = false
    /// Metros andados desde el principio.
    private(set) var recorrido: Double = 0

    let coords: [CLLocationCoordinate2D]
    let velocidad: Double
    let paso: TimeInterval
    /// A esta distancia del final el paseo se da por llegado.
    static let margenLlegada: Double = 25

    var tieneUbicacion: Bool { latitud != nil && longitud != nil }
    var simulada: Bool { true }
    var total: Double { acumulado.last ?? 0 }

    @ObservationIgnored private let lat0: Double
    @ObservationIgnored private let lon0: Double
    @ObservationIgnored private let xy: [(x: Double, y: Double)]
    /// Distancia acumulada hasta cada punto (plano local, en metros).
    @ObservationIgnored private let acumulado: [Double]
    @ObservationIgnored private var tarea: Task<Void, Never>?

    private static let metrosPorGrado = 111_320.0

    init(coords: [CLLocationCoordinate2D], velocidad: Double = 1.4, paso: TimeInterval = 1) {
        self.coords = coords
        self.velocidad = velocidad
        self.paso = paso
        let origen = coords.first ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
        lat0 = origen.latitude
        lon0 = origen.longitude
        let cosLat = cos(origen.latitude * .pi / 180)
        let puntos = coords.map { c in
            (x: (c.longitude - origen.longitude) * cosLat * Self.metrosPorGrado,
             y: (c.latitude - origen.latitude) * Self.metrosPorGrado)
        }
        xy = puntos
        var suma = [0.0]
        for i in puntos.indices.dropFirst() {
            suma.append(suma[i - 1] + hypot(puntos[i].x - puntos[i - 1].x, puntos[i].y - puntos[i - 1].y))
        }
        acumulado = puntos.isEmpty ? [] : suma
    }

    func empezar() {
        guard tarea == nil else { return }
        if terminado { reiniciar() }
        if latitud == nil { avanzar(segundos: 0) }
        let paso = paso
        tarea = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(paso))
                guard let self, !Task.isCancelled else { return }
                self.avanzar(segundos: paso)
                if self.terminado { self.tarea = nil; return }
            }
        }
    }

    func parar() {
        tarea?.cancel()
        tarea = nil
    }

    func reiniciar() {
        recorrido = 0
        terminado = false
        latitud = nil
        longitud = nil
        orientacion = nil
    }

    /// Un paso puro, sin reloj: avanza `velocidad · segundos` metros y recoloca posición y orientación.
    func avanzar(segundos: Double) {
        guard coords.count >= 2, !terminado else {
            if let c = coords.first, latitud == nil { latitud = c.latitude; longitud = c.longitude }
            return
        }
        recorrido = min(total, recorrido + max(0, segundos) * velocidad)
        let (punto, tramo) = posicion(en: recorrido)
        latitud = punto.latitude
        longitud = punto.longitude

        let a = coords[tramo], b = coords[tramo + 1]
        let objetivo = Rumbo.rumbo(latA: a.latitude, lonA: a.longitude, latB: b.latitude, lonB: b.longitude)
        if let anterior = orientacion {
            // Suavizado: en las esquinas gira en un par de ticks, no de golpe.
            var delta = Rumbo.normalizar(objetivo - anterior)
            if delta > 180 { delta -= 360 }
            orientacion = Rumbo.normalizar(anterior + delta * min(1, max(segundos, 0.1) * 0.6))
        } else {
            orientacion = objetivo
        }

        if total - recorrido <= Self.margenLlegada { terminado = true }
    }

    /// Punto a `metros` del principio y el índice del tramo en el que cae.
    private func posicion(en metros: Double) -> (CLLocationCoordinate2D, Int) {
        var i = 0
        while i < acumulado.count - 2, acumulado[i + 1] < metros { i += 1 }
        let largo = acumulado[i + 1] - acumulado[i]
        let t = largo > 0 ? min(1, max(0, (metros - acumulado[i]) / largo)) : 0
        let x = xy[i].x + (xy[i + 1].x - xy[i].x) * t
        let y = xy[i].y + (xy[i + 1].y - xy[i].y) * t
        let cosLat = cos(lat0 * .pi / 180)
        return (CLLocationCoordinate2D(latitude: lat0 + y / Self.metrosPorGrado,
                                       longitude: lon0 + x / (cosLat * Self.metrosPorGrado)), i)
    }

    /// El paseo de la ruta guardada o, si no hay, uno sintético en dos tramos (este y luego norte)
    /// que sale a unos 600 m al suroeste del café.
    static func desde(destino: CLLocationCoordinate2D, guardada: RutaGuardada?) -> PaseoSimulado {
        if let guardada, guardada.coordenadas.count >= 2 {
            return PaseoSimulado(coords: guardada.coordenadas)
        }
        return PaseoSimulado(coords: sintetica(hasta: destino))
    }

    static func sintetica(hasta destino: CLLocationCoordinate2D) -> [CLLocationCoordinate2D] {
        let lado = 600 / 2.squareRoot()
        let cosLat = cos(destino.latitude * .pi / 180)
        func punto(norte: Double, este: Double) -> CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: destino.latitude + norte / metrosPorGrado,
                                   longitude: destino.longitude + este / (cosLat * metrosPorGrado))
        }
        var puntos: [CLLocationCoordinate2D] = []
        let n = 10
        for j in 0..<n { puntos.append(punto(norte: -lado, este: -lado + lado * Double(j) / Double(n))) }
        for j in 0...n { puntos.append(punto(norte: -lado + lado * Double(j) / Double(n), este: 0)) }
        return puntos
    }
}
