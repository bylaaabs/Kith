import Foundation
import Testing
@testable import Kith

struct ComunidadTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
    }

    private let propuestaBase = """
    "id": "P1",
    "otro": { "rol": "r", "nivel": "Mid", "ciudad": "Madrid", "sector": "s" },
    "porque_para_ti": "a", "porque_para_el_otro": "b", "pregunta": "¿c?", "citas": [],
    "estado": "pendiente", "semana": "2026-W50"
    """

    @Test func propuestaConComunidad() throws {
        let p = try decode(Propuesta.self, "{ \(propuestaBase), \"comunidad\": \"Comunidad Nova\" }")
        #expect(p.comunidad == "Comunidad Nova")
    }

    @Test func propuestaSinComunidadDeUnServidorViejo() throws {
        let p = try decode(Propuesta.self, "{ \(propuestaBase) }")
        #expect(p.comunidad == nil)
    }

    private let conexionBase = """
    "id": "C1",
    "otra": { "id": "R1", "nombre": "Ana", "puesto": "p", "empresa": "e", "ciudad": "Madrid" },
    "donde": "Café", "cuando": "2026-12-12T10:00:00Z"
    """

    @Test func conexionConYSinComunidad() throws {
        let con = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"quedada\", \"comunidad\": \"Nova\" }")
        #expect(con.comunidad == "Nova")
        let sin = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"quedada\" }")
        #expect(sin.comunidad == nil)
    }

    @Test func conexionNacidaDeUnaPresentacion() throws {
        let c = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"presentacion\" }")
        #expect(c.origen == .encuentro)
    }

    private let usuarioBase = """
    "id": "R007", "nombre": "Marta", "puesto": "p", "empresa": "e", "ciudad": "Madrid",
    "busca": [], "ofrece": [], "nova_importado": true
    """

    @Test func usuarioConYSinComunidades() throws {
        let con = try decode(Usuario.self, "{ \(usuarioBase), \"comunidades\": [\"Nova\", \"Kith\"] }")
        #expect(con.comunidades == ["Nova", "Kith"])
        let sin = try decode(Usuario.self, "{ \(usuarioBase) }")
        #expect(sin.comunidades.isEmpty)
    }

    @Test func demoTraeComunidad() async throws {
        let demo = DemoService()
        let semana = try await demo.propuestas()
        #expect(semana.propuestas.allSatisfy { $0.comunidad != nil })
        #expect(try await demo.red().allSatisfy { $0.comunidad != nil })
        #expect(try await demo.yo().comunidades.isEmpty == false)
    }
}

struct CorreoTests {
    @Test func validos() {
        #expect(Validacion.correoValido("a@b.co"))
        #expect(Validacion.correoValido("  marta.ruiz+kith@nova.es "))
    }

    @Test func invalidos() {
        #expect(!Validacion.correoValido("a@b"))
        #expect(!Validacion.correoValido(""))
        #expect(!Validacion.correoValido("a b@c.co"))
        #expect(!Validacion.correoValido("@b.co"))
        #expect(!Validacion.correoValido("a@.co"))
        #expect(!Validacion.correoValido("a@b."))
        #expect(!Validacion.correoValido("a@@b.co"))
    }
}

struct PresentacionesTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
    }

    private let carla = """
    { "id": "R300", "nombre": "Carla Vidal", "puesto": "Head of Growth", "empresa": "Nova", "ciudad": "Madrid" }
    """

    private let bruno = """
    { "id": "R045", "nombre": "Diego Martín", "puesto": "Engineering Manager", "empresa": "Cabify", "ciudad": "Madrid" }
    """

    @Test func decodificaLosTresPapeles() throws {
        let recibes = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "recibes", "estado": "sugerida", "porque": "p",
          "otra": \(carla), "con_cafe": false }
        """)
        #expect(recibes.papel == .recibes)
        #expect(recibes.estado == .sugerida)
        #expect(recibes.otra?.nombre == "Carla Vidal")
        #expect(recibes.conexionId == "C1")
        #expect(recibes.conCafe == false)

        let te = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "te_presentan", "estado": "propuesta", "porque": "p", "con_cafe": true }
        """)
        #expect(te.papel == .tePresentan)
        #expect(te.otra == nil)
        #expect(te.conCafe)

        let presentas = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "presentas", "estado": "aceptada", "porque": "p",
          "otra": \(bruno), "con_cafe": true, "quedada_id": "Q9" }
        """)
        #expect(presentas.papel == .presentas)
        #expect(presentas.otra?.nombre == "Diego Martín")
        #expect(presentas.estado == .aceptada)
        #expect(presentas.quedadaId == "Q9")
    }

    @Test func estadoRechazado() throws {
        let p = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "te_presentan", "estado": "rechazada", "porque": "p", "con_cafe": false }
        """)
        #expect(p.estado == .rechazada)
    }

    @Test func antesDeAdelantarNoHayNada() async throws {
        let demo = DemoService(papel: .recibes)
        #expect(try await demo.presentaciones().isEmpty)
    }

    @Test func brunoSoloVeACarlaAlFinal() async throws {
        let demo = DemoService(papel: .tePresentan)
        try await demo.adelantar(conexion: nil)
        let sugerida = try #require(try await demo.presentaciones().first)
        #expect(sugerida.estado == .sugerida)
        #expect(sugerida.otra == nil)
        #expect(!sugerida.porque.contains("Carla"))

        _ = try await demo.presentar(presentacion: sugerida.id, conCafe: true)
        let propuesta = try #require(try await demo.presentaciones().first)
        #expect(propuesta.estado == .propuesta)
        #expect(propuesta.otra == nil)

        let aceptada = try await demo.responder(presentacion: sugerida.id, acepta: true)
        #expect(aceptada.estado == .aceptada)
        #expect(aceptada.otra?.nombre == "Carla Vidal")
        #expect(aceptada.conCafe)
    }

    @Test func siCarlaPasaBrunoNuncaLaVe() async throws {
        let demo = DemoService(papel: .tePresentan)
        try await demo.adelantar(conexion: nil)
        let id = try #require(try await demo.presentaciones().first?.id)
        _ = try await demo.presentar(presentacion: id, conCafe: false)
        let r = try await demo.responder(presentacion: id, acepta: false)
        #expect(r.estado == .rechazada)
        #expect(r.otra == nil)
    }

    @Test func anaVeACarlaDesdeElPrimerMomento() async throws {
        let demo = DemoService(papel: .recibes)
        try await demo.adelantar(conexion: "C1")
        let p = try #require(try await demo.presentaciones().first)
        #expect(p.papel == .recibes)
        #expect(p.otra?.nombre == "Carla Vidal")
        #expect(p.conexionId == "C1")
    }

    @Test func carlaNoVeNadaHastaQueAnaPresenta() async throws {
        let demo = DemoService(papel: .presentas)
        try await demo.adelantar(conexion: nil)
        #expect(try await demo.presentaciones().isEmpty)
        _ = try await demo.presentar(presentacion: "PR1", conCafe: false)
        let p = try #require(try await demo.presentaciones().first)
        #expect(p.papel == .presentas)
        #expect(p.estado == .propuesta)
    }

    @Test func registroEnLaDemoSeGuardaEnLocal() async throws {
        let demo = DemoService()
        try await demo.registro(nombre: "Marta", email: "marta@nova.es")
        await #expect(throws: KithError.self) { try await demo.registro(nombre: "", email: "marta@nova.es") }
        await #expect(throws: KithError.self) { try await demo.registro(nombre: "Marta", email: "marta@") }
    }
}
