import Foundation
import Observation
import UIKit

/// Estado global: sesión, servidor y paso del alta.
@Observable
final class AppModel {
    enum Paso: String { case bienvenida, alta, listo }

    /// URL fijada al compilar (`KITH_SERVER_URL` en `Config/Server.local.xcconfig` → Info.plist).
    static let defaultServerURL: String = {
        let v = (Bundle.main.object(forInfoDictionaryKey: "KITH_SERVER_URL") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return v.hasPrefix("http") ? v : "http://localhost:8787"
    }()

    var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: Keys.server) }
    }
    /// El servidor no responde (último intento fallido): la app enseña el aviso con Reintentar, nunca datos de ejemplo.
    /// Solo lo marcan las llamadas que ve la persona (no los sondeos silenciosos) y `arrancar`.
    var sinServidor = false
    /// Alguna llamada ha llegado bien en esta sesión: las pestañas ya tienen datos que enseñar aunque se corte la red,
    /// así que un corte breve no debe cambiarlas por el aviso de "sin servidor".
    private(set) var tuvoDatos = false
    /// El servidor arrancó en modo demo (`DEMO=1` → `/api/salud` `demo: true`): un solo iPhone, el otro es del kit.
    /// No se activa porque el motor esté degradado (`motor_degradado`).
    var servidorDemo = false
    /// Atajos de demo abiertos en el servidor real (`ATAJOS_DEMO=1`): enseña la sección de demo sin simular el encuentro.
    var atajosDemo = false
    /// Con el servidor en modo demo, «Estamos juntos» sin el otro iPhone conecta con alguien del kit en el evento
    /// (no se simula ninguna distancia: «Aquí» solo sale con UWB de verdad).
    var encuentroSimulado: Bool { servidorDemo }
    var paso: Paso {
        didSet { UserDefaults.standard.set(paso.rawValue, forKey: Keys.paso) }
    }
    var usuario: Usuario?
    var errorMessage: String?
    /// El texto del último fallo de `intentar`, también en silencio: las hojas lo enseñan en línea (la alerta no sale sobre una hoja).
    var ultimoError: String?
    /// v1.4: presentaciones de tu red según tu papel en cada una (ver `AppModelPresentaciones`).
    var presentaciones: [Presentacion] = []
    /// Papel con el que se enseña el trío cuando se usa "Ver como" (en Yo, botón oculto).
    var papelVisto: PapelPresentacion?
    /// Sesión de quien abrió "Ver como", para volver a ella.
    @ObservationIgnored var sesionOriginal: Sesion?
    /// Línea que confirma un cambio de persona de la demo ("Ahora eres Thomas"). La enseña Tus kith,
    /// porque cambiar de persona recarga las pestañas y la sección de Yo que lo pidió desaparece.
    var avisoDemo: String?
    var selectedTab: Tab = .propuestas
    /// Quedada que hay que abrir (al hacer match desde Propuestas).
    var quedadaAbierta: String?
    /// Al abrirla, ir directo a cambiar sitio y hora ("Cambiar" en el match).
    var cambiarQuedada = false

    enum Tab: Hashable { case propuestas, quedadas, red, yo }

    /// Tus kith (v. `AppModelRed`): cafés sin valorar (globo de la pestaña), el kith recién revelado
    /// que se resalta al llegar y la valoración que pide abrir el aviso "¿Qué tal el café?".
    var porValorar = 0
    var kithNuevo: String?
    var valorarPendiente: String?

    /// Yo › Demo › "Estoy en el evento": simula estar dentro de la geocerca (por defecto en el simulador).
    var simularEnEvento: Bool {
        didSet { UserDefaults.standard.set(simularEnEvento, forKey: Keys.simularEvento) }
    }
    let ubicacion = UbicacionEvento()

    /// Simular solo vale con un servidor de demo (o en el simulador): en el servidor real manda la ubicación.
    var puedeSimularEvento: Bool { servidorDemo || atajosDemo || Self.esSimulador }

    func estaEnEvento(_ evento: Evento) -> Bool {
        (simularEnEvento && puedeSimularEvento) || ubicacion.dentro(de: evento)
    }

    static var esSimulador: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    private(set) var token: String?

    private enum Keys {
        static let server = "kith.serverURL"
        static let paso = "kith.paso"
        static let token = "kith.token"
        static let simularEvento = "kith.simularEnEvento"
    }

    init() {
        let d = UserDefaults.standard
        serverURL = d.string(forKey: Keys.server) ?? Self.defaultServerURL
        let guardado = d.string(forKey: Keys.paso) ?? ""
        // "perfil" y "entrevista" eran los pasos del alta con chat: ahora todo es "alta".
        paso = Paso(rawValue: guardado) ?? (["perfil", "entrevista"].contains(guardado) ? .alta : .bienvenida)
        token = Keychain.read(Keys.token)
        simularEnEvento = d.object(forKey: Keys.simularEvento) as? Bool ?? Self.esSimulador
        escucharAvisoValorar()
    }

    /// Se suma cada vez que el servidor vuelve tras un corte: las pestañas se recargan.
    var recargas = 0
    @ObservationIgnored private var ultimaSonda: Date?

    private var baseURL: URL {
        URL(string: serverURL) ?? URL(string: Self.defaultServerURL) ?? URL(fileURLWithPath: "/")
    }

    /// Siempre el servidor real: no hay datos de ejemplo en la app.
    var service: any KithService { APIClient(baseURL: baseURL, token: token, session: sesionHTTP) }
    /// Solo las pruebas la cambian (para simular las respuestas del servidor).
    @ObservationIgnored var sesionHTTP: URLSession = .shared

    /// Comprueba el servidor al arrancar; si no responde, `sinServidor`.
    func arrancar() async {
        // Un token `demo-…` es de cuando la app tenía servidor falso: no vale en el servidor real.
        if token?.hasPrefix("demo-") == true { cerrarSesion(enServidor: false) }
        if let salud = try? await APIClient(baseURL: baseURL, token: nil, timeout: 3).salud() {
            servidorDemo = salud.demo; atajosDemo = salud.atajos ?? salud.demo
            sinServidor = false
        } else {
            sinServidor = true
        }
        if paso != .bienvenida, token != nil, usuario == nil, !sinServidor {
            usuario = await intentar { try await $0.yo() }
        }
    }

    /// - Parameter persistir: `false` para una sesión de paso ("Ver como"): no se escribe en el Llavero,
    ///   así que al volver a abrir la app sigues siendo tú.
    func guardarSesion(_ sesion: Sesion, persistir: Bool = true) {
        if persistir, cambiaDePersona(sesion) { Task { await Recordatorios.shared.olvidarTodo() } }
        if usuario?.id != sesion.usuario.id { RedGuardada.borrar() }
        token = sesion.token
        if persistir { Keychain.save(sesion.token, for: Keys.token) }
        usuario = sesion.usuario
        sinServidor = false
    }

    /// Otra cuenta en este iPhone: los avisos de cafés de la anterior ya no son suyos.
    private func cambiaDePersona(_ sesion: Sesion) -> Bool {
        if let actual = usuario?.id { return actual != sesion.usuario.id }
        return token != nil && token != sesion.token
    }

    /// Vuelve a probar `/api/salud`. Si responde, quita el aviso y, con `recargar`, recarga las pestañas.
    /// Con `forzar` (botón Reintentar) no espera entre pruebas; si no, como mucho una cada 4 s.
    @discardableResult
    func reprobarServidor(recargar: Bool, forzar: Bool = false) async -> Bool {
        guard sinServidor else { return false }
        if !forzar, let t = ultimaSonda, Date.now.timeIntervalSince(t) < 4 { return false }
        ultimaSonda = .now
        guard let salud = try? await APIClient(baseURL: baseURL, token: nil, timeout: forzar ? 3 : 2).salud() else { return false }
        servidorDemo = salud.demo; atajosDemo = salud.atajos ?? salud.demo
        sinServidor = false
        // Si arrancó sin servidor, aún no sabemos quién eres (lo necesitan el encuentro y Yo).
        if paso != .bienvenida, token != nil, usuario == nil {
            usuario = await intentar(silencioso: true) { try await $0.yo() }
        }
        // Con un encuentro o un evento abiertos no se recarga todo: cerraría la búsqueda a mitad.
        // Cada pantalla vuelve a pedir lo suyo en su siguiente sondeo.
        if recargar, pantallaEncendida == 0 { recargas += 1 }
        return true
    }

    /// Cierra la sesión: el token deja de valer en el servidor (si responde), se quitan los recordatorios
    /// de las quedadas de esta cuenta y no queda nada abierto para quien entre después en este iPhone.
    func cerrarSesion(enServidor: Bool = true) {
        if enServidor, token != nil {
            let servicio = service
            Task { try? await servicio.salir() }
        }
        Task { await Recordatorios.shared.olvidarTodo() }
        token = nil
        Keychain.delete(Keys.token)
        RedGuardada.borrar()
        usuario = nil
        presentaciones = []
        papelVisto = nil
        sesionOriginal = nil
        quedadaAbierta = nil
        cambiarQuedada = false
        errorMessage = nil
        paso = .bienvenida
        selectedTab = .propuestas
    }

    /// Elimina la cuenta en el servidor y, si sale bien, cierra la sesión aquí.
    func eliminarCuenta() async -> Bool {
        guard await intentar({ try await $0.eliminarCuenta() }) != nil else { return false }
        cerrarSesion(enServidor: false)
        return true
    }

    /// Llama al servidor. Los errores se muestran en una alerta (salvo `silencioso`) y devuelve `nil`.
    /// Si no responde reintenta `reintentos` veces y marca `sinServidor` (aviso con Reintentar).
    @discardableResult
    func intentar<T: Sendable>(
        reintentos: Int = 1, silencioso: Bool = false,
        _ op: @Sendable (any KithService) async throws -> T
    ) async -> T? {
        var intento = 0
        ultimoError = nil
        while true {
            do {
                let r = try await op(service)
                if sinServidor { sinServidor = false }
                tuvoDatos = true
                return r
            } catch KithError.sinRespuesta {
                if Task.isCancelled { return nil }
                if intento < reintentos {
                    intento += 1
                    try? await Task.sleep(for: .milliseconds(600))
                    continue
                }
                // Un sondeo silencioso (cada 2 s en Buscar, el refresco de Quedadas) no tumba la pantalla:
                // la siguiente vuelta reintenta. El aviso es solo para lo que la persona ha pedido.
                ultimoError = "No hay conexión con el servidor. Revisa la wifi y Yo › Ajustes › Servidor."
                if !silencioso {
                    sinServidor = true
                    errorMessage = ultimoError
                }
            } catch KithError.sesionCaducada {
                // Una sola vez: la primera llamada que lo ve cierra la sesión y avisa; las demás callan.
                guard token != nil else { return nil }
                cerrarSesion(enServidor: false)
                errorMessage = KithError.sesionCaducada.errorDescription
            } catch is CancellationError {
            } catch {
                ultimoError = error.localizedDescription
                if !silencioso, !Task.isCancelled { errorMessage = ultimoError }
            }
            return nil
        }
    }

    // MARK: - Pantalla encendida

    @ObservationIgnored private var pantallaEncendida = 0

    /// Mientras haya alguna pantalla de encuentro o evento abierta, el iPhone no se bloquea solo.
    func mantenerPantalla(_ encendida: Bool) {
        pantallaEncendida = max(0, pantallaEncendida + (encendida ? 1 : -1))
        UIApplication.shared.isIdleTimerDisabled = pantallaEncendida > 0
    }
}
