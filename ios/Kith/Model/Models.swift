import Foundation

// Tipos de `shared/api.md` (v1). Nombres del dominio en español, como el contrato.
// Las claves JSON van en snake_case y se convierten con `KithJSON`.

nonisolated enum KithJSON {
    static func decoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }

    static func encoder() -> JSONEncoder {
        let e = JSONEncoder()
        e.keyEncodingStrategy = .convertToSnakeCase
        return e
    }
}

nonisolated struct Ficha: Codable, Hashable, Sendable {
    var rol: String
    var nivel: String
    var ciudad: String
    var sector: String
    var distanciaKm: Double?
    /// v1.3: nombre visible de la primera comunidad en común.
    var comunidad: String? = nil
    /// v1.5: solo en el café directo de una presentación (no es a ciegas): nombre y foto, sin puesto.
    var nombre: String? = nil
    var fotoUrl: String? = nil
}

nonisolated struct Cita: Codable, Hashable, Sendable {
    var campo: String
    var texto: String
    /// El servidor comprobó que el texto está literal en el perfil (dataset de Nova o Nova Recruiter).
    var verificada: Bool? = nil
    /// true = frase de la otra persona.
    var delOtro: Bool? = nil
}

nonisolated enum EstadoPropuesta: String, Codable, Sendable {
    case pendiente, aceptada, pasada, match, caducada
}

nonisolated struct Propuesta: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var otro: Ficha
    var porqueParaTi: String
    var porqueParaElOtro: String
    var pregunta: String
    var citas: [Cita]
    /// De dónde viene la otra persona: "nova" (red de Nova Recruiter), "dataset" o "kith". Solo el origen.
    var origen: String? = nil
    var estado: EstadoPropuesta
    var quedadaId: String?
    var semana: String
    /// 0-100: cuánto te aporta esta persona y cuánto le aportas tú (opcionales en el contrato).
    var encajeParaTi: Int? = nil
    var encajeParaElOtro: Int? = nil
    /// 2-3 etiquetas cortas: lo que te aporta y lo que le aportas.
    var teAporta: [String]? = nil
    var leAportas: [String]? = nil
    /// v1.3: comunidad de la que sale la propuesta (opcional: un servidor viejo no la manda).
    var comunidad: String? = nil
    /// Solicitud: la otra persona ya ha dicho que sí y tú aún no (Home abre este sobre y lo dice).
    var teLoPide: Bool? = nil
}

extension Propuesta {
    /// Encaje mutuo: media armónica de los dos lados (baja si solo gana uno), como el motor.
    var encajeMutuo: Int? {
        guard let a = encajeParaTi, let b = encajeParaElOtro else { return nil }
        guard a + b > 0 else { return 0 }
        return Int((2 * Double(a) * Double(b) / Double(a + b)).rounded())
    }
}

nonisolated struct Local: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var nombre: String
    var barrio: String
    /// Minutos andando desde ti y desde la otra persona. `nil` si el servidor no sabe por dónde anda (sin zona): no se inventan.
    var minutosA: Int?
    var minutosB: Int?
    var patrocinado: Bool
    var oferta: String?
    var fotoUrl: String?
    var lat: Double
    var lon: Double
}

nonisolated extension Local {
    /// "8 min para los dos", "5 min desde ti" o `nil` si no hay minutos de verdad.
    var textoMinutos: String? {
        switch (minutosA, minutosB) {
        case let (a?, b?): "\(max(a, b)) min para los dos"
        case let (a?, nil): "\(a) min desde ti"
        default: nil
        }
    }
}

nonisolated enum EstadoQuedada: String, Codable, Sendable {
    case eligiendo, propuesta, confirmada, llegado, conectados, cancelada
}

