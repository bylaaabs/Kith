import Foundation

/// "Antes del café" (contrato v1.5): tres temas sacados de las palabras de la otra persona y lo que tú le aportas.
/// Llega a ciegas: el servidor ya ha quitado nombres, empresas y cualquier pista.
nonisolated struct Charla: Codable, Sendable, Hashable {
    nonisolated struct Tema: Codable, Sendable, Hashable {
        var titulo: String
        var pregunta: String
        var porQue: String
    }

    var temas: [Tema]
    var tuAporte: String
    var llevate: String
    /// "claude" o "plantilla".
    var origen: String

    var preparadaConClaude: Bool { origen == "claude" }
}

extension APIClient {
    /// `GET /api/quedadas/:id/charla`. 404 si no es tuya, 409 si está cancelada.
    func charla(quedada id: String) async throws -> Charla {
        try await get("/api/quedadas/\(esc(id))/charla")
    }
}
