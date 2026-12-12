import Foundation
import Testing
@testable import Kith

/// Contrato v1.4: Ana presenta, Bruno recibe, Carla es presentada. Y Bruno puede pedírselo a Ana.
struct PapelesV14Tests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
    }

    @Test func losTextosDelServidorCasanConLosPapeles() {
        #expect(PapelPresentacion(rawValue: "presentas") == .presentas)
        #expect(PapelPresentacion(rawValue: "recibes") == .recibes)
        #expect(PapelPresentacion(rawValue: "te_presentan") == .tePresentan)
    }

    @Test func pedidaSeDecodificaYPorDefectoEsFalse() throws {
        let sin = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "recibes", "estado": "sugerida", "porque": "p", "con_cafe": false }
        """)
        #expect(sin.estaPedida == false)
        let con = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "presentas", "estado": "sugerida", "porque": "p", "con_cafe": false, "pedida": true }
        """)
        #expect(con.estaPedida)
    }

    @Test func brunoNoVeANadieHastaQueCarlaAcepta() throws {
        let bruno = try decode(Presentacion.self, """
        { "id": "PR1", "conexion_id": "C1", "papel": "recibes", "estado": "aceptada", "porque": "p",
          "otra": { "id": "R300", "nombre": "Carla Vidal", "puesto": "", "empresa": "", "ciudad": "Madrid" }, "con_cafe": true }
        """)
        #expect(bruno.papel == .recibes)
        #expect(bruno.otra?.nombre == "Carla Vidal")
        #expect(bruno.otra?.puesto == "")
    }

    @Test func lasVistasRotadasSonCoherentes() {
        let ana = PresentacionEjemplos.ana(.sugerida)
        let bruno = PresentacionEjemplos.bruno(.sugerida)
        let carla = PresentacionEjemplos.carla(.propuesta)
        #expect(ana.papel == .presentas)
        #expect(bruno.papel == .recibes)
        #expect(carla.papel == .tePresentan)
        #expect(bruno.otra == nil)
        #expect(bruno.estaRevelada == false)
        #expect(PresentacionEjemplos.bruno(.aceptada).estaRevelada)
        #expect(carla.seMuestraEnLista())
        #expect(PresentacionEjemplos.carla(.rechazada).seMuestraEnLista() == false)
    }
}
