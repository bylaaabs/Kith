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

    /// Solo se guarda si es distinta de la del build, y junto a la del build con la que se eligió:
    /// un build nuevo con otra URL no queda tapado por una vieja.
    var serverURL: String {
        didSet {
            let d = UserDefaults.standard
            if serverURL == Self.defaultServerURL {
                d.removeObject(forKey: Keys.server); d.removeObject(forKey: Keys.serverBuild)
            } else {
                d.set(serverURL, forKey: Keys.server); d.set(Self.defaultServerURL, forKey: Keys.serverBuild)
            }
        }
    }
    /// El servidor no responde: franja de aviso con Reintentar. Las pestañas que ya tenían datos los siguen enseñando;
    /// las que no, el aviso a pantalla completa. Nunca datos de ejemplo.
    var sinServidor = false
    /// Lo que se ve ahora salió de `CacheOffline` (lo último que cargaste), no del servidor.
    private(set) var usandoGuardado = false
    /// El servidor ha respondido al menos una vez desde que se abrió la app.
    private(set) var servidorVisto = false
    /// El servidor arrancó en modo demo (`DEMO=1` → `/api/salud` `demo: true`): un solo iPhone, el otro es del kit.
    /// No se activa porque el motor esté degradado (`motor_degradado`).
    var servidorDemo = false
    /// Atajos de demo abiertos en el servidor real (`ATAJOS_DEMO=1`): enseña la sección de demo sin simular el encuentro.
    var atajosDemo = false
    /// Con el servidor en modo demo, «Estamos juntos» sin el otro iPhone conecta con alguien del kit en el evento
    /// (no se simula ninguna distancia: «Aquí» solo sale con UWB de verdad).
    var encuentroSimulado: Bool { servidorDemo }
    var paso: Paso {
        didSet {
            UserDefaults.standard.set(paso.rawValue, forKey: Keys.paso)
            if paso == .listo, let id = avisoPendiente { abrirQuedada(id) }
        }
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
    /// Propuestas con un único sí. Todavía no tienen fecha ni id de quedada.
    var cafesEnEspera: [Propuesta] = [] {
        didSet { esperaCargada = true }
    }
    private(set) var esperaCargada = false

    private func limpiarEspera() {
        cafesEnEspera = []
        esperaCargada = false
    }
    /// Quedada que hay que abrir (al hacer match desde Propuestas).
    var quedadaAbierta: String?
    /// Al abrirla, ir directo a cambiar sitio y hora ("Cambiar" en el match).
    var cambiarQuedada = false

    // MARK: Solicitudes en directo (demo con dos iPhone)

    /// Última lectura de `/api/propuestas` del vigilante, cuándo salió la petición y un latido por lectura.
    /// Hoy la aplica en cuanto puede (aunque estés en otra pestaña), así una solicitud llega al momento
    /// y al volver nunca se ve una copia vieja (un café pendiente que ya es match).
    var semanaVigilada: PropuestasSemana?
    var semanaVigiladaPedida = Date.distantPast
    var latidoSolicitudes = 0

    /// Sobres en los que la otra persona ya ha dicho que sí y tú aún no has contestado.
    var solicitudesPendientes: Int {
        semanaVigilada?.propuestas.filter { $0.estado == .pendiente && $0.teLoPide == true }.count ?? 0
    }

    /// Mira cada 2 s, en cualquier pestaña, mientras la app está abierta. Solo con atajos (servidor de la demo).
    func vigilarSolicitudes() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled, atajosDemo, usuario != nil else { continue }
            let pedida = Date.now
            let quien = usuario?.id
            guard let s = await intentar(reintentos: 0, silencioso: true, { try await $0.propuestas() }),
                  !Task.isCancelled, quien == usuario?.id else { continue }
            semanaVigilada = s
            semanaVigiladaPedida = pedida
            latidoSolicitudes &+= 1
        }
    }

    enum Tab: Hashable { case propuestas, quedadas, eventos, red, yo }

    /// Tus kith (v. `AppModelRed`): cafés sin valorar (globo de la pestaña), el kith recién revelado
    /// que se resalta al llegar y la valoración que pide abrir el aviso "¿Qué tal el café?".
    var porValorar = 0
    var kithNuevo: String?
    var valorarPendiente: String?

    /// Quedada de un recordatorio tocado antes de terminar de entrar: se abre al llegar a las pestañas.
    @ObservationIgnored private var avisoPendiente: String?

    /// Tocar el recordatorio de la quedada la abre en Quedadas.
    func abrirQuedada(_ id: String) {
        guard paso == .listo, token != nil else { avisoPendiente = id; return }
        avisoPendiente = nil
        selectedTab = .quedadas
        quedadaAbierta = id
    }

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
        static let serverBuild = "kith.serverURL.build"
        static let paso = "kith.paso"
        static let token = "kith.token"
        static let simularEvento = "kith.simularEnEvento"
    }

    init() {
        let d = UserDefaults.standard
        // La URL elegida a mano solo vale para el build con el que se eligió.
        // Sin marca de build es de una versión anterior (la guardaba siempre): se respeta y se marca con este build,
        // para que un iPhone ya apuntado a la IP del Mac no la pierda al actualizar.
        let build = d.string(forKey: Keys.serverBuild)
        if let guardada = d.string(forKey: Keys.server), guardada != Self.defaultServerURL,
           build == nil || build == Self.defaultServerURL {
            serverURL = guardada
            if build == nil { d.set(Self.defaultServerURL, forKey: Keys.serverBuild) }
        } else {
            d.removeObject(forKey: Keys.serverBuild)
            d.removeObject(forKey: Keys.server)
            serverURL = Self.defaultServerURL
        }
        let guardado = d.string(forKey: Keys.paso) ?? ""
        // "perfil" y "entrevista" eran los pasos del alta con chat: ahora todo es "alta".
        paso = Paso(rawValue: guardado) ?? (["perfil", "entrevista"].contains(guardado) ? .alta : .bienvenida)
        token = Keychain.read(Keys.token)
        #if DEBUG
        // Pruebas de interfaz: una sesión solo en memoria (no toca el Llavero), p. ej. para ver las pestañas sin servidor.
        if let prueba = d.string(forKey: "kithTokenPrueba"), !prueba.isEmpty { token = prueba }
        #endif
        simularEnEvento = d.object(forKey: Keys.simularEvento) as? Bool ?? Self.esSimulador
        escucharAvisoValorar()
        escucharSesionCaducada()
    }

    /// Con un servidor de demo, «Estoy en el sitio» viene activado la primera vez: el evento funciona en los dos
    /// iPhone sin pasar por Yo. Si alguien lo ha tocado ya, se respeta lo que eligió.
    private func activarEventoDeDemo() {
        guard atajosDemo, UserDefaults.standard.object(forKey: Keys.simularEvento) == nil else { return }
        simularEnEvento = true
    }

    /// Cualquier 401 con sesión, venga de donde venga (no todas las llamadas pasan por `intentar`).
    private func escucharSesionCaducada() {
        NotificationCenter.default.addObserver(forName: .kithSesionCaducada, object: nil, queue: .main) { [weak self] aviso in
            let rechazado = aviso.userInfo?["token"] as? String
            MainActor.assumeIsolated {
                guard let self, rechazado == self.token else { return }
                self.sesionCaducada()
            }
        }
    }

    /// Se suma cada vez que el servidor vuelve tras un corte: cada pestaña recarga sus datos con su `.task(id:)`,
    /// sin perder la navegación ni lo que haya abierto encima (el encuentro, por ejemplo).
    var recargas = 0
    /// Se suma al cambiar de persona (atajos de demo): las pestañas se montan de cero.
    var generacionSesion = 0
    @ObservationIgnored private var ultimaSonda: Date?
    /// Llamadas en segundo plano seguidas sin respuesta. Una sola (un sondeo de 2 s con mala cobertura) no saca ningún aviso.
    @ObservationIgnored private(set) var fallosSilenciosos = 0
    /// Sondas de `/api/salud` fallidas seguidas tras esos fallos: con dos, sale la franja.
    @ObservationIgnored private var sondasFallidas = 0

    private var baseURL: URL {
        URL(string: serverURL) ?? URL(string: Self.defaultServerURL) ?? URL(fileURLWithPath: "/")
    }

    /// Siempre el servidor real: no hay datos de ejemplo en la app.
    var service: any KithService { servicio(reintentos: 0) }

    private func servicio(reintentos: Int) -> APIClient {
        APIClient(baseURL: baseURL, token: token, session: sesionHTTP, reintentos: reintentos,
                  cache: token.map(CacheOffline.init(token:)))
    }

    /// Hay algo guardado de esta sesión para enseñar sin red.
    var hayGuardado: Bool { token.map { CacheOffline(token: $0).tieneDatos } ?? false }
    /// Solo las pruebas la cambian (para simular las respuestas del servidor).
    @ObservationIgnored var sesionHTTP: URLSession = .shared

    /// Arranque en frío: comprueba el servidor y pone el paso de acuerdo con la sesión guardada en el Llavero.
    /// El paso vive en UserDefaults (se borra al desinstalar) y el token en el Llavero (no): se cuadran aquí.
    func arrancar() async {
        // Un token `demo-…` es de cuando la app tenía servidor falso: no vale en el servidor real.
        if token?.hasPrefix("demo-") == true { cerrarSesion(enServidor: false) }
        // Sin token no hay pestañas que enseñar.
        if token == nil, paso == .listo { paso = .bienvenida }
        if let salud = try? await APIClient(baseURL: baseURL, token: nil, session: sesionHTTP, timeout: 3).salud() {
            servidorDemo = salud.demo; atajosDemo = salud.atajos ?? salud.demo; activarEventoDeDemo()
            servidorRespondio()
        } else {
            sinServidor = true
        }
        if !sinServidor { await restaurarSesion() }
    }

    /// Con token y sin usuario cargado: pide `/api/yo` y, si vienes de reinstalar, te devuelve a donde estabas.
    /// Un 401 borra el token (ver `sesionCaducada`).
    private func restaurarSesion() async {
        guard token != nil, usuario == nil else { return }
        guard let u = await intentar(silencioso: true, { try await $0.yo() }) else { return }
        usuario = u
        if paso == .bienvenida { paso = u.busca.isEmpty ? .alta : .listo }
    }

    /// - Parameter persistir: `false` para una sesión de paso ("Ver como"): no se escribe en el Llavero,
    ///   así que al volver a abrir la app sigues siendo tú.
    func guardarSesion(_ sesion: Sesion, persistir: Bool = true) {
        if persistir, cambiaDePersona(sesion) { Task { await Recordatorios.shared.olvidarTodo() } }
        if usuario?.id != sesion.usuario.id {
            RedGuardada.borrar()
            limpiarEspera()
        }
        token = sesion.token
        if persistir { Keychain.save(sesion.token, for: Keys.token) }
        usuario = sesion.usuario
        servidorRespondio()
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
        guard let salud = try? await APIClient(baseURL: baseURL, token: nil, session: sesionHTTP, timeout: forzar ? 3 : 2).salud() else { return false }
        servidorDemo = salud.demo; atajosDemo = salud.atajos ?? salud.demo; activarEventoDeDemo()
        servidorRespondio(recargar: recargar)
        await restaurarSesion()
        return true
    }

    /// Tras fallos en segundo plano (sondeos), prueba `/api/salud`: si falla dos veces seguidas, sale la franja.
    /// La llama el vigilante de `RootView` cada pocos segundos; sin fallos no hace nada.
    func comprobarTrasFallos() async {
        guard !sinServidor, fallosSilenciosos > 0 else { return }
        if (try? await APIClient(baseURL: baseURL, token: nil, session: sesionHTTP, timeout: 4).salud()) != nil {
            // Responde: el fallo fue de un momento.
            fallosSilenciosos = 0; sondasFallidas = 0
            return
        }
        sondasFallidas += 1
        if sondasFallidas >= 2 { sinServidor = true }
    }

    /// El servidor ha respondido: fuera avisos y, si venía de un corte, las pestañas recargan sus datos.
    func servidorRespondio(recargar: Bool = true) {
        fallosSilenciosos = 0
        sondasFallidas = 0
        // Solo se escriben si cambian: cada escritura en un @Observable redibuja a quien lo mira (sondeos cada 2 s).
        if !servidorVisto { servidorVisto = true }
        if usandoGuardado { usandoGuardado = false }
        if sinServidor {
            sinServidor = false
            // Con un encuentro o un evento abiertos no se recarga: cada pantalla vuelve a pedir lo suyo en su sondeo.
            if recargar, pantallaEncendida == 0 { recargas += 1 }
        }
    }

    /// Cierra la sesión en este iPhone y, con `enServidor`, también en el servidor (el token deja de valer).
    /// Se quitan los recordatorios de las quedadas de esta cuenta y se borra lo guardado (caché sin red, Tus kith):
    /// no queda nada abierto para quien entre después en este iPhone.
    func cerrarSesion(enServidor: Bool = true) {
        if enServidor, let viejo = token {
            let cliente = APIClient(baseURL: baseURL, token: viejo, session: sesionHTTP, timeout: 4)
            Task.detached { try? await cliente.salir() }
        }
        Task { await Recordatorios.shared.olvidarTodo() }
        Recordatorios.olvidarTodos()
        olvidarToken()
        CacheOffline.borrarTodo()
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

    private func olvidarToken() {
        limpiarEspera()
        token = nil
        Keychain.delete(Keys.token)
    }

    /// 401 con sesión: en las pestañas, fuera y un solo aviso; antes de entrar, solo se olvida el token.
    private func sesionCaducada() {
        guard token != nil else { return }
        if paso == .listo {
            sesionOriginal = nil
            cerrarSesion(enServidor: false)
            errorMessage = KithError.sesionCaducada.errorDescription
        } else {
            olvidarToken()
            CacheOffline.borrarTodo()
            usuario = nil
        }
    }

    /// Llama al servidor. Los errores se muestran en una alerta (salvo `silencioso`) y devuelve `nil`.
    /// `reintentos`: los GET se repiten si no hay respuesta; los POST solo si la petición no llegó a salir.
    /// Sin respuesta: una llamada del usuario saca la franja al momento; las silenciosas (sondeos) solo
    /// cuentan, y la franja sale si después `/api/salud` falla dos veces (`comprobarTrasFallos`).
    /// Un GET sin red devuelve lo último guardado (`usandoGuardado`) en vez de nada.
    @discardableResult
    func intentar<T: Sendable>(
        reintentos: Int = 1, silencioso: Bool = false,
        _ op: @Sendable (any KithService) async throws -> T
    ) async -> T? {
        ultimoError = nil
        let marca = MarcaCache()
        let cliente = servicio(reintentos: reintentos)
        do {
            let r = try await CacheOffline.$marca.withValue(marca) { try await op(cliente) }
            if marca.usada {
                if !usandoGuardado { usandoGuardado = true }
                sinRespuesta(silencioso: silencioso, avisar: false)
            } else {
                servidorRespondio()
            }
            return r
        } catch KithError.sinRespuesta {
            ultimoError = "No hay conexión con Kith. Revisa la conexión y prueba otra vez."
            sinRespuesta(silencioso: silencioso, avisar: !silencioso)
        } catch KithError.sesionCaducada {
            sesionCaducada()
        } catch is CancellationError {
        } catch {
            // El servidor ha contestado (con un error): está ahí.
            servidorRespondio()
            ultimoError = error.localizedDescription
            if !silencioso { errorMessage = ultimoError }
        }
        return nil
    }

    private func sinRespuesta(silencioso: Bool, avisar: Bool) {
        if silencioso {
            fallosSilenciosos += 1
        } else if !sinServidor {
            sinServidor = true
        }
        if avisar { errorMessage = "No hay conexión con Kith. Revisa la conexión y prueba otra vez." }
    }

    // MARK: - Pantalla encendida

    @ObservationIgnored private var pantallaEncendida = 0

    /// Mientras haya alguna pantalla de encuentro o evento abierta, el iPhone no se bloquea solo.
    func mantenerPantalla(_ encendida: Bool) {
        pantallaEncendida = max(0, pantallaEncendida + (encendida ? 1 : -1))
        UIApplication.shared.isIdleTimerDisabled = pantallaEncendida > 0
    }
}
