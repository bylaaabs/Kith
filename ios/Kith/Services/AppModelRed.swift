import Foundation

/// Tus kith fuera de su pestaña: el globo de cafés sin valorar, el kith recién revelado y el aviso de valorar.
extension AppModel {
    /// Lo publica `AvisosDelegate` al tocar el aviso "¿Qué tal el café?"; `userInfo["conexion"]` es el id.
    static let abrirValoracion = Notification.Name("kith.abrirValoracion")

    /// Cuenta los cafés sin valorar para el globo de la pestaña Kith. Silencioso: si falla, deja el número de antes.
    func contarPorValorar() async {
        guard token != nil, !sinServidor else { return }
        if let red = await intentar(reintentos: 0, silencioso: true, { try await $0.red() }) { anotarRed(red) }
    }

    /// Con la red recién cargada (Tus kith o el globo) se pone al día el número.
    func anotarRed(_ red: [Conexion]) {
        porValorar = red.filter { $0.servido == nil }.count
    }

    /// Tras el revelado: un café más por valorar, se resalta en Tus kith y se avisa 1 h después para valorarlo.
    func nuevoKith(_ c: Conexion) {
        if c.servido == nil, kithNuevo != c.id { porValorar += 1 }
        kithNuevo = c.id
        Task { await Recordatorios.shared.programarValoracion(c) }
    }

    /// Valoración guardada en el servidor: baja el globo y se quita el aviso pendiente.
    func valoracionGuardada(_ conexion: String) {
        porValorar = max(0, porValorar - 1)
        if valorarPendiente == conexion { valorarPendiente = nil }
        Recordatorios.shared.quitarValoracion(conexion)
    }

    /// Al tocar el aviso: a Tus kith, que abre la valoración de ese café.
    func escucharAvisoValorar() {
        NotificationCenter.default.addObserver(forName: Self.abrirValoracion, object: nil, queue: .main) { [weak self] n in
            let id = n.userInfo?["conexion"] as? String
            MainActor.assumeIsolated {
                guard let self, let id else { return }
                self.valorarPendiente = id
                self.selectedTab = .red
            }
        }
    }
}
