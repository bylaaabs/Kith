import Foundation

/// Gracias con rasgo (v1.5). Va aparte del protocolo `KithService`: solo el cliente HTTP las tiene.
extension APIClient {
    func enviarGracias(conexion id: String, rasgos: [RasgoGracias], texto: String?) async throws -> Gracias {
        struct In: Encodable { let rasgos: [String]; let texto: String? }
        return try await post("/api/conexiones/\(esc(id))/gracias", In(rasgos: rasgos.map(\.rawValue), texto: texto))
    }

    func gracias() async throws -> GraciasLista { try await get("/api/gracias") }

    func reaccionar(gracias id: String) async throws -> Gracias {
        struct In: Encodable { let reaccion: String }
        return try await post("/api/gracias/\(esc(id))/reaccion", In(reaccion: "alegrado"))
    }
}

/// Lo que llaman las pantallas de gracias. Los errores salen en la alerta de siempre (`intentar`).
extension AppModel {
    nonisolated private static func cliente(_ s: any KithService) throws -> APIClient {
        guard let api = s as? APIClient else { throw KithError.servidor("Gracias no disponibles.") }
        return api
    }

    /// Envía las gracias. `nil` si no ha ido bien (el error ya se ha enseñado).
    func enviarGracias(conexion id: String, rasgos: [RasgoGracias], texto: String?) async -> Gracias? {
        let limpio = texto?.trimmingCharacters(in: .whitespacesAndNewlines)
        let frase = (limpio?.isEmpty ?? true) ? nil : limpio
        return await intentar { s in try await Self.cliente(s).enviarGracias(conexion: id, rasgos: rasgos, texto: frase) }
    }

    /// Recibidas y enviadas. Silencioso: si falla, Tus kith sigue igual.
    func cargarGracias() async -> GraciasLista? {
        await intentar(silencioso: true) { s in try await Self.cliente(s).gracias() }
    }

    /// «Me ha alegrado el día». Solo quien la recibe.
    func reaccionar(gracias id: String) async -> Gracias? {
        await intentar(reintentos: 1, silencioso: true) { s in try await Self.cliente(s).reaccionar(gracias: id) }
    }
}
