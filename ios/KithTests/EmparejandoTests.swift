import Foundation
import Testing
@testable import Kith

struct EmparejandoTests {
    private func propuesta(_ id: String, _ estado: EstadoPropuesta = .pendiente) -> Propuesta {
        Propuesta(id: id,
                  otro: Ficha(rol: "Product Lead", nivel: "Senior", ciudad: "Madrid", sector: "Logística", distanciaKm: nil),
                  porqueParaTi: "a", porqueParaElOtro: "b", pregunta: "¿c?", citas: [],
                  estado: estado, quedadaId: nil, semana: "2026-W50")
    }

    private func semana(sobres: Int, eleccion: EleccionSemana? = nil) -> PropuestasSemana {
        PropuestasSemana(semana: "2026-W50", propuestas: (0..<sobres).map { propuesta("P\($0)") },
                         nadieEncaja: sobres == 0 && eleccion == nil, eleccion: eleccion)
    }

    private func conEleccion(candidatas: Int, elegir: Int = 3) -> PropuestasSemana {
        semana(sobres: 0, eleccion: EleccionSemana(pendiente: true, elegir: elegir,
                                                   candidatas: (0..<candidatas).map { propuesta("C\($0)") }))
    }

    @Test func pasosPorTiempo() {
        #expect(EmparejandoLogic.paso(ms: 0) == .leyendo)
        #expect(EmparejandoLogic.paso(ms: 899) == .leyendo)
        #expect(EmparejandoLogic.paso(ms: 900) == .nova)
        #expect(EmparejandoLogic.paso(ms: 1799) == .nova)
        #expect(EmparejandoLogic.paso(ms: 1800) == .comparando)
        #expect(EmparejandoLogic.paso(ms: 2699) == .comparando)
        #expect(EmparejandoLogic.paso(ms: 2700) == .escribiendo)
        #expect(EmparejandoLogic.paso(ms: 60_000) == .escribiendo)
    }

    @Test func textosDeLosPasos() {
        #expect(EmparejandoLogic.texto(.leyendo, candidatos: 5) == "Leyendo tu carta")
        #expect(EmparejandoLogic.texto(.nova, candidatos: 5) == "Nova busca a quien pides")
        #expect(EmparejandoLogic.texto(.comparando, candidatos: 200) == "Comparando con 200 personas")
        #expect(EmparejandoLogic.texto(.comparando, candidatos: 0) == "Buscando a quien encaje contigo")
        #expect(EmparejandoLogic.texto(.escribiendo, candidatos: 0) == "Escribiendo por qué os conviene")
    }

    @Test func lineaFinal() {
        #expect(EmparejandoLogic.final(nil) == "Tus sobres siguen llegando")
        #expect(EmparejandoLogic.final(semana(sobres: 0)) == "Todavía no hay nadie que encaje. Seguimos buscando")
        #expect(EmparejandoLogic.final(semana(sobres: 1)) == "1 sobre para ti esta semana")
        #expect(EmparejandoLogic.final(semana(sobres: 3)) == "3 sobres para ti esta semana")
        #expect(EmparejandoLogic.final(conEleccion(candidatas: 6)) == "6 personas encajan con los dos. Eliges 3")
    }

    @Test func eleccionSoloSiSobranCandidatas() {
        #expect(conEleccion(candidatas: 6).requiereEleccion)
        #expect(!conEleccion(candidatas: 3).requiereEleccion)
        #expect(!semana(sobres: 3).requiereEleccion)
        #expect(conEleccion(candidatas: 6).sobresEncontrados == 6)
    }

    @Test func pausaFinalMasLargaSinSobres() {
        #expect(EmparejandoLogic.pausaFinal(semana(sobres: 0)) == 1500)
        #expect(EmparejandoLogic.pausaFinal(semana(sobres: 3)) == 900)
        #expect(EmparejandoLogic.pausaFinal(nil) == 1200)
    }

    @Test func tiemposOrdenados() {
        #expect(EmparejandoLogic.suelo < EmparejandoLogic.aviso)
        #expect(EmparejandoLogic.aviso < EmparejandoLogic.techo)
    }

    @Test func servidorViejoNoMandaEleccion() throws {
        let json = #"{ "semana": "2026-W50", "nadie_encaja": false, "propuestas": [] }"#
        let s = try KithJSON.decoder().decode(PropuestasSemana.self, from: Data(json.utf8))
        #expect(s.eleccion == nil)
        #expect(!s.requiereEleccion)
    }

    @Test func servidorNuevoMandaEleccion() throws {
        let json = #"{ "semana": "2026-W50", "nadie_encaja": false, "propuestas": [], "eleccion": { "pendiente": true, "elegir": 3, "candidatas": [], "motor_real": true, "con_claude": false } }"#
        let s = try KithJSON.decoder().decode(PropuestasSemana.self, from: Data(json.utf8))
        #expect(s.eleccion?.motorReal == true)
        #expect(s.eleccion?.conClaude == false)
    }
}
