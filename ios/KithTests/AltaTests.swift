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
        let demo = AltaModel(tieneSesion: false, usuario: nil)
        #expect(demo.pasos == [.nombre, .rol, .busca, .ofrece, .regla])
        #expect(!demo.puedeSeguir)
        let nova = Usuario(id: "u", nombre: "Ana", puesto: "CPO", empresa: "X", ciudad: "Madrid", fotoUrl: nil, busca: [], ofrece: [], regla: nil, novaImportado: true)
        let m = AltaModel(tieneSesion: true, usuario: nova)
        #expect(m.pasos == [.perfil, .busca, .ofrece, .regla])
        m.corregirPerfil()
        #expect(m.pasos == [.perfil, .rol, .busca, .ofrece, .regla])
        #expect(m.rol == "CPO")
    }

    @Test func errorDelServidorVuelveAlPasoQueToca() {
        let m = AltaModel(tieneSesion: false, usuario: nil)
        #expect(m.paso(paraError: "Cuéntanos qué buscas ahora: …") == .busca)
        #expect(m.paso(paraError: "Cuéntanos en qué puedes ofrecer ayuda: …") == .ofrece)
        #expect(m.paso(paraError: "Error 500") == nil)
    }
}
