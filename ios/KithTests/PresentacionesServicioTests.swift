import Foundation
import Testing
@testable import Kith

/// Simula el servidor: guarda lo que pide la app y devuelve lo que diga `respuesta`.
nonisolated final class ServidorFalso: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var peticiones: [(metodo: String, ruta: String, cuerpo: [String: Any], auth: String?)] = []
    nonisolated(unsafe) static var respuesta: (String, String) -> (Int, String) = { _, _ in (200, "{}") }

    static var sesion: URLSession {
        let c = URLSessionConfiguration.ephemeral
        c.protocolClasses = [ServidorFalso.self]
        return URLSession(configuration: c)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let metodo = request.httpMethod ?? "GET"
        let ruta = request.url?.path ?? ""
        var datos = request.httpBody ?? Data()
        if datos.isEmpty, let flujo = request.httpBodyStream {
            flujo.open()
            defer { flujo.close() }
            var buffer = [UInt8](repeating: 0, count: 4096)
            while flujo.hasBytesAvailable {
                let n = flujo.read(&buffer, maxLength: buffer.count)
                if n <= 0 { break }
                datos.append(buffer, count: n)
            }
        }
        let cuerpo = (try? JSONSerialization.jsonObject(with: datos)) as? [String: Any] ?? [:]
        Self.peticiones.append((metodo, ruta, cuerpo, request.value(forHTTPHeaderField: "Authorization")))
        let (estado, json) = Self.respuesta(metodo, ruta)
        let r = HTTPURLResponse(url: request.url!, statusCode: estado, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(json.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}

@MainActor
@Suite(.serialized)
struct PresentacionesServicioTests {
    private func usuarioJSON(_ id: String) -> String {
        """
        { "id": "\(id)", "nombre": "N", "puesto": "P", "empresa": "E", "ciudad": "Madrid", "sector": "s", "nivel": "Senior",
          "busca": [], "ofrece": [], "disponibilidad": [], "comunidades": [], "nova_importado": false }
        """
    }
    private func presentacion(papel: String, estado: String = "sugerida", extra: String = "") -> String {
        """
        { "id": "PR1", "conexion_id": "C1", "papel": "\(papel)", "estado": "\(estado)", "porque": "p", "con_cafe": false\(extra) }
        """
    }

    private func modelo() -> AppModel {
        Keychain.delete("kith.token")
        let app = AppModel()
        app.serverURL = "http://127.0.0.1:9"
        app.sesionHTTP = ServidorFalso.sesion
        ServidorFalso.peticiones = []
        return app
    }
    private func limpiar() {
        UserDefaults.standard.removeObject(forKey: "kith.serverURL")
        Keychain.delete("kith.token")
    }

    @Test func pedirLlamaAlContratoYMarcaPedida() async throws {
        let app = modelo()
        defer { limpiar() }
        app.presentaciones = [try KithJSON.decoder().decode(Presentacion.self, from: Data(presentacion(papel: "recibes").utf8))]
        let respuesta = presentacion(papel: "recibes", extra: ", \"pedida\": true")
        ServidorFalso.respuesta = { _, _ in (200, respuesta) }
        #expect(app.presentaciones[0].pedida == false)
        #expect(await app.pedir("PR1"))
        let p = try #require(ServidorFalso.peticiones.last)
        #expect(p.metodo == "POST" && p.ruta == "/api/presentaciones/PR1/pedir")
        #expect(app.presentaciones.count == 1)
        #expect(app.presentaciones[0].pedida)
    }

    @Test func cargarPresentarYResponderUsanLasRutasDelContrato() async {
        let app = modelo()
        defer { limpiar() }
        let presentada = presentacion(papel: "presentas", estado: "propuesta")
        let aceptada = presentacion(papel: "te_presentan", estado: "aceptada")
        let lista = "[" + presentacion(papel: "presentas") + "]"
        ServidorFalso.respuesta = { _, ruta in
            ruta.hasSuffix("/presentar") ? (200, presentada) : ruta.hasSuffix("/responder") ? (200, aceptada) : (200, lista)
        }
        await app.cargarPresentaciones()
        #expect(app.presentaciones.first?.papel == .presentas)
        #expect(await app.presentar("PR1", conCafe: true))
        #expect(ServidorFalso.peticiones.last?.ruta == "/api/presentaciones/PR1/presentar")
        #expect(ServidorFalso.peticiones.last?.cuerpo["con_cafe"] as? Bool == true)
        #expect(app.presentaciones.first?.estado == .propuesta)
        #expect(await app.responder(presentacion: "PR1", acepta: true))
        #expect(ServidorFalso.peticiones.last?.cuerpo["acepta"] as? Bool == true)
        #expect(app.presentaciones.count == 1)
    }

    @Test func unErrorDelServidorSaleEnLaAlertaYDevuelveFalse() async {
        let app = modelo()
        defer { limpiar() }
        ServidorFalso.respuesta = { _, _ in (409, "{ \"error\": \"Ya no se puede pedir.\" }") }
        #expect(await app.pedir("PR1") == false)
        #expect(app.errorMessage == "Ya no se puede pedir.")
    }

    @Test func adelantarYRegistroConComunidad() async {
        let app = modelo()
        defer { limpiar() }
        ServidorFalso.respuesta = { _, ruta in ruta == "/api/presentaciones" ? (200, "[]") : (200, "{ \"ok\": true }") }
        #expect(await app.adelantar24h())
        #expect(ServidorFalso.peticiones.contains { $0.ruta == "/api/demo/adelantar" })
        do { try await app.registrar(nombre: "Ana", email: "a@b.es", comunidad: "nova") } catch { Issue.record("\(error)") }
        let r = ServidorFalso.peticiones.last
        #expect(r?.ruta == "/api/registro")
        #expect(r?.cuerpo["comunidad"] as? String == "nova")
        #expect(r?.cuerpo["nombre"] as? String == "Ana")
    }

    @Test func verComoCarlaCambiaLaSesionYSeVuelve() async throws {
        let app = modelo()
        defer { limpiar() }
        app.servidorDemo = true
        let ana = try KithJSON.decoder().decode(Sesion.self, from: Data("{ \"token\": \"t-ana\", \"usuario\": \(usuarioJSON("R007")) }".utf8))
        app.guardarSesion(ana)
        let carla = "{ \"token\": \"t-carla\", \"usuario\": \(usuarioJSON("R037")) }"
        let lista = "[" + presentacion(papel: "te_presentan", estado: "propuesta") + "]"
        ServidorFalso.respuesta = { _, ruta in ruta == "/api/demo/entrar" ? (200, carla) : (200, lista) }
        await app.verComo(.tePresentan)
        #expect(ServidorFalso.peticiones.first?.ruta == "/api/demo/entrar")
        #expect(ServidorFalso.peticiones.first?.cuerpo["persona_id"] as? String == "R037")
        #expect(app.papelVisto == .tePresentan)
        #expect(app.usuario?.id == "R037")
        #expect(app.token == "t-carla")
        // Carla vive solo en memoria: si se cierra la app, vuelve la sesión de Ana.
        #expect(Keychain.read("kith.token") == "t-ana")
        // Todas las pestañas se recargan con la sesión nueva y se abre Tus kith.
        #expect(app.recargas == 1)
        #expect(app.selectedTab == .red)
        #expect(app.avisoDemo != nil)
        // Repetirlo no pisa la sesión original.
        await app.verComo(.tePresentan)
        await app.volverAMiPapel()
        #expect(app.papelVisto == nil)
        #expect(app.usuario?.id == "R007")
        #expect(app.token == "t-ana")
    }

    @Test func pedidaLlegaALaVistaYSoloCuentaLoQueTeToca() throws {
        let app = modelo()
        defer { limpiar() }
        let d = KithJSON.decoder()
        let deAna = try d.decode(Presentacion.self, from: Data(presentacion(papel: "presentas", extra: ", \"pedida\": true, \"cita\": \"c\"").utf8))
        let deBruno = try d.decode(Presentacion.self, from: Data(presentacion(papel: "recibes", extra: ", \"pedida\": true").utf8))
        let vistaAna = PresentacionVista(deAna, quien: "Rubén H.")
        #expect(vistaAna.pedida)
        #expect(vistaAna.avisoPedida == "Rubén te lo ha pedido")
        #expect(vistaAna.porque.cita == "c")
        #expect(PresentacionVista(deBruno, quien: "Thomas L.").pedida)
        app.presentaciones = [deAna]
        #expect(app.presentacionesPendientes == 1)
        app.presentaciones = [deBruno]
        #expect(app.presentacionesPendientes == 0, "Bruno ya lo ha pedido: no le queda nada que hacer")
        #expect(app.presentacionesEnEspera, "pero sigue esperando a Ana")
    }

    @Test func bloquearLlamaAlContratoYQuitaLaPresentacion() async throws {
        let app = modelo()
        defer { limpiar() }
        app.presentaciones = [try KithJSON.decoder().decode(Presentacion.self, from: Data(presentacion(papel: "presentas").utf8))]
        ServidorFalso.respuesta = { _, _ in (200, "{ \"ok\": true }") }
        #expect(await app.bloquear(presentacion: "PR1"))
        #expect(ServidorFalso.peticiones.last?.ruta == "/api/presentaciones/PR1/bloquear")
        #expect(ServidorFalso.peticiones.last?.cuerpo["denuncia"] as? Bool == true)
        #expect(app.presentaciones.isEmpty)
    }

    @Test func verComoNoHaceNadaSinServidorDemo() async {
        let app = modelo()
        defer { limpiar() }
        app.servidorDemo = false
        await app.verComo(.tePresentan)
        #expect(ServidorFalso.peticiones.isEmpty)
        #expect(app.papelVisto == nil)
    }
}
