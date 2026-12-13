import Testing
import CoreGraphics
@testable import Kith

@Suite struct SobresTests {
    @Test func tocarAbreYVolverATocarCierra() {
        let a = FaseSobres.cerrados.reducir(.toca("P1"))
        #expect(a == .abierto("P1"))
        #expect(a.reducir(.toca("P1")) == .cerrados)
    }

    @Test func tocarOtroCambiaYNuncaHayDosAbiertos() {
        let a = FaseSobres.abierto("P1").reducir(.toca("P2"))
        #expect(a == .abierto("P2"))
        #expect(a.abiertoId == "P2")
    }

    @Test func saleElAbiertoCierra() {
        #expect(FaseSobres.abierto("P1").reducir(.sale("P1")) == .cerrados)
        #expect(FaseSobres.abierto("P1").reducir(.sale("P2")) == .abierto("P1"))
        #expect(FaseSobres.cerrados.reducir(.sale("P1")) == .cerrados)
    }

    @Test func recargaSinElAbiertoCierra() {
        #expect(FaseSobres.abierto("P1").reducir(.recarga(["P2", "P3"])) == .cerrados)
        #expect(FaseSobres.abierto("P1").reducir(.recarga(["P1", "P3"])) == .abierto("P1"))
        #expect(FaseSobres.cerrados.reducir(.recarga(["P1"])) == .cerrados)
    }

    @Test func anchoCerradoRespetaPantallaYAlto() {
        #expect(SobresMedidas.anchoCerrado(pantalla: 393, altoLibre: 700) == 0.62 * 393)
        let corto = SobresMedidas.anchoCerrado(pantalla: 375, altoLibre: 400)
        #expect(abs(corto - (400 - 24) / 3 / (9.0 / 14.0)) < 0.001)
    }

    @Test func lineaSegunNumero() {
        #expect(SobresMedidas.linea(sobres: 3) == "3 sobres. Abre el que quieras")
        #expect(SobresMedidas.linea(sobres: 2) == "2 sobres. Abre el que quieras")
        #expect(SobresMedidas.linea(sobres: 1) == "1 sobre para ti")
    }
}
