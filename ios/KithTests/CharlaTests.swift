import Foundation
import Testing
@testable import Kith

/// Respuesta de ejemplo de `GET /api/quedadas/:id/charla` (contrato v1.5): textos genéricos, no datos de la app.
private let ejemplo = """
{
  "temas": [
    { "titulo": "Su reto de ahora", "pregunta": "Pregúntale cómo está resolviendo esto: «un reto»", "por_que": "Es su reto." },
    { "titulo": "Lo que busca", "pregunta": "Cuéntale tu experiencia con esto: «algo»", "por_que": "Es lo que busca." },
    { "titulo": "Lo que sabe contar", "pregunta": "Pregúntale qué aprendió en esto: «otra cosa»", "por_que": "Se ofrece a hablar de ello." }
  ],
  "tu_aporte": "Puedes ayudarle con algo que busca: preparar entrevistas.",
  "llevate": "Una idea concreta para tu reto de este trimestre",
  "origen": "claude"
}
"""

struct CharlaTests {
    @Test func decodificaSnakeCase() throws {
        let c = try KithJSON.decoder().decode(Charla.self, from: Data(ejemplo.utf8))
        #expect(c.temas.count == 3)
        #expect(c.temas[0].porQue == "Es su reto.")
        #expect(c.tuAporte.hasPrefix("Puedes ayudarle"))
        #expect(c.llevate == "Una idea concreta para tu reto de este trimestre")
        #expect(c.preparadaConClaude)
    }

    @Test func plantillaNoEsClaude() throws {
        let json = ejemplo.replacingOccurrences(of: "\"claude\"", with: "\"plantilla\"")
        let c = try KithJSON.decoder().decode(Charla.self, from: Data(json.utf8))
        #expect(!c.preparadaConClaude)
    }
}