nonisolated struct Quedada: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var propuestaId: String
    var otro: Ficha
    var locales: [Local]
    var local: Local?
    var hora: String?
    var propuestaPorMi: Bool?
    var estado: EstadoQuedada
    var yoLlegado: Bool
    var otroLlegado: Bool
    var otroNiToken: String?
    /// El otro ya ha hecho tap y espera el tuyo (ventana de 30 s del servidor).
    var otroTap: Bool? = nil
    var pregunta: String
    /// v1.2: "kith" (la propone el sistema al hacer match), "yo" u "otro".
    var propuestaPor: String? = nil
    /// v1.2: solo si la propone Kith; hacen falta los dos para confirmarla.
    var yoAcepto: Bool? = nil
    var otroAcepto: Bool? = nil
    /// v1.3: `false` en las quedadas directas que nacen de una presentación (sin pantalla a ciegas).
    var aCiegas: Bool? = nil
    /// Solo en las quedadas directas (`aCiegas == false`): con quién quedas, sin puesto ni empresa hasta el café.
    var otra: PersonaRevelada? = nil
    /// v1.5: horas que se pueden proponer (franjas de los dos, 14 días, en orden). Solo mientras se puede cambiar.
    var huecos: [HuecoQuedada]? = nil
    /// v1.5: confirmada y la hora pasó hace más de 3 h sin veros.
    var pasada: Bool? = nil

    var esACiegas: Bool { aCiegas != false }
    /// v1.5: la otra persona no lleva Kith en un iPhone (persona del kit). No se la busca: se pasa a cara a cara.
    var otroSinMovil: Bool? = nil
    var sinSuMovil: Bool { otroSinMovil == true }
    var propuestaPorKith: Bool { propuestaPor == "kith" }

    /// Con quién es el café: el nombre de pila en un café directo (ya os conocéis por la presentación) y,
    /// a ciegas, el perfil neutro. Nunca vacío.
    var conQuien: String {
        if !esACiegas, let nombre = (otro.nombre ?? otra?.nombre)?.split(separator: " ").first, !nombre.isEmpty { return String(nombre) }
        return otro.rol.isEmpty ? "tu kith" : otro.rol
    }
}

/// Una hora que se puede proponer; `comun`: les va bien a los dos.
nonisolated struct HuecoQuedada: Codable, Hashable, Sendable {
    var hora: String
    var comun: Bool
}

nonisolated struct PersonaRevelada: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var nombre: String
    var fotoUrl: String?
    var puesto: String
    var empresa: String
    var ciudad: String
    /// v1.5: solo en `Conexion.otra` (después del tap) y solo si esa persona decidió darlo en Yo.
    var contacto: Contacto? = nil
}

/// v1.5: contacto que cada persona da a sus kith (opcional). `linkedin` llega siempre como URL completa.
nonisolated struct Contacto: Codable, Hashable, Sendable {
    var linkedin: String? = nil
    var email: String? = nil

    var vacio: Bool { (linkedin ?? "").isEmpty && (email ?? "").isEmpty }
    var linkedinURL: URL? { linkedin.flatMap { URL(string: $0) }.flatMap { $0.scheme == "https" ? $0 : nil } }
}

nonisolated enum OrigenConexion: String, Codable, Sendable {
    /// `presentacion`: el café directo que nace de una presentación (v1.3).
    case quedada, evento, encuentro, presentacion

    nonisolated init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: raw) ?? .encuentro
    }

    /// Cómo os conocisteis, para la fila y la ficha.
    var etiqueta: String {
        switch self {
        case .quedada: "Café a ciegas"
        case .evento: "Evento"
        case .encuentro: "En persona"
        case .presentacion: "Presentación"
        }
    }
}

/// v1.5: quién os presentó (solo con origen `presentacion`).
nonisolated struct PersonaBreve: Codable, Hashable, Sendable {
    var id: String
    var nombre: String
}

/// v1.5: si ahora mismo un tap puede conectar (quedada confirmada o check-in en el evento de hoy).
nonisolated struct PuedoTap: Codable, Hashable, Sendable {
    var puede: Bool
    var motivo: String? = nil
}

nonisolated struct Conexion: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var otra: PersonaRevelada
    var donde: String
    var cuando: String
    var pregunta: String?
    var servido: Bool?
    var origen: OrigenConexion
    /// v1.3: comunidad del encuentro (v1.5: la guardada al conectar).
    var comunidad: String? = nil
    /// v1.5: quién os presentó, si el café nació de una presentación.
    var presentadaPor: PersonaBreve? = nil
}

