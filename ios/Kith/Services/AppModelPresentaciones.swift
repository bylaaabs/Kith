import Foundation
import UIKit

/// Lo que llaman las pantallas de presentaciones (v1.4). Los errores salen en la alerta de siempre (`intentar`).
extension AppModel {
    /// `true` si ha llegado la lista (la hoja usa el `false` para enseñar "Probar otra vez").
    /// Con `silencioso` (el sondeo en vivo) un fallo no saca la alerta ni reintenta.
    @discardableResult
    func cargarPresentaciones(silencioso: Bool = false) async -> Bool {
        guard let lista = await intentar(reintentos: silencioso ? 0 : 1, silencioso: silencioso, { try await $0.presentaciones() }) else { return false }
        if lista != presentaciones { presentaciones = lista }
        return true
    }

    /// Hay algo que puede cambiar desde el otro iPhone: Ana espera a que Bruno lo pida o a que Carla conteste,
    /// Bruno espera a Ana o a Carla. Mientras, las pantallas de presentaciones sondean el servidor.
    var presentacionesEnEspera: Bool {
        presentaciones.contains { p in
            switch (p.papel, p.estado) {
            case (.presentas, .sugerida), (.presentas, .propuesta): true
            case (.recibes, .sugerida), (.recibes, .propuesta), (.recibes, .rechazada): true
            case (.recibes, .aceptada): p.conCafe && p.quedadaId == nil
            default: false
            }
        }
    }

    /// Presentaciones en las que te toca hacer algo: presentar (Ana), pedirla (Bruno, si aún no) o contestar (Carla).
    var presentacionesPendientes: Int {
        presentaciones.filter { p in
            switch (p.papel, p.estado) {
            case (.presentas, .sugerida): true
            case (.recibes, .sugerida): !p.pedida
            case (.tePresentan, .propuesta): true
            default: false
            }
        }.count
    }

    /// Bloquea y denuncia a la persona de la tarjeta. Sale de la lista al momento. `true` si ha ido bien.
    @discardableResult
    func bloquear(presentacion id: String) async -> Bool {
        guard await intentar({ try await $0.bloquear(presentacion: id) }) != nil else { return false }
        presentaciones.removeAll { $0.id == id }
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
    /// La sesión de Carla vive solo en memoria: si se cierra la app, se vuelve a abrir con la de siempre.
    /// Recarga todas las pestañas (son de Carla) y salta a Tus kith, donde está su presentación.
    func verComo(_ papel: PapelPresentacion) async {
        guard papel == .tePresentan else { await volverAMiPapel(); return }
        guard atajosDemo || servidorDemo else { errorMessage = "Solo disponible en la demo."; return }
        guard let sesion = await intentar({ try await $0.verComo(papel: papel) }) else { return }
        if sesionOriginal == nil, let token, let usuario { sesionOriginal = Sesion(token: token, usuario: usuario) }
        guardarSesion(sesion, persistir: false)
        papelVisto = papel
        cambiarDePersona(aviso: "Ahora ves la app como \(Self.pila(sesion.usuario.nombre)).")
    }

    /// Solo demo: entra como una persona del kit (Ana o Bruno) y salta a Tus kith. `true` si ha ido bien.
    @discardableResult
    func entrarComo(persona id: String) async -> Bool {
        guard atajosDemo || servidorDemo else { errorMessage = "Solo disponible en la demo."; return false }
        guard let sesion = await intentar({ try await $0.entrarDemo(persona: id) }) else { return false }
        sesionOriginal = nil
        papelVisto = nil
        guardarSesion(sesion)
        paso = .listo
        cambiarDePersona(aviso: "Ahora eres \(Self.pila(sesion.usuario.nombre)).")
        return true
    }

    /// Deja de ver como otra persona y vuelve a la sesión de antes.
    func volverAMiPapel() async {
        guard let original = sesionOriginal else { papelVisto = nil; return }
        guardarSesion(original)
        sesionOriginal = nil
        papelVisto = nil
        cambiarDePersona(aviso: "Has vuelto a ser \(Self.pila(original.usuario.nombre)).")
    }

    /// Tras cambiar de persona: todas las pestañas se recargan con la sesión nueva y se abre Tus kith.
    /// La vibración sale de aquí porque la pantalla que lo pidió se rehace con la recarga.
    private func cambiarDePersona(aviso: String) {
        presentaciones = []
        selectedTab = .red
        avisoDemo = aviso
        recargas += 1
        // Otra persona: las pestañas se montan de cero (MainTabView va con `generacionSesion`).
        generacionSesion += 1
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private static func pila(_ nombre: String) -> String {
        String(nombre.split(separator: " ").first ?? Substring(nombre))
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
