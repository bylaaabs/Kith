import Foundation
import Testing
@testable import Kith

@Suite("Rumbo de la brújula")
struct RumboTests {
    @Test func rumbosCardinales() {
        #expect(abs(Rumbo.rumbo(latA: 40, lonA: -3.7, latB: 41, lonB: -3.7) - 0) < 0.01)
        #expect(abs(Rumbo.rumbo(latA: 40, lonA: -3.7, latB: 39, lonB: -3.7) - 180) < 0.01)
        #expect(abs(Rumbo.rumbo(latA: 0, lonA: 0, latB: 0, lonB: 1) - 90) < 0.01)
        #expect(abs(Rumbo.rumbo(latA: 0, lonA: 0, latB: 0, lonB: -1) - 270) < 0.01)
    }

    @Test func rumboEnMadrid() {
        // De Nuevos Ministerios hacia el norte por la Castellana (Meliá Castilla): casi norte, algo al oeste.
        let r = Rumbo.rumbo(latA: 40.4453, lonA: -3.6919, latB: 40.4580, lonB: -3.6900)
        #expect(r > 0 && r < 20)
    }

    @Test func distanciaHaversine() {
        // 1° de latitud son unos 111,2 km.
        let d = Rumbo.distancia(latA: 40, lonA: -3.7, latB: 41, lonB: -3.7)
        #expect(abs(d - 111_195) < 200)
        #expect(Rumbo.distancia(latA: 40.4, lonA: -3.7, latB: 40.4, lonB: -3.7) == 0)
    }

    @Test func anguloRelativo() {
        #expect(Rumbo.relativo(rumbo: 90, orientacion: 90) == 0)
        #expect(Rumbo.relativo(rumbo: 10, orientacion: 350) == 20)
        #expect(Rumbo.relativo(rumbo: 350, orientacion: 10) == -20)
        #expect(Rumbo.relativo(rumbo: 270, orientacion: 0) == -90)
        #expect(Rumbo.relativo(rumbo: 180, orientacion: 0) == 180)
        // Sin brújula: respecto al norte.
        #expect(Rumbo.relativo(rumbo: 45, orientacion: nil) == 45)
    }

    @Test func alineadoConMargen() {
        #expect(Rumbo.alineado(0))
        #expect(Rumbo.alineado(-12))
        #expect(!Rumbo.alineado(13))
    }

    @Test func acumularPorElCaminoCorto() {
        #expect(Rumbo.acumular(anterior: 359, nuevo: 1) == 361)
        #expect(Rumbo.acumular(anterior: 1, nuevo: 359) == -1)
        #expect(Rumbo.acumular(anterior: 720, nuevo: 90) == 810)
        #expect(Rumbo.acumular(anterior: -170, nuevo: 170) == -190)
    }

    @Test func textos() {
        #expect(Rumbo.textoDistancia(847) == "850 m")
        #expect(Rumbo.textoDistancia(1234) == "1,2 km")
        #expect(Rumbo.textoMinutos(20) == "1 min")
        #expect(Rumbo.textoMinutos(720) == "12 min")
        #expect(Rumbo.textoMinutos(3900) == "1 h 05 min")
    }

    @Test func alineadoConHisteresis() {
        #expect(Rumbo.alineado(10, antes: false))
        #expect(!Rumbo.alineado(20, antes: false))
        #expect(Rumbo.alineado(20, antes: true))
        #expect(!Rumbo.alineado(-30, antes: true))
    }

    @Test func llegadaConPrecisionYSinParpadeo() {
        #expect(Rumbo.llegado(distancia: 20, precision: 10, antes: false))
        #expect(!Rumbo.llegado(distancia: 40, precision: 10, antes: false))
        // Dentro de un café el GPS dice ±60 m: a 50 m ya cuenta.
        #expect(Rumbo.llegado(distancia: 50, precision: 60, antes: false))
        // Posición inservible: no decide.
        #expect(!Rumbo.llegado(distancia: 5, precision: 300, antes: false))
        #expect(!Rumbo.llegado(distancia: 5, precision: nil, antes: false))
        // Una vez llegado, un salto del GPS no lo deshace.
        #expect(Rumbo.llegado(distancia: 200, precision: 10, antes: true))
    }

    @Test func direccionConPalabras() {
        #expect(Rumbo.textoDireccion(0) == "Delante de ti, a las 12")
        #expect(Rumbo.textoDireccion(90) == "A tu derecha, a las 3")
        #expect(Rumbo.textoDireccion(-90) == "A tu izquierda, a las 9")
        #expect(Rumbo.textoDireccion(40) == "Ligeramente a la derecha, a la 1")
        #expect(Rumbo.textoDireccion(180) == "Detrás de ti, a las 6")
        #expect(Rumbo.textoDireccion(-150) == "Detrás, a la izquierda, a las 7")
    }
}

@Suite("Minutos andando de un local")
struct MinutosLocalTests {
    private func local(_ json: String) throws -> Local {
        try KithJSON.decoder().decode(Local.self, from: Data(json.utf8))
    }

    @Test func sinZonaNoHayMinutos() throws {
        let l = try local(#"{"id":"L001","nombre":"Bar","barrio":"Cuzco","patrocinado":true,"lat":40.4614,"lon":-3.6919}"#)
        #expect(l.minutosA == nil && l.textoMinutos == nil)
    }

    @Test func conLasDosZonasParaLosDos() throws {
        let l = try local(#"{"id":"L001","nombre":"Bar","barrio":"Cuzco","minutos_a":4,"minutos_b":9,"patrocinado":true,"lat":40.4614,"lon":-3.6919}"#)
        #expect(l.textoMinutos == "9 min para los dos")
    }

    @Test func soloLaMiaDesdeTi() throws {
        let l = try local(#"{"id":"L001","nombre":"Bar","barrio":"Cuzco","minutos_a":6,"patrocinado":false,"lat":40.4614,"lon":-3.6919}"#)
        #expect(l.textoMinutos == "6 min desde ti")
    }
}
