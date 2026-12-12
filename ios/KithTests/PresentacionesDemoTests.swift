import Foundation
import Testing
@testable import Kith

/// La demo sin red tiene un solo iPhone: tiene que poder enseñar los tres papeles del trío.
struct PresentacionesDemoTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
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

struct PresentacionesHojaTests {
    @Test func errorSoloSiFallaYNoHayLista() {
        #expect(PresentacionesHoja.enseñaError(fallo: true, vacia: true))
        #expect(!PresentacionesHoja.enseñaError(fallo: true, vacia: false))
        #expect(!PresentacionesHoja.enseñaError(fallo: false, vacia: true))
        #expect(!PresentacionesHoja.enseñaError(fallo: false, vacia: false))
    }
}
