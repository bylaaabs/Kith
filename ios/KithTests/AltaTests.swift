import Foundation
import Testing
@testable import Kith

struct AltaFrasesTests {
    private func opcion(_ texto: String, _ frase: String) -> OpcionAlta { .init(texto: texto, frase: frase, ejemplo: "") }

    @Test func unirConcretaConPreposicion() {
        #expect(Frases.unir("un cofundador técnico", detalle: "fintech B2B") == "un cofundador técnico en fintech B2B")
        #expect(Frases.unir("cambiar de sector", detalle: "a fintech") == "cambiar de sector a fintech")
        #expect(Frases.unir("mi primer cliente", detalle: "  ") == "mi primer cliente")
        #expect(Frases.unir("experiencia en ventas", detalle: "B2B para sanidad", coma: true) == "experiencia en ventas, B2B para sanidad")
    }

    @Test func listaPegaElDetalleALaPrimera() {
        let a = opcion("A", "un mentor"), b = opcion("B", "inversión para mi proyecto")
        #expect(Frases.lista(elegidas: [a, b], detalle: "en ventas") == ["un mentor en ventas", "inversión para mi proyecto"])
        #expect(Frases.lista(elegidas: [], detalle: "pasar de consultoría a producto en fintech") == ["pasar de consultoría a producto en fintech"])
        #expect(Frases.lista(elegidas: [], detalle: " ").isEmpty)
    }

    @Test func maximoTresOpciones() {
        let o = (1...4).map { opcion("\($0)", "f\($0)") }
        let r = o.reduce([OpcionAlta]()) { AltaModel.alternado($0, $1) }
        #expect(r.map(\.texto) == ["2", "3", "4"])
        #expect(AltaModel.alternado(r, o[1]).map(\.texto) == ["3", "4"])
    }

    @Test func reglaYPasos() {
        #expect(Frases.regla([]) == nil)
        #expect(Frases.regla(["Que vaya al grano", "Que sea breve y concreto"]) == "Que vaya al grano. Que sea breve y concreto.")
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        #expect(m.pasos == [.rol, .busca, .ofrece, .regla, .carta])
        #expect(m.segmentosLlenos == 1)
        #expect(!m.puedeSeguir)
        m.pedirNombre()
        #expect(m.paso == .nombre)
        #expect(m.segmentosLlenos == AltaModel.segmentos)
        m.retroceder()
        #expect(m.paso == .carta)
        #expect(!m.pasos.contains(.nombre))
    }

    @Test func losChipsSinAreaPidenAreaYLaMeten() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        let mentor = OpcionesAlta.busca.first { $0.texto == "Un mentor" }!
        let cambio = OpcionesAlta.busca.first { $0.texto == "Cambiar de sector" }!
        m.indice = 1
        m.alternar(mentor, en: .busca)
        #expect(m.necesitaArea)
        #expect(!m.puedeSeguir)
        m.buscaArea = "producto"
        #expect(m.puedeSeguir)
        #expect(m.busca == ["un mentor en producto"])
        m.alternar(cambio, en: .busca)
        m.buscaArea = "salud"
        #expect(m.busca == ["un mentor en salud", "cambiar de sector a salud"])
        let cofundador = OpcionesAlta.busca[0]
        m.buscaElegidas = []
        m.alternar(cofundador, en: .busca)
        #expect(!m.necesitaArea)
        #expect(m.puedeSeguir)
    }

    @Test func borradorSeGuardaYSeRestaura() {
        let almacen = UserDefaults(suiteName: "kith.test.borrador")!
        almacen.removePersistentDomain(forName: "kith.test.borrador")
        let a = AltaModel(tieneSesion: false, usuario: nil, almacen: almacen)
        a.rol = "Fundador/a"
        a.buscaElegidas = [OpcionesAlta.busca[0]]
        a.indice = 2
        let b = AltaModel(tieneSesion: false, usuario: nil, almacen: almacen)
        #expect(b.rol == "Fundador/a")
        #expect(b.buscaElegidas == [OpcionesAlta.busca[0]])
        #expect(b.indice == 2)
        b.olvidarBorrador()
        #expect(BorradorAlta.leer(almacen) == nil)
    }

    @Test func errorDelServidorVuelveAlPasoQueToca() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        #expect(m.paso(paraError: "Cuéntanos qué buscas ahora: …") == .busca)
        #expect(m.paso(paraError: "Cuéntanos en qué puedes ofrecer ayuda: …") == .ofrece)
        #expect(m.paso(paraError: "Error 500") == nil)
    }
}
