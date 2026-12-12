import Foundation
import Testing
@testable import Kith

@Suite("Gracias con rasgo")
struct GraciasTests {
    static let json = """
    {
      "recibidas": [{
        "id": "G1a2b3c4d5e", "conexion_id": "Cs-pareja",
        "de": { "id": "R038", "nombre": "Bruno Sanz", "puesto": "Diseñador", "empresa": "Acme", "ciudad": "Madrid" },
        "a": { "id": "R031", "nombre": "Ana Ruiz", "puesto": "PM", "empresa": "Beta", "ciudad": "Madrid" },
        "rasgos": ["claridad", "algo_nuevo", "paciencia"],
        "texto": "Me llevo la idea del portfolio.",
        "creada": "2026-12-12T10:00:00.000Z"
      }],
      "enviadas": [{
        "id": "G9", "conexion_id": "Cs-pareja",
        "de": { "id": "R031", "nombre": "Ana Ruiz", "puesto": "PM", "empresa": "Beta", "ciudad": "Madrid" },
        "a": { "id": "R038", "nombre": "Bruno Sanz", "puesto": "Diseñador", "empresa": "Acme", "ciudad": "Madrid" },
        "rasgos": ["me_hizo_pensar"], "reaccion": "alegrado",
        "creada": "2026-12-12T09:00:00.000Z"
      }]
    }
    """

    @Test func decodificaYDescartaRasgosDesconocidos() throws {
        let lista = try KithJSON.decoder().decode(GraciasLista.self, from: Data(Self.json.utf8))
        let r = try #require(lista.recibidas.first)
        #expect(r.conexionId == "Cs-pareja")
        #expect(r.de.nombre == "Bruno Sanz")
        #expect(r.rasgos == [.claridad, .paciencia])
        #expect(r.texto == "Me llevo la idea del portfolio.")
        #expect(r.reaccion == nil)
        #expect(lista.pendiente?.id == "G1a2b3c4d5e")
        let e = try #require(lista.enviadas.first)
        #expect(e.rasgos == [.meHizoPensar])
        #expect(e.alegrado)
        #expect(e.texto == nil)
        #expect(lista.enviada(conexion: "Cs-pareja")?.id == "G9")
    }

    @Test func fraseConUnoYDosRasgos() {
        #expect(RasgoGracias.frase([.claridad]) == "tu claridad")
        #expect(RasgoGracias.frase([.claridad, .paciencia]) == "tu claridad y tu paciencia")
        #expect(RasgoGracias.frase([.generosidad, .meHizoPensar]) == "tu generosidad y hacerle pensar")
        #expect(GraciasTexto.vista([.claridad]) == "Gracias por tu claridad")
        #expect(GraciasTexto.vista([]) == "Gracias")
        #expect(GraciasTexto.vista([.meHizoPensar]) == "Gracias por hacerme pensar")
        #expect(RasgoGracias.frase([.claridad, .meHizoPensar], voz: .suya) == "su claridad y hacerte pensar")
    }

    @Test func fraseRecibida() throws {
        let lista = try KithJSON.decoder().decode(GraciasLista.self, from: Data(Self.json.utf8))
        let r = try #require(lista.recibidas.first)
        #expect(GraciasTexto.recibida(r) == "Bruno te da las gracias por tu claridad y tu paciencia")
    }

    @Test func rasgosCoincidenConElServidor() {
        #expect(RasgoGracias.allCases.map(\.rawValue) == ["generosidad", "claridad", "franqueza", "paciencia", "me_hizo_pensar"])
    }
}
