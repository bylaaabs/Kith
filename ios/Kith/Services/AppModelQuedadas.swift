import Foundation
import UIKit

extension APIClient {
    /// Cualquiera de los dos puede cancelar hasta que os conectáis. Los dos veis "cancelada", sin decir quién.
    func cancelar(quedada id: String) async throws -> Quedada {
        try await post("/api/quedadas/\(esc(id))/cancelar", Empty())
    }
}

extension AppModel {
    /// Lo que se ve cuando ya os habéis conectado (el servidor responde 409).
    nonisolated static let cancelarYaConectados = "Ya os habéis conectado: este café ya cuenta."

    /// El servidor da 409 al cancelar una quedada ya conectada; su texto habla de "conectado".
    nonisolated static func mensajeCancelar(_ error: any Error) -> any Error {
        if case KithError.servidor(let texto) = error, texto.localizedCaseInsensitiveContains("conectado") {
            return KithError.servidor(cancelarYaConectados)
        }
        return error
    }

    /// "No puedo ir": cancela el café para los dos. Quita el recordatorio de 1 h (y la Live Activity, si la hay)
    /// y devuelve la quedada nueva. Si falla, el mensaje queda en `errorMessage`.
    func cancelar(_ q: Quedada) async -> Quedada? {
        let id = q.id
        let nueva: Quedada? = await intentar(reintentos: 1) { s in
            guard let api = s as? APIClient else { throw KithError.servidor("No se puede cancelar ahora.") }
            do { return try await api.cancelar(quedada: id) } catch { throw Self.mensajeCancelar(error) }
        }
        guard let nueva else { return nil }
        await Recordatorios.shared.sincronizar(nueva)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        return nueva
    }
}
