import Foundation
import Testing
@testable import Kith

/// La galería de pantallas abre las vistas reales con `MuestrasKith`: si una muestra deja de decodificar,
/// la pantalla saldría vacía sin avisar.
@MainActor
struct MuestrasGaleriaTests {
    @Test func lasMuestrasDecodifican() {
        #expect(MuestrasKith.usuario.nombre == "Marina")
        #expect(!MuestrasKith.propuestas.isEmpty)
        #expect(MuestrasKith.candidatas.count > (MuestrasKith.semanaEleccion?.eleccion?.elegir ?? 0))
        #expect(MuestrasKith.propuestaMatch?.estado == .match)
        #expect(MuestrasKith.quedadaConfirmada?.local != nil)
        #expect(MuestrasKith.quedadaPropuesta != nil)
        #expect(MuestrasKith.conexiones.count == 2)
        #expect(MuestrasKith.eventoEnCurso != nil && MuestrasKith.eventoProximo != nil)
        #expect(MuestrasKith.decodificar(MuestrasDatos.gracias, as: GraciasLista.self)?.recibidas.isEmpty == false)
    }

    @Test func lasFechasSonRelativasAHoy() {
        let json = MuestrasKith.conFechas(#"{"hora":"@@D+1T17:00:00.000Z@@"}"#)
        #expect(!json.contains("@@"))
        let fecha = Formato.fecha(String(json.dropFirst(9).dropLast(2)))
        #expect(fecha.map { $0 > .now } == true)
    }

    @Test func elServidorDeMuestrasContestaCadaRuta() {
        for ruta in ["/api/yo", "/api/propuestas", "/api/quedadas", "/api/red", "/api/eventos", "/api/gracias", "/api/presentaciones"] {
            #expect(MuestrasKith.respuesta(metodo: "GET", ruta: ruta, modo: .datos)?.0 == 200, "\(ruta)")
        }
        let id = MuestrasKith.quedadaConfirmada?.id ?? ""
        #expect(MuestrasKith.respuesta(metodo: "GET", ruta: "/api/quedadas/\(id)", modo: .datos)?.0 == 200)
        #expect(MuestrasKith.respuesta(metodo: "GET", ruta: "/api/quedadas", modo: .vacio)?.1 == "[]")
        #expect(MuestrasKith.respuesta(metodo: "GET", ruta: "/api/red", modo: .error)?.0 == 500)
    }

    @Test func elModeloDeLaGaleriaNoTocaLaSesionReal() {
        let app = MuestrasKith.app()
        #expect(app.token == MuestrasKith.tokenGaleria)
        #expect(app.usuario?.nombre == "Marina")
    }
}