nonisolated struct Usuario: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var nombre: String
    var puesto: String
    var empresa: String
    var ciudad: String
    var fotoUrl: String?
    var busca: [String]
    var ofrece: [String]
    var regla: String?
    var novaImportado: Bool
    /// v1.2: franjas como "lab-manana" o "fin-tarde" (ver `Franjas`).
    var disponibilidad: [String]? = nil
    /// v1.3: comunidades a las que pertenece. Vacío si el servidor no las manda.
    var comunidades: [String] = []
    /// Cuenta entrada con "Entrar con la demo": solo ahí se pintan los sellos de verificación.
    var demo: Bool? = nil
    /// Equipo de la demo (DEMO_EQUIPO en el servidor): puede «Empezar la demo otra vez» desde Yo.
    var demoEquipo: Bool? = nil
    /// v1.5: contacto que das a tus kith (opcional).
    var contacto: Contacto? = nil
}

extension Usuario {
    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        nombre = try c.decode(String.self, forKey: .nombre)
        puesto = try c.decode(String.self, forKey: .puesto)
        empresa = try c.decode(String.self, forKey: .empresa)
        ciudad = try c.decode(String.self, forKey: .ciudad)
        fotoUrl = try c.decodeIfPresent(String.self, forKey: .fotoUrl)
        busca = try c.decode([String].self, forKey: .busca)
        ofrece = try c.decode([String].self, forKey: .ofrece)
        regla = try c.decodeIfPresent(String.self, forKey: .regla)
        novaImportado = try c.decode(Bool.self, forKey: .novaImportado)
        disponibilidad = try c.decodeIfPresent([String].self, forKey: .disponibilidad)
        comunidades = try c.decodeIfPresent([String].self, forKey: .comunidades) ?? []
        demo = try c.decodeIfPresent(Bool.self, forKey: .demo)
        demoEquipo = try c.decodeIfPresent(Bool.self, forKey: .demoEquipo)
        contacto = try c.decodeIfPresent(Contacto.self, forKey: .contacto)
    }
}

// MARK: - Presentaciones de tu red (v1.4)

nonisolated enum PapelPresentacion: String, Codable, Sendable {
    /// Ana: tiene a Carla en su red, quedó con Bruno y decide si se la presenta.
    case presentas
    /// Bruno: a quien le interesa Carla. Solo ve el porqué; a Carla la ve cuando ella acepta.
    case recibes
    /// Carla: la presentada. Ve a Bruno y acepta o pasa.
    case tePresentan = "te_presentan"
}

nonisolated enum EstadoPresentacion: String, Codable, Sendable {
    case sugerida, propuesta, aceptada, rechazada
}

nonisolated struct Presentacion: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var conexionId: String
    var papel: PapelPresentacion
    var estado: EstadoPresentacion
    var porque: String
    /// `presentas` (Ana) ve a Carla; `tePresentan` (Carla) ve a Bruno; `recibes` (Bruno) ve a Carla solo con `estado == .aceptada`.
    var otra: PersonaRevelada? = nil
    var conCafe: Bool
    var quedadaId: String? = nil
    /// v1.4: Bruno ya se lo ha pedido a Ana (tarjeta de Ana y de Bruno).
    var pedida: Bool = false
    /// v1.4: solo en la tarjeta de Carla (`tePresentan`): quién la presenta (Ana), sin puesto ni empresa.
    var presenta: PersonaRevelada? = nil
    /// v1.5: palabras literales de Carla (lo que ofrece). Ana y Carla siempre; Bruno, solo con `aceptada`.
    var cita: String? = nil

    init(id: String, conexionId: String, papel: PapelPresentacion, estado: EstadoPresentacion, porque: String,
         otra: PersonaRevelada? = nil, conCafe: Bool, quedadaId: String? = nil, pedida: Bool = false, presenta: PersonaRevelada? = nil) {
        self.id = id; self.conexionId = conexionId; self.papel = papel; self.estado = estado; self.porque = porque
        self.otra = otra; self.conCafe = conCafe; self.quedadaId = quedadaId; self.pedida = pedida
        self.presenta = presenta
    }

    /// El servidor solo manda `pedida` cuando es true.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        conexionId = try c.decode(String.self, forKey: .conexionId)
        papel = try c.decode(PapelPresentacion.self, forKey: .papel)
        estado = try c.decode(EstadoPresentacion.self, forKey: .estado)
        porque = try c.decode(String.self, forKey: .porque)
        otra = try c.decodeIfPresent(PersonaRevelada.self, forKey: .otra)
        conCafe = try c.decode(Bool.self, forKey: .conCafe)
        quedadaId = try c.decodeIfPresent(String.self, forKey: .quedadaId)
        pedida = try c.decodeIfPresent(Bool.self, forKey: .pedida) ?? false
        presenta = try c.decodeIfPresent(PersonaRevelada.self, forKey: .presenta)
        cita = try c.decodeIfPresent(String.self, forKey: .cita)
    }
}

