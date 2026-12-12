import Foundation
import Observation

/// Estado global: sesión, servidor, modo demo y paso del alta.
@Observable
final class AppModel {
    enum Paso: String { case bienvenida, perfil, entrevista, listo }

    static let defaultServerURL = "http://localhost:8787"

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
    /// El servidor responde pero está en modo demo (`/api/salud` → `demo: true`): un solo iPhone, el otro es del kit.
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

    enum Tab: Hashable { case propuestas, quedadas, red, yo }

    /// Yo › Demo › "Estoy en el evento": simula estar dentro de la geocerca (por defecto en el simulador y en demo local).
    var simularEnEvento: Bool {
        didSet { UserDefaults.standard.set(simularEnEvento, forKey: Keys.simularEvento) }
    }
    let ubicacion = UbicacionEvento()

    func estaEnEvento(_ evento: Evento) -> Bool {
        simularEnEvento || ubicacion.dentro(de: evento)
    }

    /// Solo en DEBUG: `-kithPantalla tirada|tirada-evento|evento|match|porque|final|quedadas|quedadas-abajo|quedadas-vacia|quedada-confirmada|quedada-elegir` abre esa pantalla con datos de demo.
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
            paso = .listo
            usuario = DemoData.usuario
            simularEnEvento = pantalla != "tirada" && pantalla != "final"
            if pantalla.hasPrefix("quedada") {
                selectedTab = .quedadas
                quedadaAbierta = ["quedada-confirmada": "Q-P1", "quedada-elegir": "Q-P2"][pantalla]
            }
        }
        #else
        pantallaDebug = nil
        demo = DemoService()
        #endif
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

    func guardarSesion(_ sesion: Sesion) {
        token = sesion.token
        Keychain.save(sesion.token, for: Keys.token)
        usuario = sesion.usuario
    }

    func cerrarSesion() {
        token = nil
        Keychain.delete(Keys.token)
        usuario = nil
        paso = .bienvenida
        selectedTab = .propuestas
    }

    /// Llama al servicio. Si el servidor no responde, cambia a modo demo y reintenta una vez.
    /// Los errores se muestran en una alerta y devuelve `nil`.
    @discardableResult
    func intentar<T: Sendable>(_ op: @Sendable (any KithService) async throws -> T) async -> T? {
        do {
            return try await op(service)
        } catch KithError.sinRespuesta where !demoMode {
            activarDemoAutomatico()
            do { return try await op(demo) } catch { errorMessage = error.localizedDescription }
        } catch is CancellationError {
        } catch {
            errorMessage = error.localizedDescription
        }
        return nil
    }
}
