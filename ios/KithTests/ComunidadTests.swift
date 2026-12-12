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
        let c = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"presentacion\", \"presentada_por\": { \"id\": \"U1\", \"nombre\": \"Ana Sol\" } }")
        #expect(c.origen == .presentacion)
        #expect(c.presentadaPor?.nombre == "Ana Sol")
        let rara = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"otra-cosa\" }")
        #expect(rara.origen == .encuentro)
    }

    @Test func conexionConContactoDelOtro() throws {
        let json = "{ \"id\": \"C1\", \"otra\": { \"id\": \"R1\", \"nombre\": \"Ana\", \"puesto\": \"\", \"empresa\": \"\", \"ciudad\": \"Madrid\", \"contacto\": { \"linkedin\": \"https://www.linkedin.com/in/ana\", \"email\": \"ana@x.com\" } }, \"donde\": \"Café\", \"cuando\": \"2026-12-12T10:00:00Z\", \"origen\": \"quedada\" }"
        let c = try decode(Conexion.self, json)
        #expect(c.otra.contacto?.email == "ana@x.com")
        #expect(c.otra.contacto?.linkedinURL?.host() == "www.linkedin.com")
        let sin = try decode(Conexion.self, "{ \(conexionBase), \"origen\": \"quedada\" }")
        #expect(sin.otra.contacto == nil)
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

    @Test func chipOcultoSinComunidad() {
        #expect(ComunidadChip.texto(nil) == nil)
        #expect(ComunidadChip.texto("") == nil)
        #expect(ComunidadChip.texto("  ") == nil)
        #expect(ComunidadChip.texto(" Nova ") == "Nova")
        #expect(ComunidadChip.texto("Claude Community Madrid") == "Claude Community Madrid")
    }

    @Test func comunidadVisibleDeLaPropuesta() throws {
        let ficha = try decode(Propuesta.self, """
        { "id": "P1", "otro": { "rol": "r", "nivel": "Mid", "ciudad": "Madrid", "sector": "s", "comunidad": "Nova" },
          "porque_para_ti": "a", "porque_para_el_otro": "b", "pregunta": "¿c?", "citas": [], "estado": "pendiente", "semana": "2026-W50" }
        """)
        #expect(ficha.comunidadVisible == "Nova")
        let arriba = try decode(Propuesta.self, "{ \(propuestaBase), \"comunidad\": \"Claude Community Madrid\" }")
        #expect(arriba.comunidadVisible == "Claude Community Madrid")
        let vacia = try decode(Propuesta.self, "{ \(propuestaBase), \"comunidad\": \"\" }")
        #expect(vacia.comunidadVisible == nil)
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
        let presentas = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "presentas", "estado": "sugerida", "porque": "p",
          "otra": \(carla), "con_cafe": false }
        """)
        #expect(presentas.papel == .presentas)
        #expect(presentas.estado == .sugerida)
        #expect(presentas.otra?.nombre == "Carla Vidal")
        #expect(presentas.conexionId == "C1")
        #expect(presentas.conCafe == false)

        let te = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "recibes", "estado": "propuesta", "porque": "p", "con_cafe": true }
        """)
        #expect(te.papel == .recibes)
        #expect(te.otra == nil)
        #expect(te.conCafe)

        let tePresentan = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "te_presentan", "estado": "aceptada", "porque": "p",
          "otra": \(bruno), "con_cafe": true, "quedada_id": "Q9" }
        """)
        #expect(tePresentan.papel == .tePresentan)
        #expect(tePresentan.otra?.nombre == "Diego Martín")
        #expect(tePresentan.estado == .aceptada)
        #expect(tePresentan.quedadaId == "Q9")
    }

    @Test func estadoRechazado() throws {
        let p = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "recibes", "estado": "rechazada", "porque": "p", "con_cafe": false }
        """)
        #expect(p.estado == .rechazada)
    }
}
