import Foundation

/// Lo que llaman las pantallas de presentaciones (v1.4). Los errores salen en la alerta de siempre (`intentar`).
extension AppModel {
    func cargarPresentaciones() async {
        if let lista = await intentar({ try await $0.presentaciones() }) { presentaciones = lista }
    }

    /// Ana presenta a Carla a Bruno, con o sin café. `true` si ha ido bien.
    @discardableResult
    func presentar(_ id: String, conCafe: Bool) async -> Bool {
        guard let p = await intentar({ try await $0.presentar(presentacion: id, conCafe: conCafe) }) else { return false }
        guardar(p)
        return true
    }

    /// Carla acepta o pasa. `true` si ha ido bien.
    @discardableResult
    func responder(presentacion id: String, acepta: Bool) async -> Bool {
        guard let p = await intentar({ try await $0.responder(presentacion: id, acepta: acepta) }) else { return false }
        guardar(p)
        return true
    }

    /// Bruno se lo pide a Ana. `true` si ha ido bien.
    @discardableResult
    func pedir(_ id: String) async -> Bool {
        guard let p = await intentar({ try await $0.pedir(presentacion: id) }) else { return false }
        guardar(p)
        return true
    }

    /// Solo demo: retrasa 24 h la última conexión para que salgan las sugerencias.
    @discardableResult
    func adelantar24h(conexion id: String? = nil) async -> Bool {
        guard await intentar({ try await $0.adelantar(conexion: id) }) != nil else { return false }
        await cargarPresentaciones()
        return true
    }

    /// "Ver como Carla" (botón oculto en Yo): la pantalla enseña la tarjeta de ese papel.
    func verComo(_ papel: PapelPresentacion?) {
        papelVisto = papel
    }

    /// Nombre y correo al final del alta. Si falla, el error llega a quien llama para reintentar.
    func registrar(nombre: String, email: String, comunidad: String? = nil) async throws {
        try await service.registro(nombre: nombre, email: email, comunidad: comunidad)
    }

    private func guardar(_ p: Presentacion) {
        if let i = presentaciones.firstIndex(where: { $0.id == p.id }) {
            presentaciones[i] = p
        } else {
            presentaciones.append(p)
        }
    }
}
