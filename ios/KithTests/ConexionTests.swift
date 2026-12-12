import Foundation
import Testing
@testable import Kith

/// Servidor de mentira solo para estas pruebas (no comparte estado con `ServidorFalso`).
/// `respuesta` devuelve el estado y el cuerpo, o un error de red.
nonisolated final class ServidorConexion: URLProtocol, @unchecked Sendable {
    enum Salida { case http(Int, String), red(URLError.Code) }
    nonisolated(unsafe) static var peticiones: [(metodo: String, ruta: String)] = []
    nonisolated(unsafe) static var respuesta: (String, String) -> Salida = { _, _ in .http(200, "{}") }

    static var sesion: URLSession {
        let c = URLSessionConfiguration.ephemeral
        c.protocolClasses = [ServidorConexion.self]
        return URLSession(configuration: c)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let metodo = request.httpMethod ?? "GET"
        let ruta = request.url?.path ?? ""
        Self.peticiones.append((metodo, ruta))
        switch Self.respuesta(metodo, ruta) {
        case .red(let codigo):
            client?.urlProtocol(self, didFailWithError: URLError(codigo))
        case .http(let estado, let cuerpo):
            let r = HTTPURLResponse(url: request.url!, statusCode: estado, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(cuerpo.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
    }
}

@MainActor
@Suite(.serialized)
struct ConexionTests {
    private static let usuario = """
    { "id": "U1", "nombre": "Ana", "puesto": "", "empresa": "", "ciudad": "Madrid", "busca": ["producto"], "ofrece": ["ios"], "nova_importado": false }
    """

    private func modelo(token: String? = nil) -> AppModel {
        Keychain.delete("kith.token")
        UserDefaults.standard.removeObject(forKey: "kith.paso")
        CacheOffline.borrarTodo()
        let app = AppModel()
        app.serverURL = "http://kith.test"
        app.sesionHTTP = ServidorConexion.sesion
        ServidorConexion.peticiones = []
        ServidorConexion.respuesta = { _, _ in .http(200, "{}") }
        if let token {
            Keychain.save(token, for: "kith.token")
            let otra = AppModel()
            otra.sesionHTTP = ServidorConexion.sesion
            return otra
        }
        return app
    }

    private func limpiar() {
        UserDefaults.standard.removeObject(forKey: "kith.serverURL")
        UserDefaults.standard.removeObject(forKey: "kith.serverURL.build")
        UserDefaults.standard.removeObject(forKey: "kith.paso")
        Keychain.delete("kith.token")
        CacheOffline.borrarTodo()
    }

    @Test func laURLGuardadaDeUnaVersionAnteriorSeRespeta() {
        defer { limpiar() }
        let d = UserDefaults.standard
        d.set("http://192.168.1.20:8787", forKey: "kith.serverURL")
        d.removeObject(forKey: "kith.serverURL.build")
        #expect(AppModel().serverURL == "http://192.168.1.20:8787")
        #expect(d.string(forKey: "kith.serverURL.build") == AppModel.defaultServerURL)
        // De otro build: se olvida.
        d.set("http://otro-build", forKey: "kith.serverURL.build")
        #expect(AppModel().serverURL == AppModel.defaultServerURL)
        #expect(d.string(forKey: "kith.serverURL") == nil)
    }

    @Test func unSondeoPerdidoNoSacaElAviso() async {
        let app = modelo()
        defer { limpiar() }
        ServidorConexion.respuesta = { _, _ in .red(.timedOut) }
        let q: Quedada? = await app.intentar(reintentos: 0, silencioso: true) { try await $0.quedada(id: "Q1") }
        #expect(q == nil)
        #expect(!app.sinServidor)
        #expect(app.errorMessage == nil)
        #expect(app.fallosSilenciosos == 1)
    }

    @Test func dosSondasFallidasSacanElAviso() async {
        let app = modelo()
        defer { limpiar() }
        ServidorConexion.respuesta = { _, _ in .red(.timedOut) }
        _ = await app.intentar(reintentos: 0, silencioso: true) { try await $0.quedadas() }
        await app.comprobarTrasFallos()
        #expect(!app.sinServidor)
        await app.comprobarTrasFallos()
        #expect(app.sinServidor)
    }

    @Test func pasarelaCaidaEsSinRespuesta() async {
        let app = modelo()
        defer { limpiar() }
        ServidorConexion.respuesta = { _, _ in .http(502, "<html>Bad gateway</html>") }
        let q: [Quedada]? = await app.intentar(reintentos: 0) { try await $0.quedadas() }
        #expect(q == nil)
        #expect(app.sinServidor)
        #expect(app.errorMessage?.contains("No hay conexión con Kith") == true)
    }

    @Test func sesionCaducadaCierraLaSesion() async {
        let app = modelo(token: "viejo")
        defer { limpiar() }
        app.paso = .listo
        ServidorConexion.respuesta = { _, _ in .http(401, #"{"error":"Sesión no válida. Vuelve a entrar."}"#) }
        let q: [Quedada]? = await app.intentar { try await $0.quedadas() }
        #expect(q == nil)
        #expect(app.token == nil)
        #expect(app.paso == .bienvenida)
        #expect(Keychain.read("kith.token") == nil)
        #expect(app.errorMessage?.contains("caducado") == true)
        #expect(!app.sinServidor)
    }

    @Test func losGETSeReintentanYLosPOSTNoSiPudieronLlegar() async {
        let app = modelo()
        defer { limpiar() }
        ServidorConexion.respuesta = { _, _ in .red(.timedOut) }
        _ = await app.intentar(reintentos: 1, silencioso: true) { try await $0.quedadas() }
        #expect(ServidorConexion.peticiones.count == 2)
        ServidorConexion.peticiones = []
        _ = await app.intentar(reintentos: 1, silencioso: true) { try await $0.confirmar(quedada: "Q1") }
        #expect(ServidorConexion.peticiones.count == 1, "un timeout en un POST puede haber llegado: no se repite")
        ServidorConexion.peticiones = []
        ServidorConexion.respuesta = { _, _ in .red(.cannotConnectToHost) }
        _ = await app.intentar(reintentos: 1, silencioso: true) { try await $0.confirmar(quedada: "Q1") }
        #expect(ServidorConexion.peticiones.count == 2, "si no llegó a salir, sí se repite")
    }

    @Test func sinRedEnsenaLoUltimoGuardado() async throws {
        let app = modelo(token: "tok-cache")
        defer { limpiar() }
        ServidorConexion.respuesta = { _, ruta in ruta == "/api/yo" ? .http(200, Self.usuario) : .http(404, #"{"error":"no"}"#) }
        let u1 = await app.intentar { try await $0.yo() }
        #expect(u1?.nombre == "Ana")
        #expect(app.hayGuardado)
        ServidorConexion.respuesta = { _, _ in .red(.notConnectedToInternet) }
        let u2 = await app.intentar(reintentos: 0) { try await $0.yo() }
        #expect(u2?.nombre == "Ana")
        #expect(app.usandoGuardado)
        #expect(app.sinServidor)
        #expect(app.errorMessage == nil, "con datos guardados no salta la alerta, solo la franja")
    }

    @Test func reinstalarConSesionVuelveALasPestanas() async {
        let app = modelo(token: "tok-reinstalar")
        defer { limpiar() }
        #expect(app.paso == .bienvenida)
        ServidorConexion.respuesta = { _, ruta in
            ruta == "/api/salud" ? .http(200, #"{"ok":true,"demo":false}"#) : .http(200, Self.usuario)
        }
        await app.arrancar()
        #expect(app.usuario?.id == "U1")
        #expect(app.paso == .listo)
    }

    @Test func tokenInvalidoAlArrancarSeOlvida() async {
        let app = modelo(token: "tok-malo")
        defer { limpiar() }
        ServidorConexion.respuesta = { _, ruta in
            ruta == "/api/salud" ? .http(200, #"{"ok":true,"demo":false}"#) : .http(401, #"{"error":"Sesión no válida. Vuelve a entrar."}"#)
        }
        await app.arrancar()
        #expect(app.token == nil)
        #expect(app.paso == .bienvenida)
        #expect(app.errorMessage == nil)
    }

    @Test func listoSinTokenVuelveALaBienvenida() async {
        let app = modelo()
        defer { limpiar() }
        UserDefaults.standard.set("listo", forKey: "kith.paso")
        let otra = AppModel()
        otra.sesionHTTP = ServidorConexion.sesion
        ServidorConexion.respuesta = { _, _ in .http(200, #"{"ok":true,"demo":false}"#) }
        await otra.arrancar()
        #expect(otra.paso == .bienvenida)
    }
}