// MARK: - Respuestas y peticiones

nonisolated struct Salud: Codable, Sendable {
    var ok: Bool
    var demo: Bool
    var version: String?
    var motor: String?          // "real" | "stub"
    var motivo: String?
    /// El motor real falló o no está: responde el stub (no implica modo demo).
    var motorDegradado: Bool? = nil
    /// v1.4: el servidor real tiene abiertos los atajos de demo (`ATAJOS_DEMO=1`): entrar como Ana o Bruno, adelantar 24 h.
    var atajos: Bool? = nil
}

nonisolated struct ParejaDemo: Codable, Sendable {
    var propuestaId: String
    var quedadaId: String?
}

nonisolated struct Sesion: Codable, Sendable {
    var token: String
    var usuario: Usuario
}

/// `POST /api/repaso`: el usuario y qué ha decidido el agente con lo que has dicho.
nonisolated struct RespuestaRepaso: Decodable, Sendable {
    enum Accion: String, Decodable, Sendable { case sigue, anade, sustituye }
    var usuario: Usuario
    var accion: Accion

    private struct Repaso: Decodable { var accion: Accion }
    private enum Claves: String, CodingKey { case repaso }

    init(usuario: Usuario, accion: Accion) {
        self.usuario = usuario
        self.accion = accion
    }

    init(from decoder: Decoder) throws {
        usuario = try Usuario(from: decoder)
        // Un servidor anterior devuelve solo el Usuario: se trata como "añade".
        accion = (try? decoder.container(keyedBy: Claves.self).decodeIfPresent(Repaso.self, forKey: .repaso))??.accion ?? .anade
    }
}

nonisolated struct RespuestaPerfil: Codable, Sendable {
    var usuario: Usuario
    /// Personas del dataset y de Nova entre las que se busca.
    var candidatos: Int
}

nonisolated struct PropuestasSemana: Codable, Sendable {
    var semana: String
    var propuestas: [Propuesta]
    var nadieEncaja: Bool
    var eleccion: EleccionSemana? = nil
}

/// #150: la primera vez hay más sobres que huecos y se eligen.
nonisolated struct EleccionSemana: Codable, Sendable {
    var pendiente: Bool
    var elegir: Int
    var candidatas: [Propuesta]
    var motorReal: Bool? = nil
    var conClaude: Bool? = nil
}

extension PropuestasSemana {
    /// Hay que elegir antes de ver los sobres.
    nonisolated var requiereEleccion: Bool {
        guard let e = eleccion, e.pendiente, e.elegir > 0 else { return false }
        return e.candidatas.count > e.elegir
    }
    /// Cuántos sobres ha encontrado esta búsqueda (pantalla de carga).
    nonisolated var sobresEncontrados: Int {
        requiereEleccion ? (eleccion?.candidatas.count ?? 0) : propuestas.filter { $0.estado == .pendiente || $0.estado == .aceptada }.count
    }
}

nonisolated enum EstadoTap: String, Codable, Sendable {
    case esperando, conectados
}

nonisolated struct RespuestaTap: Codable, Sendable {
    var estado: EstadoTap
    var conexion: Conexion?
}

nonisolated struct Evento: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var nombre: String
    var lugar: String
    var asistentes: Int
    /// Has hecho check-in en el evento: el tap con alguien de la sala ya vale.
    var dentro: Bool? = nil
    /// Geocerca del evento: centro y radio en metros.
    var lat: Double? = nil
    var lon: Double? = nil
    var radioM: Double? = nil
    /// ISO 8601. El servidor del iMac aún puede no mandarlos: sin `estado` el evento cuenta como en curso.
    var empieza: String? = nil
    var termina: String? = nil
    /// "proximo", "en_curso" o "terminado".
    var estado: String? = nil
}

