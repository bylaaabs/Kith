import Foundation

/// Datos de muestra para la galería de pantallas: un `AppModel` aparte cuyo `URLSession` no sale a la red,
/// sino que contesta con `MuestrasDatos`. Así cada pantalla real se abre igual que en la app, sin servidor.
nonisolated enum MuestrasKith {
    /// Cómo contesta el servidor de muestras: con datos, vacío, sin red, con error o sin terminar de cargar.
    enum Modo: String, Sendable { case datos, vacio, sinRed, error, cargando }

    static let tokenGaleria = "galeria-muestras"

    /// Un modelo de la app solo para la galería. No toca el Llavero ni la sesión real.
    @MainActor static func app(_ modo: Modo = .datos) -> AppModel {
        let app = AppModel()
        Recordatorios.enGaleria = true  // Hasta `restaurarAppReal`: ni avisos ni Live Activity con datos de muestra.
        app.sesionHTTP = ServidorMuestras.sesion(modo)
        let u = usuario
        // Primero el usuario: `guardarSesion` con la misma persona no borra lo guardado de la cuenta real.
        app.usuario = u
        // Un token por modo: lo que guarda la caché sin red de un modo («Vacío») no sale en otro («Sin red»).
        app.guardarSesion(Sesion(token: modo == .datos ? tokenGaleria : "\(tokenGaleria)-\(modo.rawValue)", usuario: u), persistir: false)
        app.presentaciones = []
        return app
    }

    static func decodificar<T: Decodable>(_ json: String, as: T.Type = T.self) -> T? {
        try? KithJSON.decoder().decode(T.self, from: Data(conFechas(json).utf8))
    }

    static var usuario: Usuario {
        decodificar(MuestrasDatos.yo)
            ?? Usuario(id: "Umuestra", nombre: "Marina", puesto: "Fundadora", empresa: "", ciudad: "Madrid",
                       busca: [], ofrece: [], novaImportado: false)
    }

    static var semana: PropuestasSemana? { decodificar(MuestrasDatos.propuestas) }
    static var semanaEleccion: PropuestasSemana? { decodificar(MuestrasDatos.propuestasEleccion) }
    static var propuestas: [Propuesta] { semana?.propuestas ?? [] }
    static var candidatas: [Propuesta] { semanaEleccion?.eleccion?.candidatas ?? [] }
    static var propuestaPendiente: Propuesta? { propuestas.first { $0.estado == .pendiente } ?? propuestas.first }
    static var propuestaMatch: Propuesta? { propuestas.first { $0.estado == .match } ?? propuestas.first }
    static var quedadas: [Quedada] { decodificar(MuestrasDatos.quedadas) ?? [] }
    static var quedadaConfirmada: Quedada? { quedadas.first { $0.estado == .confirmada } }
    static var quedadaPropuesta: Quedada? { quedadas.first { $0.estado == .propuesta } }
    static var conexiones: [Conexion] { decodificar(MuestrasDatos.red) ?? [] }
    static var eventos: [Evento] { decodificar(MuestrasDatos.eventos, as: ListaEventos.self)?.eventos ?? [] }
    static var eventoEnCurso: Evento? { eventos.first { $0.enCurso } }
    static var eventoProximo: Evento? { eventos.first { $0.esProximo } }

    /// `@@D+1T17:00:00.000Z@@` → la fecha de dentro de un día a esa hora (UTC).
    static func conFechas(_ json: String) -> String {
        guard json.contains("@@D") else { return json }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let hoy = Date.now
        return json.replacing(/@@D([+-]\d+)T([0-9:.]+)Z@@/) { m in
            let fecha = cal.date(byAdding: .day, value: Int(m.output.1) ?? 0, to: hoy) ?? hoy
            let c = cal.dateComponents([.year, .month, .day], from: fecha)
            return String(format: "%04d-%02d-%02dT", c.year ?? 2026, c.month ?? 1, c.day ?? 1) + "\(m.output.2)Z"
        }
    }

    /// Qué contesta cada ruta. `nil`: 404.
    static func respuesta(metodo: String, ruta: String, modo: Modo) -> (Int, String)? {
        if modo == .error, ruta != "/api/salud" { return (500, #"{"error":"Algo ha fallado en el servidor (muestra)."}"#) }
        let vacio = modo == .vacio
        let partes = ruta.split(separator: "/").map(String.init)  // ["api", "quedadas", "Q…", "confirmar"]
        func json(_ s: String) -> (Int, String) { (200, s) }
        switch (metodo, partes.dropFirst().first ?? "") {
        case (_, "salud"): return json(MuestrasDatos.salud)
        case ("GET", "yo"), ("PUT", "yo"): return json(MuestrasDatos.yo)
        case ("DELETE", "yo"), (_, "salir"), (_, "registro"): return json(#"{"ok":true}"#)
        case (_, "perfil"): return json(MuestrasDatos.perfil)
        case (_, "repaso"): return json(#"{"accion":"sigue","usuario":"# + MuestrasDatos.yo + "}")
        case (_, "propuestas"):
            if partes.count == 2 || partes.last == "elegir" {
                return json(vacio ? #"{"semana":"2026-W50","propuestas":[],"nadie_encaja":true}"# : MuestrasDatos.propuestas)
            }
            if partes.last == "traza" { return json(MuestrasDatos.traza) }
            return objeto(id: partes[2], en: [MuestrasDatos.propuestas, MuestrasDatos.propuestasEleccion], clave: "propuestas")
        case (_, "quedadas"):
            if partes.count == 2 { return json(vacio ? "[]" : MuestrasDatos.quedadas) }
            if partes.last == "charla" { return json(MuestrasDatos.charla) }
            return objeto(id: partes[2], en: [MuestrasDatos.quedadas], clave: nil)
        case (_, "red"): return json(vacio ? "[]" : MuestrasDatos.red)
        case ("GET", "tap"): return json(MuestrasDatos.puedoTap)
        case (_, "tap"): return json(MuestrasDatos.tap)
        case (_, "conexiones"):
            if partes.last == "gracias" { return json(MuestrasDatos.graciasEnviada) }
            return objeto(id: partes[2], en: [MuestrasDatos.red], clave: nil)
        case (_, "gracias"):
            if partes.count == 2 { return json(vacio ? #"{"recibidas":[],"enviadas":[]}"# : MuestrasDatos.gracias) }
            return json(MuestrasDatos.graciasEnviada)
        case (_, "eventos"):
            if partes.count == 2 { return json(vacio ? #"{"eventos":[]}"# : MuestrasDatos.eventos) }
            if partes.last == "actual" { return json("null") }
            switch partes.last {
            case "posibles": return json(MuestrasDatos.posiblesProximo)
            case "sala": return json(MuestrasDatos.sala)
            case "checkin": return json(#"{"ok":true,"asistentes":41}"#)
            case "agitar": return json("{}")
            default: return nil
            }
        case (_, "presentaciones"): return json("[]")
        default: return json(#"{"ok":true}"#)
        }
    }

    /// Busca un objeto por id en una lista JSON (o en la lista `clave` de un objeto).
    private static func objeto(id: String, en fuentes: [String], clave: String?) -> (Int, String)? {
        for fuente in fuentes {
            guard let raiz = try? JSONSerialization.jsonObject(with: Data(fuente.utf8)) else { continue }
            var listas: [[[String: Any]]] = []
            if let l = raiz as? [[String: Any]] { listas.append(l) }
            if let o = raiz as? [String: Any] {
                if let clave, let l = o[clave] as? [[String: Any]] { listas.append(l) }
                if let e = o["eleccion"] as? [String: Any], let l = e["candidatas"] as? [[String: Any]] { listas.append(l) }
            }
            for l in listas {
                if let o = l.first(where: { $0["id"] as? String == id }),
                   let datos = try? JSONSerialization.data(withJSONObject: o), let s = String(data: datos, encoding: .utf8) {
                    return (200, s)
                }
            }
        }
        return (404, #"{"error":"No existe en las muestras."}"#)
    }
}

/// `URLProtocol` que contesta con las muestras. El modo va en una cabecera de la sesión.
nonisolated final class ServidorMuestras: URLProtocol, @unchecked Sendable {
    static let cabecera = "X-Kith-Muestras"

    static func sesion(_ modo: MuestrasKith.Modo) -> URLSession {
        let c = URLSessionConfiguration.ephemeral
        c.protocolClasses = [ServidorMuestras.self]
        c.httpAdditionalHeaders = [cabecera: modo.rawValue]
        return URLSession(configuration: c)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let modo = request.value(forHTTPHeaderField: Self.cabecera).flatMap(MuestrasKith.Modo.init) ?? .datos
        let ruta = request.url?.path ?? ""
        switch modo {
        case .sinRed:
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        case .cargando where ruta != "/api/salud":
            // Nunca contesta: la pantalla se queda en su estado de carga.
            return
        default: break
        }
        guard let url = request.url else { return }
        let (estado, cuerpo) = MuestrasKith.respuesta(metodo: request.httpMethod ?? "GET", ruta: ruta, modo: modo)
            ?? (404, #"{"error":"No existe en las muestras."}"#)
        let datos = Data(MuestrasKith.conFechas(cuerpo).utf8)
        let r = HTTPURLResponse(url: url, statusCode: estado, httpVersion: nil, headerFields: ["Content-Type": "application/json"])
        // Un poco de espera, para que se vean las transiciones de carga como con red.
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) { [self] in
            if let r { client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed) }
            client?.urlProtocol(self, didLoad: datos)
            client?.urlProtocolDidFinishLoading(self)
        }
    }
}
