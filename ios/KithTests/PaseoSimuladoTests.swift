import CoreLocation
import Foundation
import Testing
@testable import Kith

@MainActor
@Suite("Paseo simulado y rutas guardadas")
struct PaseoSimuladoTests {
    /// Dos tramos: 300 m al norte y 300 m al este, en Madrid.
    private func ruta() -> [CLLocationCoordinate2D] {
        let lat = 40.45, lon = -3.70
        let m = 111_320.0
        let cosLat = cos(lat * .pi / 180)
        return [
            CLLocationCoordinate2D(latitude: lat, longitude: lon),
            CLLocationCoordinate2D(latitude: lat + 300 / m, longitude: lon),
            CLLocationCoordinate2D(latitude: lat + 300 / m, longitude: lon + 300 / (m * cosLat)),
        ]
    }

    @Test func avanzaCatorceMetrosEnDiezSegundos() {
        let coords = ruta()
        let paseo = PaseoSimulado(coords: coords)
        for _ in 0..<10 { paseo.avanzar(segundos: 1) }
        let d = Rumbo.distancia(latA: coords[0].latitude, lonA: coords[0].longitude,
                                latB: paseo.latitud!, lonB: paseo.longitud!)
        #expect(abs(d - 14) < 0.5)
        #expect(paseo.tieneUbicacion)
        #expect(paseo.simulada)
    }

    @Test func miraHaciaElTramo() {
        let coords = ruta()
        let paseo = PaseoSimulado(coords: coords)
        paseo.avanzar(segundos: 10)
        let norte = Rumbo.rumbo(latA: coords[0].latitude, lonA: coords[0].longitude,
                                latB: coords[1].latitude, lonB: coords[1].longitude)
        #expect(abs(Rumbo.relativo(rumbo: norte, orientacion: paseo.orientacion)) <= 2)
        // En el segundo tramo, tras unos ticks de suavizado, mira al este.
        for _ in 0..<240 { paseo.avanzar(segundos: 1) }
        let este = Rumbo.rumbo(latA: coords[1].latitude, lonA: coords[1].longitude,
                               latB: coords[2].latitude, lonB: coords[2].longitude)
        #expect(abs(Rumbo.relativo(rumbo: este, orientacion: paseo.orientacion)) <= 2)
    }

    @Test func terminaCercaDelFinalYSePara() {
        let coords = ruta()
        let paseo = PaseoSimulado(coords: coords)
        for _ in 0..<1000 where !paseo.terminado { paseo.avanzar(segundos: 1) }
        #expect(paseo.terminado)
        let fin = coords.last!
        let d = Rumbo.distancia(latA: fin.latitude, lonA: fin.longitude, latB: paseo.latitud!, lonB: paseo.longitud!)
        #expect(d <= PaseoSimulado.margenLlegada)
        let antes = paseo.recorrido
        paseo.avanzar(segundos: 5)
        #expect(paseo.recorrido == antes)
    }

    @Test func sinRutaGuardadaHaceUnaSintetica() {
        let destino = CLLocationCoordinate2D(latitude: 40.458, longitude: -3.6915)
        let paseo = PaseoSimulado.desde(destino: destino, guardada: nil)
        let inicio = paseo.coords.first!, fin = paseo.coords.last!
        let lejos = Rumbo.distancia(latA: inicio.latitude, lonA: inicio.longitude, latB: destino.latitude, lonB: destino.longitude)
        #expect(abs(lejos - 600) < 10)
        #expect(Rumbo.distancia(latA: fin.latitude, lonA: fin.longitude, latB: destino.latitude, lonB: destino.longitude) < 1)
    }

    @Test func rutaGuardadaIdaYVuelta() throws {
        let r = RutaGuardada(coords: [[40.45, -3.7], [40.46, -3.69]], distancia: 1200, eta: 900,
                             fecha: Date(timeIntervalSince1970: 1_800_000_000))
        let datos = try AlmacenRutas.codificador().encode(r)
        let vuelta = try AlmacenRutas.decodificador().decode(RutaGuardada.self, from: datos)
        #expect(vuelta == r)
        #expect(vuelta.coordenadas.count == 2)
    }

    @Test func guardaYCargaDeCache() {
        let id = "TEST-\(UUID().uuidString.prefix(8))"
        let r = RutaGuardada(coords: [[40.1, -3.1], [40.2, -3.2]], distancia: 10, eta: 8, fecha: .now)
        AlmacenRutas.guardar(r, localId: id)
        #expect(AlmacenRutas.cargar(localId: id)?.coords == r.coords)
    }

    @Test func rutasDemoTienenTodosLosCafes() {
        let rutas = AlmacenRutas.sembradas()
        for id in ["L000", "L001", "L002", "L003", "L004", "L005", "L006", "L007", "L008", "L009", "L010"] {
            let r = rutas[id]
            #expect(r != nil, "Falta la ruta de \(id)")
            #expect((15...40).contains(r?.coords.count ?? 0))
        }
    }
}