extension Evento {
    nonisolated var fechaEmpieza: Date? { Formato.fecha(empieza) }
    nonisolated var esProximo: Bool { estado == "proximo" }
    nonisolated var esTerminado: Bool { estado == "terminado" }
    nonisolated var enCurso: Bool { !esProximo && !esTerminado }
    /// Hora de la quedada que sale de un match en el evento: empieza + 30 min.
    nonisolated var horaQuedada: Date? { fechaEmpieza?.addingTimeInterval(30 * 60) }
}

/// `GET /api/eventos`: en curso primero, luego próximos.
nonisolated struct ListaEventos: Codable, Sendable {
    var eventos: [Evento]
}

/// `GET /api/eventos/:id/posibles`: hasta 4 personas a ciegas para antes del evento (vacío si ya empezó).
nonisolated struct PosiblesEvento: Codable, Sendable {
    var estado: String? = nil
    var empieza: String? = nil
    var posibles: [Propuesta]
}

nonisolated struct Sala: Codable, Sendable {
    /// Te conviene aquí: lo que propone la sala (pendientes, aceptadas y con match).
    var propuestas: [Propuesta]
    /// Ya conectados aquí: los pares del agitar.
    var conectados: [Propuesta]? = nil
    var asistentes: Int? = nil
}

nonisolated struct RespuestaCheckin: Codable, Sendable {
    var ok: Bool
    var asistentes: Int? = nil
}

/// Dónde está el iPhone (con su precisión en metros) para el check-in en la geocerca del evento.
nonisolated struct PosicionGPS: Codable, Sendable, Equatable {
    var lat: Double
    var lon: Double
    var precision: Double
}

nonisolated struct RespuestaAgitar: Codable, Sendable {
    var otro: Ficha?
    var propuesta: Propuesta?
}

nonisolated struct OK: Codable, Sendable {
    var ok: Bool
}

nonisolated struct ErrorServidor: Codable, Sendable {
    var error: String
}

// MARK: - Formato para la interfaz

nonisolated enum Formato {
    static func distancia(km: Double?) -> String? {
        guard let km else { return nil }
        if km < 1 { return "a \(Int((km * 1000).rounded())) m" }
        return "a \(km.formatted(.number.precision(.fractionLength(0...1)))) km"
    }

    static func fecha(_ iso: String?) -> Date? {
        guard let iso else { return nil }
        let f = ISO8601DateFormatter()
        if let d = f.date(from: iso) { return d }
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.date(from: iso)
    }

    private static func soloDia(_ iso: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: iso)
    }

    static func hora(_ iso: String?) -> String {
        guard let date = fecha(iso) else { return iso ?? "" }
        let cal = Calendar.current
        let time = date.formatted(.dateTime.hour().minute().locale(Locale(identifier: "es_ES")))
        if cal.isDateInToday(date) { return "Hoy \(time)" }
        if cal.isDateInTomorrow(date) { return "Mañana \(time)" }
        return date.formatted(.dateTime.weekday(.abbreviated).day().hour().minute().locale(Locale(identifier: "es_ES")))
    }

    /// "jue 14 ene · 19:00".
    static func diaYHora(_ iso: String?) -> String? {
        guard let d = fecha(iso) else { return nil }
        let l = Locale(identifier: "es_ES")
        let dia = d.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(l)).replacingOccurrences(of: ".", with: "")
        return "\(dia) · \(d.formatted(.dateTime.hour().minute().locale(l)))"
    }

    /// "13 dic". Acepta fecha con hora ("2026-12-13T18:00:00Z") y solo día ("2026-12-13").
    static func dia(_ iso: String) -> String {
        guard let date = fecha(iso) ?? soloDia(iso) else { return iso }
        return date.formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: "es_ES")))
    }
}

extension Ficha {
    var subtitulo: String {
        [nivel, ciudad, Formato.distancia(km: distanciaKm)].compactMap { $0 }.joined(separator: " · ")
    }
}
