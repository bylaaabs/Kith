import Foundation

/// Quedadas fuera de su pestaña: el recordatorio tocado y los avisos al día aunque no se abra Quedadas.
extension AppModel {
    /// Abre la quedada del recordatorio tocado (si ya hay sesión): pestaña Quedadas y su detalle.
    func abrirQuedadaDelAviso() {
        guard paso == .listo, let id = AvisosDelegate.quedadaPendiente else { return }
        AvisosDelegate.quedadaPendiente = nil
        selectedTab = .quedadas
        quedadaAbierta = id
    }

    /// Al arrancar y al volver a primer plano: si la otra persona confirmó, cambió o canceló con la app cerrada,
    /// el recordatorio de 1 h antes se programa, se mueve o se quita sin tener que abrir la pestaña.
    func sincronizarRecordatorios() async {
        guard paso == .listo, token != nil, !sinServidor else { return }
        guard let qs = await intentar(reintentos: 0, silencioso: true, { try await $0.quedadas() }) else { return }
        await Recordatorios.shared.sincronizar(qs)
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
    /// y devuelve la quedada nueva (la vibración la pone la hoja). Si falla, el mensaje queda en `errorMessage`.
    func cancelar(_ q: Quedada) async -> Quedada? {
        let id = q.id
        let nueva: Quedada? = await intentar(reintentos: 1) { s in
            do { return try await s.cancelar(quedada: id) } catch { throw Self.mensajeCancelar(error) }
        }
        guard let nueva else { return nil }
        await Recordatorios.shared.sincronizar(nueva)
        return nueva
    }
}
