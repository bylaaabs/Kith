import Foundation

/// Lo que llaman las pantallas de presentaciones (v1.4). Los errores salen en la alerta de siempre (`intentar`).
extension AppModel {
    /// `true` si ha llegado la lista (la hoja usa el `false` para enseñar "Probar otra vez").
    @discardableResult
    func cargarPresentaciones(silencioso: Bool = false) async -> Bool {
        guard let lista = await intentar(silencioso: silencioso, { try await $0.presentaciones() }) else { return false }
        presentaciones = lista
        return true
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

    /// "Ver como Carla" (atajo oculto en Yo, solo demo): cambia la sesión a Carla (R037) y recarga sus presentaciones.
    /// Guarda la sesión original para `volverAMiPapel`. Con cualquier otro papel equivale a volver.
    func verComo(_ papel: PapelPresentacion) async {
        guard papel == .tePresentan else { await volverAMiPapel(); return }
        guard atajosDemo || servidorDemo else { errorMessage = "Solo disponible en la demo."; return }
        guard let sesion = await intentar({ try await $0.verComo(papel: papel) }) else { return }
        if sesionOriginal == nil, let token, let usuario { sesionOriginal = Sesion(token: token, usuario: usuario) }
        // De paso: el Llavero sigue con tu sesión, así que al volver a abrir la app vuelves a ser tú.
        guardarSesion(sesion, persistir: false)
        papelVisto = papel
        presentaciones = []
        await cargarPresentaciones()
    }

    /// Solo demo: entra como una persona del kit (Ana o Bruno) y salta a Tus kith. `true` si ha ido bien.
    @discardableResult
    func entrarComo(persona id: String) async -> Bool {
        guard atajosDemo || servidorDemo else { errorMessage = "Solo disponible en la demo."; return false }
        guard let sesion = await intentar({ try await $0.entrarDemo(persona: id) }) else { return false }
        sesionOriginal = nil
        papelVisto = nil
        guardarSesion(sesion)
        presentaciones = []
        paso = .listo
        selectedTab = .red
        recargas += 1
        return true
    }

    /// Deja de ver como otra persona y vuelve a la sesión de antes.
    func volverAMiPapel() async {
        guard let original = sesionOriginal else { papelVisto = nil; return }
        guardarSesion(original)
        sesionOriginal = nil
        papelVisto = nil
        presentaciones = []
        await cargarPresentaciones()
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
