import Foundation
import Testing
@testable import Kith

/// Servidor que contesta siempre lo mismo (propio de estas pruebas, sin estado compartido con otras).
nonisolated final class ServidorYo: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var estado = 200
    nonisolated(unsafe) static var json = "{}"
    nonisolated(unsafe) static var rutas: [String] = []

    static var sesion: URLSession {
        let c = URLSessionConfiguration.ephemeral
        c.protocolClasses = [ServidorYo.self]
        return URLSession(configuration: c)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        Self.rutas.append("\(request.httpMethod ?? "GET") \(request.url?.path ?? "")")
        let r = HTTPURLResponse(url: request.url!, statusCode: Self.estado, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(Self.json.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}

@MainActor
@Suite(.serialized)
struct YoTests {
    private let usuario = """
    { "id": "Uab12", "nombre": "Marina", "puesto": "", "empresa": "", "ciudad": "Madrid", "busca": ["Cofundador técnico"], "ofrece": ["Ventas"], "nova_importado": false }
    """

    private func modelo() throws -> AppModel {
        Keychain.delete("kith.token")
        let app = AppModel()
        app.serverURL = "http://127.0.0.1:9"
        app.sesionHTTP = ServidorYo.sesion
        ServidorYo.rutas = []
        let u = try KithJSON.decoder().decode(Usuario.self, from: Data(usuario.utf8))
        app.guardarSesion(Sesion(token: "t-1", usuario: u))
        app.paso = .listo
        app.quedadaAbierta = "Q1"
        return app
    }

    private func limpiar() {
        UserDefaults.standard.removeObject(forKey: "kith.serverURL")
        UserDefaults.standard.removeObject(forKey: "kith.paso")
        Keychain.delete("kith.token")
    }

    @Test func repasoDecodificaLaAccion() throws {
        let sigue = try KithJSON.decoder().decode(RespuestaRepaso.self, from: Data(usuario.dropLast().appending(#", "repaso": { "accion": "sigue" } }"#).utf8))
        #expect(sigue.accion == .sigue)
        #expect(sigue.usuario.busca == ["Cofundador técnico"])
        let viejo = try KithJSON.decoder().decode(RespuestaRepaso.self, from: Data(usuario.utf8))
        #expect(viejo.accion == .anade)
    }

    @Test func un401CierraLaSesionUnaSolaVez() async throws {
        let app = try modelo()
        defer { limpiar() }
        ServidorYo.estado = 401
        ServidorYo.json = #"{ "error": "Sesión no válida. Vuelve a entrar." }"#
        let u: Usuario? = await app.intentar(silencioso: true) { try await $0.yo() }
        #expect(u == nil)
        #expect(app.token == nil)
        #expect(app.usuario == nil)
        #expect(app.paso == .bienvenida)
        #expect(app.quedadaAbierta == nil)
        #expect(app.errorMessage == "Tu sesión ha caducado. Vuelve a entrar.")
    }

    @Test func cerrarSesionAvisaAlServidorYLimpiaLaQuedada() async throws {
        let app = try modelo()
        defer { limpiar() }
        ServidorYo.estado = 200
        ServidorYo.json = #"{ "ok": true }"#
        app.cerrarSesion()
        #expect(app.token == nil)
        #expect(app.quedadaAbierta == nil)
        #expect(app.cambiarQuedada == false)
        try await Task.sleep(for: .milliseconds(300))
        #expect(ServidorYo.rutas.contains("POST /api/salir"))
    }

    @Test func eliminarCuentaLlamaADeleteYCierraSesion() async throws {
        let app = try modelo()
        defer { limpiar() }
        ServidorYo.estado = 200
        ServidorYo.json = #"{ "ok": true }"#
        #expect(await app.eliminarCuenta())
        #expect(ServidorYo.rutas.contains("DELETE /api/yo"))
        #expect(!ServidorYo.rutas.contains("POST /api/salir"))
        #expect(app.token == nil)
    }
}
