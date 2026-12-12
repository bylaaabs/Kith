import Foundation
import Observation
import UIKit

/// Estado global: sesión, servidor, modo demo y paso del alta.
@Observable
final class AppModel {
    enum Paso: String { case bienvenida, perfil, entrevista, listo }

    /// URL fijada al compilar (`KITH_SERVER_URL` en `Config/Server.local.xcconfig` → Info.plist).
    static let defaultServerURL: String = {
        let v = (Bundle.main.object(forInfoDictionaryKey: "KITH_SERVER_URL") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return v.hasPrefix("http") ? v : "http://localhost:8787"
    }()

    var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: Keys.server) }
    }
    /// Modo demo elegido a mano en Yo (se guarda).
    var demoManual: Bool {
        didSet { UserDefaults.standard.set(demoManual, forKey: Keys.demo) }
    }
    /// El modo demo se activó solo porque el servidor no respondía (no se guarda: se vuelve a probar al abrir).
    var demoAutomatico = false
    var demoMode: Bool {
        get { demoManual || demoAutomatico }
        set { demoManual = newValue; demoAutomatico = false }
    }
    /// El servidor arrancó en modo demo (`DEMO=1` → `/api/salud` `demo: true`): un solo iPhone, el otro es del kit.
    /// No se activa porque el motor esté degradado (`motor_degradado`).
    var servidorDemo = false
    /// Modo demo local o del servidor: se puede simular el encuentro y pulsar "Estamos juntos".
    var encuentroSimulado: Bool { demoMode || servidorDemo }
    var paso: Paso {
        didSet { UserDefaults.standard.set(paso.rawValue, forKey: Keys.paso) }
    }
    var usuario: Usuario?
    var errorMessage: String?
    var selectedTab: Tab = .propuestas
    /// Quedada que hay que abrir (al hacer match desde Propuestas).
    var quedadaAbierta: String?
    /// Al abrirla, ir directo a cambiar sitio y hora ("Cambiar" en el match).
    var cambiarQuedada = false

    enum Tab: Hashable { case propuestas, quedadas, red, yo }

    /// Yo › Demo › "Estoy en el evento": simula estar dentro de la geocerca (por defecto en el simulador y en demo local).
    var simularEnEvento: Bool {
        didSet { UserDefaults.standard.set(simularEnEvento, forKey: Keys.simularEvento) }
    }
    let ubicacion = UbicacionEvento()

    func estaEnEvento(_ evento: Evento) -> Bool {
        simularEnEvento || ubicacion.dentro(de: evento)
    }

    /// Solo en DEBUG: `-kithPantalla tirada|tirada-evento|evento|match|match-propuesta|porque|final|quedadas|quedadas-abajo|quedadas-vacia|quedada-confirmada|quedada-elegir|quedada-kith|entrevista|disponibilidad` abre esa pantalla con datos de demo.
    let pantallaDebug: String?

    static var esSimulador: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    private(set) var token: String?
    let demo: DemoService

    private enum Keys {
        static let server = "kith.serverURL"
        static let demo = "kith.demoMode"
        static let paso = "kith.paso"
        static let token = "kith.token"
        static let simularEvento = "kith.simularEnEvento"
    }

    init() {
        let d = UserDefaults.standard
        serverURL = d.string(forKey: Keys.server) ?? Self.defaultServerURL
        demoManual = d.bool(forKey: Keys.demo)
        paso = Paso(rawValue: d.string(forKey: Keys.paso) ?? "") ?? .bienvenida
        token = Keychain.read(Keys.token)
        simularEnEvento = d.object(forKey: Keys.simularEvento) as? Bool ?? (Self.esSimulador || d.bool(forKey: Keys.demo))
        #if DEBUG
        pantallaDebug = d.string(forKey: "kithPantalla")
        demo = DemoService(pantalla: d.string(forKey: "kithPantalla"))
        if let pantalla = pantallaDebug {
            demoAutomatico = true
            paso = pantalla == "entrevista" || pantalla == "disponibilidad" ? .entrevista : .listo
            usuario = DemoData.usuario
            simularEnEvento = pantalla != "tirada" && pantalla != "final"
            if pantalla.hasPrefix("quedada") {
                selectedTab = .quedadas
                quedadaAbierta = ["quedada-confirmada": "Q-P1", "quedada-elegir": "Q-P2", "quedada-kith": "Q-P3"][pantalla]
            }
        }
        #else
        pantallaDebug = nil
        demo = DemoService()
        #endif
    }

    /// Se suma cada vez que el servidor vuelve tras un demo automático: las pestañas se recargan.
    private(set) var recargas = 0
    @ObservationIgnored private var ultimaSonda: Date?

    /// Para lo que pasa entre dos iPhone (tap, Buscar, agitar) y para operar sobre una quedada.
    /// Con el modo demo (a mano, o automático porque el servidor sigue sin responder: `intentar` lo
    /// vuelve a probar antes) la quedada es de ejemplo y va al demo. En otro caso, al servidor real.
    var servicioEncuentro: any KithService {
        if demoMode || token == nil { return service }
        guard let url = URL(string: serverURL) else { return service }
        return APIClient(baseURL: url, token: token)
    }

    var service: any KithService {
        if demoMode { return demo }
        guard let url = URL(string: serverURL) else { return demo }
        return APIClient(baseURL: url, token: token)
    }

    /// Comprueba el servidor al arrancar; si no responde, pasa a modo demo.
    func arrancar() async {
        if !demoMode {
            do {
                guard let url = URL(string: serverURL) else { throw KithError.urlInvalida }
                let salud = try await APIClient(baseURL: url, token: nil, timeout: 3).salud()
                servidorDemo = salud.demo
                descartarSesionDemo()
            } catch {
                activarDemoAutomatico()
            }
        }
        if paso != .bienvenida, usuario == nil {
            usuario = await intentar { try await $0.yo() }
        }
    }

    func activarDemoAutomatico() {
        demoAutomatico = true
    }

    /// Los tokens falsos `demo-…` solo se guardan en el Llavero con el modo demo elegido a mano.
    func guardarSesion(_ sesion: Sesion) {
        token = sesion.token
        if demoManual || !Self.esTokenDemo(sesion.token) { Keychain.save(sesion.token, for: Keys.token) }
        usuario = sesion.usuario
    }

    nonisolated static func esTokenDemo(_ token: String?) -> Bool { token?.hasPrefix("demo-") == true }

    /// El servidor responde y la sesión es de demo (token `demo-…` de cuando no había servidor): no sirve, a bienvenida.
    func descartarSesionDemo() {
        if !demoManual, Self.esTokenDemo(token) { cerrarSesion() }
    }

    /// Estando en demo automático, vuelve a probar el servidor (`/api/salud`). Si responde, sale del demo
    /// automático y, con `recargar`, recarga las pestañas. Como mucho una prueba cada 4 s.
    @discardableResult
    func reprobarServidor(recargar: Bool) async -> Bool {
        guard demoAutomatico, !demoManual, pantallaDebug == nil, let url = URL(string: serverURL) else { return false }
        if let t = ultimaSonda, Date.now.timeIntervalSince(t) < 4 { return false }
        ultimaSonda = .now
        guard let salud = try? await APIClient(baseURL: url, token: nil, timeout: 2).salud() else { return false }
        servidorDemo = salud.demo
        demoAutomatico = false
        descartarSesionDemo()
        if recargar { recargas += 1 }
        return true
    }

    func cerrarSesion() {
        token = nil
        Keychain.delete(Keys.token)
        usuario = nil
        paso = .bienvenida
        selectedTab = .propuestas
    }

    /// Llama al servicio. Los errores se muestran en una alerta (salvo `silencioso`) y devuelve `nil`.
    /// - `sinFallbackDemo`: para lo que pasa entre dos iPhone reales (tap, agitar, la quedada en Buscar).
    ///   Si el servidor no responde reintenta `reintentos` veces y nunca pasa a demo: la demo inventaría
    ///   a la otra persona.
    /// - Sin él (pantallas de solo lectura): reintenta una vez y, si sigue sin responder, pasa a modo demo.
    @discardableResult
    func intentar<T: Sendable>(
        sinFallbackDemo: Bool = false, reintentos: Int = 2, silencioso: Bool = false,
        _ op: @Sendable (any KithService) async throws -> T
    ) async -> T? {
        var intento = 0
        if sinFallbackDemo { await reprobarServidor(recargar: false) }
        while true {
            do {
                return try await op(sinFallbackDemo ? servicioEncuentro : service)
            } catch KithError.sinRespuesta where sinFallbackDemo || !demoMode {
                let maximo = sinFallbackDemo ? reintentos : 1
                if intento < maximo, !Task.isCancelled {
                    intento += 1
                    try? await Task.sleep(for: .milliseconds(600))
                    continue
                }
                if sinFallbackDemo {
                    if !silencioso { errorMessage = "El servidor no responde. Revisa la wifi y Yo › Servidor." }
                    return nil
                }
                activarDemoAutomatico()
                do { return try await op(demo) } catch { if !silencioso { errorMessage = error.localizedDescription } }
            } catch is CancellationError {
            } catch {
                if !silencioso { errorMessage = error.localizedDescription }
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
