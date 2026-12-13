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

    @Test func filaAbiertaDejaSitioALaSolapaYTodosMidenIgual() {
        let alto = SobresMedidas.anchoFila * SobresMedidas.proporcion
        // La solapa abierta asoma por encima: la fila la incluye para que nada quede debajo de los botones.
        #expect(SobresMedidas.altoFila > alto * 1.6)
    }

    @Test func centroDeCadaSobreEnLaFila() {
        // Tres sobres de 76 con 16 de hueco en 393: el del medio en el centro y los otros a 92 de él.
        #expect(abs(SobresMedidas.centroFila(indice: 1, total: 3, pantalla: 393) - 196.5) < 0.001)
        #expect(abs(SobresMedidas.centroFila(indice: 0, total: 3, pantalla: 393) - 104.5) < 0.001)
        #expect(abs(SobresMedidas.centroFila(indice: 2, total: 3, pantalla: 393) - 288.5) < 0.001)
        #expect(abs(SobresMedidas.centroFila(indice: 0, total: 1, pantalla: 393) - 196.5) < 0.001)
    }

    @Test func lineaSegunNumero() {
        #expect(SobresMedidas.linea(sobres: 3) == "3 sobres. Abre el que quieras")
        #expect(SobresMedidas.linea(sobres: 2) == "2 sobres. Abre el que quieras")
        #expect(SobresMedidas.linea(sobres: 1) == "1 sobre para ti")
    }
}
