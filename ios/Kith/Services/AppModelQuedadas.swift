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
