import Foundation
import Testing
@testable import Kith

/// "No puedo ir": la quedada cancelada no avisa, quita su recordatorio y el 409 se cuenta con calma.
struct CancelarTests {
    private let ahora = Date(timeIntervalSince1970: 1_797_000_000)

    private func quedada(_ estado: EstadoQuedada, dentro: TimeInterval = 3 * 3600) -> Quedada {
        let local = Local(id: "L1", nombre: "Pez Tortilla", barrio: "Malasaña", minutosA: 5, minutosB: 7,
                          patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.42, lon: -3.70)
        let hora = ISO8601DateFormatter().string(from: ahora.addingTimeInterval(dentro))
        return Quedada(id: "QC", propuestaId: "P1",
                       otro: Ficha(rol: "Diseñadora", nivel: "Senior", ciudad: "Madrid", sector: "Fintech", distanciaKm: nil),
                       locales: [local], local: local, hora: hora, propuestaPorMi: nil, estado: estado,
                       yoLlegado: false, otroLlegado: false, otroNiToken: nil, pregunta: "¿Qué te trajo aquí?")
    }

    @Test func canceladaNoAvisa() {
        #expect(Recordatorios.aviso(para: quedada(.cancelada), ahora: ahora) == nil)
    }

    @Test func sincronizarQuitaElRecordatorio() async {
        let centro = CentroFalso()
        centro.pendientePermiso = false // ya concedido: el permiso solo se pide con «Avisarme»
        let r = Recordatorios(centro: centro, ahora: { [ahora] in ahora })
        await r.sincronizar(quedada(.confirmada))
        #expect(centro.pendientes["kith.recordatorio.QC"] != nil)
        await r.sincronizar(quedada(.cancelada))
        #expect(centro.pendientes["kith.recordatorio.QC"] == nil)
    }

    @Test @MainActor func yaConectadosSeExplicaSinCulpa() {
        let e = AppModel.mensajeCancelar(KithError.servidor("Esta quedada ya terminó: os habéis conectado."))
        #expect(e.localizedDescription == "Ya os habéis conectado: este café ya cuenta.")
        let otro = AppModel.mensajeCancelar(KithError.sinRespuesta)
        #expect(otro.localizedDescription == KithError.sinRespuesta.localizedDescription)
    }

    @Test func soloSeOfreceMientrasSePuedeCancelar() {
        #expect(BotonNoPuedoIr.estadosCancelables.contains(.confirmada))
        #expect(!BotonNoPuedoIr.estadosCancelables.contains(.conectados))
        #expect(!BotonNoPuedoIr.estadosCancelables.contains(.cancelada))
    }

    @Test func avisaSiQuedaPoco() {
        #expect(NoPuedoIrSheet.quedaPoco(quedada(.confirmada, dentro: 3600), ahora: ahora))
        #expect(!NoPuedoIrSheet.quedaPoco(quedada(.confirmada, dentro: 3 * 3600), ahora: ahora))
        #expect(!NoPuedoIrSheet.quedaPoco(quedada(.confirmada, dentro: -600), ahora: ahora))
    }

    @Test func filaNoDiceQuien() {
        let t = QuedadaCanceladaFila.texto(quedada(.cancelada))
        #expect(t.hasPrefix("Café cancelado · Pez Tortilla, "))
        #expect(!t.contains("Diseñadora"))
    }
}
