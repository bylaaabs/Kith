import Foundation
import Testing
@testable import Kith

/// La demo sin red tiene un solo iPhone: tiene que poder enseñar los tres papeles del trío.
struct PresentacionesDemoTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
    }

    @Test func unSoloIPhoneRecorreLosTresPapeles() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)

        let ana = try #require(try await demo.presentaciones().first)
        #expect(ana.papel == .recibes)
        #expect(ana.otra?.nombre == "Carla Vidal")
        _ = try await demo.presentar(presentacion: ana.id, conCafe: false)

        await demo.verComo(papel: .presentas)
        let carla = try #require(try await demo.presentaciones().first)
        #expect(carla.papel == .presentas)
        #expect(carla.estado == .propuesta)
        #expect(carla.otra?.nombre == "Diego Martín")
        _ = try await demo.responder(presentacion: carla.id, acepta: true)

        await demo.verComo(papel: .tePresentan)
        let bruno = try #require(try await demo.presentaciones().first)
        #expect(bruno.papel == .tePresentan)
        #expect(bruno.estado == .aceptada)
        #expect(bruno.otra?.nombre == "Carla Vidal")
    }

    @Test func cambiarDePapelNoReiniciaElTrio() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)
        _ = try await demo.presentar(presentacion: "PR1", conCafe: false)
        await demo.verComo(papel: .tePresentan)
        await demo.verComo(papel: .recibes)
        #expect(try await demo.presentaciones().first?.estado == .propuesta)
    }

    @Test func elTrioSigueALaConexionElegida() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: "C2")
        _ = try await demo.presentar(presentacion: "PR1", conCafe: false)
        await demo.verComo(papel: .presentas)
        let p = try #require(try await demo.presentaciones().first)
        #expect(p.conexionId == "C2")
        #expect(p.otra?.nombre == "Irene Sanz")
        #expect(p.porque.contains("Irene"))
        #expect(!p.porque.contains("Diego"))
    }

    @Test func trasElCafeEnVivoLaPresentacionVaALaConexionNueva() async throws {
        let demo = DemoService()
        _ = try await demo.tap(con: "R112")
        let nueva = try #require(try await demo.red().first)
        try await demo.adelantar(conexion: nil)
        _ = try await demo.presentar(presentacion: "PR1", conCafe: false)
        await demo.verComo(papel: .presentas)
        let p = try #require(try await demo.presentaciones().first)
        #expect(p.conexionId == nueva.id)
        #expect(p.otra == nueva.otra)
    }

    @Test func laTarjetaNombraAlUsuarioDeLaDemo() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)
        await demo.verComo(papel: .tePresentan)
        let p = try #require(try await demo.presentaciones().first)
        #expect(p.porque.contains("Marta"))
        #expect(!p.porque.contains("Ana"))
    }

    @Test func sinConexionesNoSePuedeAdelantar() async throws {
        let demo = DemoService(pantalla: "quedadas-vacia")
        await #expect(throws: KithError.self) { try await demo.adelantar(conexion: nil) }
        #expect(try await demo.presentaciones().isEmpty)
    }

    @Test func aceptarConCafeCreaLaQuedadaDirectaYAnadeAlContacto() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)
        let antes = try await demo.quedadas().count
        _ = try await demo.presentar(presentacion: "PR1", conCafe: true)
        await demo.verComo(papel: .presentas)
        let r = try await demo.responder(presentacion: "PR1", acepta: true)

        let qid = try #require(r.quedadaId)
        let quedadas = try await demo.quedadas()
        #expect(quedadas.count == antes + 1)
        let q = try #require(quedadas.first { $0.id == qid })
        #expect(q.aCiegas == false)
        #expect(q.esACiegas == false)
        #expect(q.estado == .confirmada)
        #expect(q.local != nil && q.hora != nil)
        #expect(try await demo.red().contains { $0.otra.nombre == "Carla Vidal" })
    }

    @Test func aceptarSinCafeNoCreaQuedada() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)
        let antes = try await demo.quedadas().count
        _ = try await demo.presentar(presentacion: "PR1", conCafe: false)
        let r = try await demo.responder(presentacion: "PR1", acepta: true)
        #expect(r.quedadaId == nil)
        #expect(try await demo.quedadas().count == antes)
        #expect(try await demo.red().contains { $0.otra.nombre == "Carla Vidal" })
    }

    @Test func siCarlaPasaNoSeAnadeNada() async throws {
        let demo = DemoService()
        try await demo.adelantar(conexion: nil)
        let red = try await demo.red().count
        _ = try await demo.presentar(presentacion: "PR1", conCafe: true)
        _ = try await demo.responder(presentacion: "PR1", acepta: false)
        #expect(try await demo.red().count == red)
        #expect(try await demo.quedadas().isEmpty)
    }

    @Test func quedadaConYSinACiegas() throws {
        let base = """
        "id": "Q1", "propuesta_id": "P1", "otro": { "rol": "r", "nivel": "", "ciudad": "", "sector": "" },
        "locales": [], "estado": "confirmada", "yo_llegado": false, "otro_llegado": false, "pregunta": "?"
        """
        #expect(try decode(Quedada.self, "{ \(base) }").esACiegas)
        #expect(try decode(Quedada.self, "{ \(base), \"a_ciegas\": true }").esACiegas)
        #expect(try decode(Quedada.self, "{ \(base), \"a_ciegas\": false }").esACiegas == false)
    }

    @Test func fichaConYSinComunidad() throws {
        #expect(try decode(Ficha.self, #"{ "rol": "r", "nivel": "", "ciudad": "", "sector": "" }"#).comunidad == nil)
        #expect(try decode(Ficha.self, #"{ "rol": "r", "nivel": "", "ciudad": "", "sector": "", "comunidad": "Nova" }"#).comunidad == "Nova")
    }
}
