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
}
