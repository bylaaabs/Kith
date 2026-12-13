import Foundation
import Testing
@testable import Kith

/// Eventos en Quedadas: el servidor viejo no manda empieza/termina/estado y los nuevos endpoints se decodifican.
struct EventosQuedadasTests {
    private func decodificar<T: Decodable>(_ json: String, _ tipo: T.Type) throws -> T {
        try KithJSON.decoder().decode(T.self, from: Data(json.utf8))
    }

    @Test func eventoSinFechasNiEstadoCuentaComoEnCurso() throws {
        let e = try decodificar(#"{"id":"e1","nombre":"Hack","lugar":"Builderbase","asistentes":12,"lat":40.4,"lon":-3.7,"radio_m":150,"dentro":true}"#, Evento.self)
        #expect(e.empieza == nil && e.termina == nil && e.estado == nil)
        #expect(e.enCurso && !e.esProximo && !e.esTerminado)
        #expect(e.radioM == 150)
    }

    @Test func eventoConFechasYEstado() throws {
        let e = try decodificar(#"{"id":"e2","nombre":"Meetup","lugar":"Campus","asistentes":3,"empieza":"2026-12-17T18:00:00Z","termina":"2026-12-17T20:00:00Z","estado":"proximo"}"#, Evento.self)
        #expect(e.esProximo && !e.enCurso)
        #expect(e.fechaEmpieza == ISO8601DateFormatter().date(from: "2026-12-17T18:00:00Z"))
        #expect(e.horaQuedada == e.fechaEmpieza?.addingTimeInterval(1800))
    }

    @Test func listaDeEventos() throws {
        let l = try decodificar(#"{"eventos":[{"id":"a","nombre":"A","lugar":"L","asistentes":1,"estado":"en_curso"},{"id":"b","nombre":"B","lugar":"L","asistentes":2,"estado":"proximo","empieza":"2026-12-20T10:00:00Z"}]}"#, ListaEventos.self)
        #expect(l.eventos.map(\.id) == ["a", "b"])
        #expect(l.eventos[0].enCurso && l.eventos[1].esProximo)
    }

    @Test func posiblesConPropuestas() throws {
        let json = #"""
        {"estado":"proximo","empieza":"2026-12-20T10:00:00Z","posibles":[
          {"id":"p1","otro":{"rol":"Diseñadora","nivel":"Senior","ciudad":"Madrid","sector":"Producto"},
           "porque_para_ti":"Os une un reto.","porque_para_el_otro":"Y a ella también.","pregunta":"¿Qué te trajo?",
           "citas":[],"estado":"pendiente","quedada_id":null,"semana":"2026-W51"}]}
        """#
        let r = try decodificar(json, PosiblesEvento.self)
        #expect(r.estado == "proximo")
        #expect(r.posibles.count == 1)
        #expect(r.posibles[0].estado == .pendiente && r.posibles[0].porqueParaTi == "Os une un reto.")
    }

    @Test func posiblesVacioSiYaEmpezo() throws {
        let r = try decodificar(#"{"estado":"en_curso","posibles":[]}"#, PosiblesEvento.self)
        #expect(r.posibles.isEmpty && r.empieza == nil)
    }

    @Test func diaYHoraEnCristiano() {
        let t = Formato.diaYHora("2026-01-14T18:00:00Z")
        #expect(t?.contains(" · ") == true)
        #expect(Formato.diaYHora(nil) == nil)
    }
}
