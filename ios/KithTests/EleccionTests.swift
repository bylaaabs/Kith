import Testing
import Foundation
@testable import Kith

@Suite struct EleccionTests {
    @Test func maximoDeElegir() {
        var e = EleccionEstado(elegir: 3, total: 6)
        for id in ["A", "B", "C"] { e = e.alternando(id).estado }
        #expect(e.completa)
        let r = e.alternando("D")
        #expect(r.resultado == .cupoLleno)
        #expect(r.estado.marcados == ["A", "B", "C"])
    }

    @Test func desmarcarLiberaCupo() {
        var e = EleccionEstado(elegir: 3, total: 6, marcados: ["A", "B", "C"])
        e = e.alternando("B").estado
        #expect(!e.completa)
        #expect(e.marcados == ["A", "C"])
        #expect(e.alternando("D").resultado == .marcado)
    }

    @Test func contadorParaElegirTres() {
        var e = EleccionEstado(elegir: 3, total: 6)
        #expect(e.contador == "Elige 3")
        e = e.alternando("A").estado
        #expect(e.contador == "Te quedan 2")
        e = e.alternando("B").estado
        #expect(e.contador == "Te queda 1")
        e = e.alternando("C").estado
        #expect(e.contador == "Listo")
    }

    @Test func contadorParaElegirDos() {
        var e = EleccionEstado(elegir: 2, total: 5)
        #expect(e.contador == "Elige 2")
        e = e.alternando("A").estado
        #expect(e.contador == "Te queda 1")
        e = e.alternando("B").estado
        #expect(e.contador == "Listo")
    }

    @Test func textosFijos() {
        let e = EleccionEstado(elegir: 3, total: 6)
        #expect(e.apoyo == "Toca un sobre para guardarlo. Los otros 3 se quedan sin abrir.")
        #expect(e.avisoCupo == "Ya tienes 3. Toca uno para quitarlo.")
    }

    @Test func guardarYRecuperar() throws {
        let d = try #require(UserDefaults(suiteName: "kith.test.eleccion"))
        d.removePersistentDomain(forName: "kith.test.eleccion")
        EleccionGuardado.guardar(["A", "B"], semana: "2026-W50", en: d)
        #expect(EleccionGuardado.recuperar(semana: "2026-W50", candidatas: ["A", "B", "C"], en: d) == ["A", "B"])
        #expect(EleccionGuardado.recuperar(semana: "2026-W51", candidatas: ["A"], en: d).isEmpty)
    }

    @Test func filtraIdsQueYaNoEstan() throws {
        let d = try #require(UserDefaults(suiteName: "kith.test.eleccion2"))
        d.removePersistentDomain(forName: "kith.test.eleccion2")
        EleccionGuardado.guardar(["A", "X", "B"], semana: "s", en: d)
        #expect(EleccionGuardado.recuperar(semana: "s", candidatas: ["A", "B"], en: d) == ["A", "B"])
    }

    @Test func marcadosInicialesSeRecortanAlCupo() {
        let e = EleccionEstado(elegir: 2, total: 6, marcados: ["A", "A", "B", "C"])
        #expect(e.marcados == ["A", "B"])
    }
}
