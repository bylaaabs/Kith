import CoreLocation
import Foundation
import MapKit

/// Una ruta a pie ya calculada, para enseñarla sin red: puntos `[lat, lon]`, metros y segundos andando.
nonisolated struct RutaGuardada: Codable, Sendable, Equatable {
    var coords: [[Double]]
    var distancia: Double
    var eta: Double
    var fecha: Date

    var coordenadas: [CLLocationCoordinate2D] {
        coords.compactMap { p in p.count >= 2 ? CLLocationCoordinate2D(latitude: p[0], longitude: p[1]) : nil }
    }
}

/// Guarda la última ruta buena de cada café en Caches y, si no hay, tira de las rutas sembradas en el bundle
/// (`rutas-demo.json`). Así la ruta se ve igual en el escenario, sin GPS y sin red.
nonisolated enum AlmacenRutas {
    static let recursoDemo = "rutas-demo"

    static var carpeta: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("kith-rutas", isDirectory: true)
    }

    static func codificador() -> JSONEncoder {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }

    static func decodificador() -> JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }

    private static func archivo(_ localId: String) -> URL {
        let limpio = localId.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
        return carpeta.appendingPathComponent("\(limpio.isEmpty ? "local" : limpio).json")
    }

    static func guardar(_ ruta: RutaGuardada, localId: String) {
        guard ruta.coords.count >= 2, let datos = try? codificador().encode(ruta) else { return }
        try? FileManager.default.createDirectory(at: carpeta, withIntermediateDirectories: true)
        try? datos.write(to: archivo(localId), options: .atomic)
    }

    /// Primero la caché (la última ruta real), luego la sembrada para la demo.
    static func cargar(localId: String, bundle: Bundle = .main) -> RutaGuardada? {
        if let datos = try? Data(contentsOf: archivo(localId)),
           let ruta = try? decodificador().decode(RutaGuardada.self, from: datos), ruta.coords.count >= 2 {
            return ruta
        }
        return sembradas(bundle: bundle)[localId]
    }

    static func sembradas(bundle: Bundle = .main) -> [String: RutaGuardada] {
        guard let url = bundle.url(forResource: recursoDemo, withExtension: "json"),
              let datos = try? Data(contentsOf: url),
              let rutas = try? decodificador().decode([String: RutaGuardada].self, from: datos) else { return [:] }
        return rutas
    }

    static func desde(_ route: MKRoute, fecha: Date = .now) -> RutaGuardada {
        let linea = route.polyline
        let puntos = linea.points()
        var coords: [[Double]] = []
        coords.reserveCapacity(linea.pointCount)
        for i in 0..<linea.pointCount {
            let c = puntos[i].coordinate
            coords.append([c.latitude, c.longitude])
        }
        return RutaGuardada(coords: coords, distancia: route.distance, eta: route.expectedTravelTime, fecha: fecha)
    }
}
