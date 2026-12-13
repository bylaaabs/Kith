import Testing
@testable import Kith

/// El grafo de Presentaciones sale de Tus kith + las presentaciones: cada papel cuelga donde toca y sin «+N».
@MainActor
struct GrafoPresentacionesTests {
    private func kith(_ id: String, _ nombre: String, conexion: String) -> Conexion {
        Conexion(id: conexion, otra: PersonaRevelada(id: id, nombre: nombre, fotoUrl: nil, puesto: "", empresa: "", ciudad: "Madrid"),
                 donde: "Café", cuando: "2026-12-12T10:00:00Z", pregunta: nil, servido: nil, origen: .quedada)
    }
    private let red: [Conexion] = []

    @Test func recibesCuelgaDeAnaConCandadoYTeToca() {
        let red = [kith("ana", "Ana López", conexion: "C1")]
        let p = Presentacion(id: "S1", conexionId: "C1", papel: .recibes, estado: .sugerida, porque: "…", conCafe: false)
        let g = GrafoPresentaciones.desde(red: red, presentaciones: [p])
        #expect(g.ramas.count == 1)
        #expect(g.ramas[0].kith == "ana")
        #expect(g.ramas[0].nombre == nil)
        #expect(g.ramas[0].tono == .teToca)
        #expect(g.ramas[0].bocadillo == "Ana puede presentarte a alguien")
        #expect(g.teTocan == 1)
    }

    @Test func cafeDePresentacionSigueACiegas() {
        let red = [kith("ana", "Ana", conexion: "C1")]
        let p = Presentacion(id: "S1", conexionId: "C1", papel: .recibes, estado: .aceptada, porque: "…", conCafe: true, quedadaId: "Q1")
        let r = GrafoPresentaciones.desde(red: red, presentaciones: [p]).ramas[0]
        #expect(r.nombre == nil)
        #expect(r.cafe)
        #expect(r.bocadillo == "Café a ciegas")
    }

    @Test func presentasEsUnPuenteEntreDosKith() {
        let red = [kith("bruno", "Bruno", conexion: "C1"), kith("carla", "Carla Ruiz", conexion: "C2")]
        let carla = PersonaRevelada(id: "carla", nombre: "Carla Ruiz", fotoUrl: nil, puesto: "", empresa: "", ciudad: "Madrid")
        let p = Presentacion(id: "S1", conexionId: "C1", papel: .presentas, estado: .sugerida, porque: "…", otra: carla, conCafe: false)
        let r = GrafoPresentaciones.desde(red: red, presentaciones: [p]).ramas[0]
        #expect(r.kith == "bruno")
        #expect(r.puente == "carla")
        #expect(r.bocadillo == "¿Presentas a Carla?")
    }

    @Test func tePresentanCuelgaDeQuienTePresentaYRechazadaNoSale() {
        let red = [kith("ana", "Ana", conexion: "C9")]
        let ana = PersonaRevelada(id: "ana", nombre: "Ana", fotoUrl: nil, puesto: "", empresa: "", ciudad: "Madrid")
        let p = Presentacion(id: "S1", conexionId: "CX", papel: .tePresentan, estado: .propuesta, porque: "…", conCafe: true, presenta: ana)
        let no = Presentacion(id: "S2", conexionId: "CX", papel: .tePresentan, estado: .rechazada, porque: "…", conCafe: false, presenta: ana)
        let g = GrafoPresentaciones.desde(red: red, presentaciones: [p, no])
        #expect(g.ramas.map(\.id) == ["S1"])
        #expect(g.ramas[0].kith == "ana")
        #expect(g.ramas[0].bocadillo == "Ana quiere presentarte a alguien")
    }

    @Test func sinKithNoHayGrafo() {
        #expect(GrafoPresentaciones.desde(red: red, presentaciones: []).vacio)
    }
}
