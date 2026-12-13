import Foundation

/// Cliente HTTP del contrato `shared/api.md`.
nonisolated struct APIClient: KithService {
    let baseURL: URL
    let token: String?
    var session: URLSession = .shared
    var timeout: TimeInterval = 8
    /// Lo que puede esperar al motor (Nova + Claude): el servidor corta a los 45 s (`MOTOR_TIMEOUT_MS`) y responde
    /// con el motor de reserva, así que el cliente espera algo más para no dar por caído un servidor que trabaja.
    static let timeoutMotor: TimeInterval = 50
    /// Reintentos si no hay respuesta. Los GET se repiten siempre; los POST y PUT solo si la petición
    /// no llegó a salir (sin red, host que no resuelve o no acepta conexión): así nunca se duplica un alta o un sí.
    var reintentos = 0
    /// Lo último de cada GET, para enseñarlo si el servidor no responde (ver `CacheOffline`).
    var cache: CacheOffline?

    struct Empty: Codable {}

    /// Errores de red en los que la petición no llegó al servidor: repetirla no duplica nada.
    private static let nuncaSalio: Set<URLError.Code> = [
        .notConnectedToInternet, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed, .internationalRoamingOff, .dataNotAllowed,
    ]
    /// La pasarela (Cloudflare, proxy) responde por un servidor caído: para la app es "sin respuesta".
    private static let pasarelaCaida: Set<Int> = [502, 503, 504, 520, 521, 522, 523, 524, 530]

    private func request<Body: Encodable, Out: Decodable>(
        _ method: String, _ path: String, body: Body?, as: Out.Type
    ) async throws -> Out {
        guard let url = URL(string: path, relativeTo: baseURL) else { throw KithError.urlInvalida }
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try KithJSON.encoder().encode(body)
        }
        let esGET = method == "GET"
        let guardable = esGET && cache != nil && CacheOffline.guardable(path)
        /// Sin servidor: lo último guardado de este GET (marcado) o `.sinRespuesta`.
        func sinRespuesta() throws -> Out {
            if guardable, let datos = cache?.leer(path), let out = try? KithJSON.decoder().decode(Out.self, from: datos) {
                CacheOffline.marca?.usar()
                return out
            }
            throw KithError.sinRespuesta
        }
        var intento = 0
        let data: Data
        let response: URLResponse
        while true {
            do {
                (data, response) = try await session.data(for: req)
                break
            } catch {
                // Una vista que se va cancela su tarea: no es que el servidor no responda.
                if Task.isCancelled || (error as? URLError)?.code == .cancelled { throw CancellationError() }
                let seguro = esGET || ((error as? URLError).map { Self.nuncaSalio.contains($0.code) } ?? false)
                if seguro, intento < reintentos {
                    intento += 1
                    try await Task.sleep(for: .milliseconds(600))
                    continue
                }
                return try sinRespuesta()
            }
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            if Self.pasarelaCaida.contains(status) { return try sinRespuesta() }
            if status == 401, let token, !path.hasPrefix("/api/alta"), !path.hasPrefix("/api/demo/entrar") {
                // Lo oye AppModel aunque quien llama no pase por `intentar`: así un 401 siempre cierra la sesión.
                NotificationCenter.default.post(name: .kithSesionCaducada, object: nil, userInfo: ["token": token])
                throw KithError.sesionCaducada
            }
            if let err = try? KithJSON.decoder().decode(ErrorServidor.self, from: data) {
                throw KithError.servidor(err.error)
            }
            // Un 5xx sin nuestro JSON de error lo da algo que no es Kith (proxy o portal): sin respuesta.
            if status >= 500 { return try sinRespuesta() }
            throw KithError.servidor("Error \(status) del servidor.")
        }
        do {
            let out = try KithJSON.decoder().decode(Out.self, from: data)
            if guardable { cache?.guardar(data, para: path) }
            return out
        } catch {
            // Un 200 con HTML (portal cautivo de la wifi del café) no es el servidor de Kith.
            if !Self.pareceJSON(data) { return try sinRespuesta() }
            throw error
        }
    }

    private static func pareceJSON(_ data: Data) -> Bool {
        guard let primero = data.first(where: { !" \n\r\t".utf8.contains($0) }) else { return false }
        return "{[\"ntf-0123456789".utf8.contains(primero)
    }

    func get<Out: Decodable>(_ path: String, as type: Out.Type = Out.self) async throws -> Out {
        try await request("GET", path, body: Optional<Empty>.none, as: type)
    }

    func post<Body: Encodable, Out: Decodable>(_ path: String, _ body: Body, as type: Out.Type = Out.self) async throws -> Out {
        try await request("POST", path, body: body, as: type)
    }

    func esc(_ id: String) -> String {
        id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
    }

    // MARK: - Endpoints

    func salud() async throws -> Salud { try await get("/api/salud") }

    func alta(appleUser: String, nombre: String, email: String?, novaPerfil: String?, identityToken: String?, comunidad: String?) async throws -> Sesion {
        struct In: Encodable { let appleUser: String; let nombre: String; let email: String?; let novaPerfil: String?; let identityToken: String?; let comunidad: String? }
        return try await post("/api/alta", In(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: novaPerfil, identityToken: identityToken, comunidad: comunidad))
    }

    func perfil(rol: String, ciudad: String, busca: [String], ofrece: [String], regla: String?) async throws -> RespuestaPerfil {
        struct In: Encodable { let rol: String; let ciudad: String; let busca: [String]; let ofrece: [String]; let regla: String?; let eleccion: Bool }
        // La búsqueda en Nova puede tardar: más margen que el resto de llamadas.
        var largo = self
        largo.timeout = max(timeout, 20)
        return try await largo.post("/api/perfil", In(rol: rol, ciudad: ciudad, busca: busca, ofrece: ofrece, regla: regla, eleccion: true))
    }

    func yo() async throws -> Usuario { try await get("/api/yo") }

    func salir() async throws {
        _ = try await post("/api/salir", Empty(), as: OK.self)
    }

    func guardarDisponibilidad(_ franjas: [String]) async throws -> Usuario {
        struct In: Encodable { let disponibilidad: [String] }
        return try await request("PUT", "/api/yo", body: In(disponibilidad: franjas), as: Usuario.self)
    }

    func repaso(texto: String) async throws -> RespuestaRepaso {
        struct In: Encodable { let texto: String }
        // Claude interpreta el repaso: más margen que el resto de llamadas.
        var largo = self
        largo.timeout = max(timeout, 20)
        return try await largo.post("/api/repaso", In(texto: texto))
    }

    func eliminarCuenta() async throws {
        _ = try await request("DELETE", "/api/yo", body: Optional<Empty>.none, as: OK.self)
    }

    func propuestas() async throws -> PropuestasSemana { try await conMotor.get("/api/propuestas?eleccion=1") }
    func elegir(ids: [String]) async throws -> PropuestasSemana {
        struct In: Encodable { let ids: [String] }
        return try await conMotor.post("/api/propuestas/elegir", In(ids: ids))
    }

    /// La misma llamada con el margen del motor.
    private var conMotor: APIClient {
        var largo = self
        largo.timeout = max(timeout, Self.timeoutMotor)
        return largo
    }

    func propuesta(id: String) async throws -> Propuesta { try await get("/api/propuestas/\(esc(id))") }

    func deshacerPasar(propuesta id: String) async throws -> Propuesta {
        struct In: Encodable {}
        return try await post("/api/propuestas/\(esc(id))/deshacer", In())
    }

    func responder(propuesta id: String, acepta: Bool) async throws -> Propuesta {
        struct In: Encodable { let acepta: Bool }
        return try await post("/api/propuestas/\(esc(id))/responder", In(acepta: acepta))
    }

    func quedadas() async throws -> [Quedada] { try await get("/api/quedadas") }

    func quedada(id: String) async throws -> Quedada { try await get("/api/quedadas/\(esc(id))") }

    func proponer(quedada id: String, localId: String, hora: String) async throws -> Quedada {
        struct In: Encodable { let localId: String; let hora: String }
        return try await post("/api/quedadas/\(esc(id))/proponer", In(localId: localId, hora: hora))
    }

    func confirmar(quedada id: String) async throws -> Quedada {
        try await post("/api/quedadas/\(esc(id))/confirmar", Empty())
    }

    /// "No puedo ir": cualquiera de los dos la cancela mientras no estén conectados. El servidor no dice quién.
    func cancelar(quedada id: String) async throws -> Quedada {
        try await post("/api/quedadas/\(esc(id))/cancelar", Empty())
    }

    func llegado(quedada id: String, niToken: String?) async throws -> Quedada {
        struct In: Encodable { let niToken: String? }
        return try await post("/api/quedadas/\(esc(id))/llegado", In(niToken: niToken))
    }

    func compartirZona(lat: Double, lon: Double) async throws {
        struct In: Encodable { let lat: Double; let lon: Double }
        _ = try await post("/api/yo/ubicacion", In(lat: lat, lon: lon), as: OK.self)
    }

    func tap(con otroId: String) async throws -> RespuestaTap {
        struct In: Encodable { let con: String }
        return try await post("/api/tap", In(con: otroId))
    }

    func red() async throws -> [Conexion] { try await get("/api/red") }

    func puedoTap() async throws -> PuedoTap { try await get("/api/tap/puedo") }

    func guardarContacto(linkedin: String?, email: String?) async throws -> Usuario {
        struct Datos: Encodable { let linkedin: String?; let email: String? }
        struct In: Encodable { let contacto: Datos }
        return try await request("PUT", "/api/yo", body: In(contacto: Datos(linkedin: linkedin, email: email)), as: Usuario.self)
    }

    func valorar(conexion id: String, servido: Bool) async throws -> Conexion {
        struct In: Encodable { let servido: Bool }
        return try await post("/api/conexiones/\(esc(id))/valoracion", In(servido: servido))
    }

    func eventoActual() async throws -> Evento? { try await get("/api/eventos/actual", as: Evento?.self) }

    func eventos() async throws -> [Evento] {
        do {
            return try await get("/api/eventos", as: ListaEventos.self).eventos
        } catch KithError.servidor {
            // Servidor viejo sin /api/eventos (404): solo se conoce el evento de ahora.
            return try await eventoActual().map { [$0] } ?? []
        }
    }

    func posibles(evento id: String) async throws -> PosiblesEvento {
        try await conMotor.get("/api/eventos/\(esc(id))/posibles")
    }

    func checkin(evento id: String, posicion: PosicionGPS?) async throws -> Int? {
        struct In: Encodable { let lat: Double?; let lon: Double?; let precision: Double? }
        return try await post("/api/eventos/\(esc(id))/checkin", In(lat: posicion?.lat, lon: posicion?.lon, precision: posicion?.precision),
                              as: RespuestaCheckin.self).asistentes
    }

    func sala(evento id: String) async throws -> Sala { try await conMotor.get("/api/eventos/\(esc(id))/sala") }

    func agitar(evento id: String, en: Date, posicion: PosicionGPS?) async throws -> RespuestaAgitar {
        struct In: Encodable { let en: String; let lat: Double?; let lon: Double?; let precision: Double? }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        // El servidor espera hasta 6 s a que agite el otro y otros 6 s a que exista la propuesta.
        var largo = self
        largo.timeout = max(timeout, 16)
        return try await largo.post("/api/eventos/\(esc(id))/agitar", In(en: iso.string(from: en), lat: posicion?.lat, lon: posicion?.lon, precision: posicion?.precision))
    }

    func agitarCerca(en: Date, posicion: PosicionGPS?) async throws -> RespuestaAgitar {
        struct In: Encodable { let en: String; let lat: Double?; let lon: Double?; let precision: Double? }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var largo = self
        largo.timeout = max(timeout, 16)
        return try await largo.post("/api/agitar", In(en: iso.string(from: en), lat: posicion?.lat, lon: posicion?.lon, precision: posicion?.precision))
    }

    func demoPareja(a: String, b: String, match: Bool) async throws -> ParejaDemo {
        struct In: Encodable { let a: String; let b: String; let match: Bool }
        return try await post("/api/demo/pareja", In(a: a, b: b, match: match))
    }

    func presentaciones() async throws -> [Presentacion] { try await conMotor.get("/api/presentaciones") }

    func presentar(presentacion id: String, conCafe: Bool) async throws -> Presentacion {
        struct In: Encodable { let conCafe: Bool }
        return try await post("/api/presentaciones/\(esc(id))/presentar", In(conCafe: conCafe))
    }

    func responder(presentacion id: String, acepta: Bool) async throws -> Presentacion {
        struct In: Encodable { let acepta: Bool }
        return try await post("/api/presentaciones/\(esc(id))/responder", In(acepta: acepta))
    }

    func pedir(presentacion id: String) async throws -> Presentacion {
        try await post("/api/presentaciones/\(esc(id))/pedir", Empty())
    }

    func bloquear(presentacion id: String) async throws {
        struct In: Encodable { let denuncia: Bool }
        _ = try await post("/api/presentaciones/\(esc(id))/bloquear", In(denuncia: true), as: OK.self)
    }

    func adelantar(conexion id: String?) async throws {
        struct In: Encodable { let conexionId: String? }
        _ = try await post("/api/demo/adelantar", In(conexionId: id), as: OK.self)
    }

    func reiniciarDemoEquipo() async throws {
        _ = try await post("/api/demo/equipo/reiniciar", Empty(), as: OK.self)
    }

    func registro(nombre: String, email: String, comunidad: String?) async throws {
        struct In: Encodable { let nombre: String; let email: String; let comunidad: String? }
        _ = try await post("/api/registro", In(nombre: nombre, email: email, comunidad: comunidad), as: OK.self)
    }

    /// Persona del kit que hace cada papel en la demo. Ana y Bruno son los dos iPhone: solo Carla se "ve como".
    static let personaDemoCarla = "R037"

    func entrarDemo(persona id: String) async throws -> Sesion {
        struct In: Encodable { let personaId: String }
        return try await post("/api/demo/entrar", In(personaId: id))
    }

    func verComo(papel: PapelPresentacion) async throws -> Sesion {
        guard papel == .tePresentan else { throw KithError.servidor("Solo se puede ver como Carla.") }
        struct In: Encodable { let personaId: String }
        return try await post("/api/demo/entrar", In(personaId: Self.personaDemoCarla))
    }
}

extension Notification.Name {
    /// Un 401 con sesión. `userInfo["token"]`: el token rechazado (si ya no es el actual, no se hace nada).
    nonisolated static let kithSesionCaducada = Notification.Name("kith.sesionCaducada")
}
