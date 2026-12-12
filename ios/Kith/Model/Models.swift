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
    var minutosA: Int
    var minutosB: Int
    var patrocinado: Bool
    var oferta: String?
    var fotoUrl: String?
    var lat: Double
    var lon: Double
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
    var pregunta: String
    /// v1.2: "kith" (la propone el sistema al hacer match), "yo" u "otro".
    var propuestaPor: String? = nil
    /// v1.2: solo si la propone Kith; hacen falta los dos para confirmarla.
    var yoAcepto: Bool? = nil
    var otroAcepto: Bool? = nil

    var propuestaPorKith: Bool { propuestaPor == "kith" }
}

nonisolated struct PersonaRevelada: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var nombre: String
    var fotoUrl: String?
    var puesto: String
    var empresa: String
    var ciudad: String
}

nonisolated enum OrigenConexion: String, Codable, Sendable {
    case quedada, evento, encuentro
}

nonisolated struct Conexion: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var otra: PersonaRevelada
    var donde: String
    var cuando: String
    var pregunta: String?
    var servido: Bool?
    var origen: OrigenConexion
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
    /// Cuenta entrada con "Entrar con la demo": solo ahí se pintan los sellos de verificación.
    var demo: Bool? = nil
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
}

nonisolated struct ParejaDemo: Codable, Sendable {
    var propuestaId: String
    var quedadaId: String?
}

nonisolated struct Sesion: Codable, Sendable {
    var token: String
    var usuario: Usuario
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
    /// Geocerca del evento: centro y radio en metros.
    var lat: Double? = nil
    var lon: Double? = nil
    var radioM: Double? = nil
}

nonisolated struct Sala: Codable, Sendable {
    var propuestas: [Propuesta]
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
