import Foundation

/// Gracias con rasgo (contrato v1.5): lo que te dio la otra persona en el café, en una o dos palabras verdaderas.
nonisolated enum RasgoGracias: String, Codable, CaseIterable, Sendable {
    case generosidad, claridad, franqueza, paciencia
    case meHizoPensar = "me_hizo_pensar"

    /// Lo que se lee en el chip.
    var etiqueta: String {
        switch self {
        case .generosidad: "Generosidad"
        case .claridad: "Claridad"
        case .franqueza: "Franqueza"
        case .paciencia: "Paciencia"
        case .meHizoPensar: "Me hizo pensar"
        }
    }

    /// Cómo se dice en «Gracias por …».
    var porTu: String {
        switch self {
        case .generosidad: "tu generosidad"
        case .claridad: "tu claridad"
        case .franqueza: "tu franqueza"
        case .paciencia: "tu paciencia"
        case .meHizoPensar: "hacerle pensar"
        }
    }

    /// «tu claridad» o «tu claridad y tu paciencia».
    static func frase(_ rasgos: [RasgoGracias]) -> String {
        let partes = rasgos.map(\.porTu)
        switch partes.count {
        case 0: return ""
        case 1: return partes[0]
        default: return partes.dropLast().joined(separator: ", ") + " y " + partes[partes.count - 1]
        }
    }
}

nonisolated struct Gracias: Codable, Identifiable, Hashable, Sendable {
    var id: String
    var conexionId: String
    var de: PersonaRevelada
    var a: PersonaRevelada
    var rasgos: [RasgoGracias]
    var texto: String?
    var reaccion: String?
    var creada: String

    /// La otra persona le ha contestado «Me ha alegrado el día».
    var alegrado: Bool { reaccion != nil }

    init(id: String, conexionId: String, de: PersonaRevelada, a: PersonaRevelada, rasgos: [RasgoGracias],
         texto: String? = nil, reaccion: String? = nil, creada: String) {
        self.id = id; self.conexionId = conexionId; self.de = de; self.a = a
        self.rasgos = rasgos; self.texto = texto; self.reaccion = reaccion; self.creada = creada
    }

    private enum CodingKeys: String, CodingKey { case id, conexionId, de, a, rasgos, texto, reaccion, creada }

    /// Tolerante: un rasgo que esta versión no conoce se descarta (no rompe la lista).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        conexionId = try c.decode(String.self, forKey: .conexionId)
        de = try c.decode(PersonaRevelada.self, forKey: .de)
        a = try c.decode(PersonaRevelada.self, forKey: .a)
        rasgos = (try c.decodeIfPresent([String].self, forKey: .rasgos) ?? []).compactMap(RasgoGracias.init(rawValue:))
        texto = try c.decodeIfPresent(String.self, forKey: .texto)
        reaccion = try c.decodeIfPresent(String.self, forKey: .reaccion)
        creada = try c.decodeIfPresent(String.self, forKey: .creada) ?? ""
    }
}

nonisolated struct GraciasLista: Codable, Hashable, Sendable {
    var recibidas: [Gracias]
    var enviadas: [Gracias]

    static let vacia = GraciasLista(recibidas: [], enviadas: [])

    /// La primera recibida que aún no has contestado (la que se enseña arriba en Tus kith).
    var pendiente: Gracias? { recibidas.first { $0.reaccion == nil } }

    func recibida(conexion id: String) -> Gracias? { recibidas.first { $0.conexionId == id } }
    func enviada(conexion id: String) -> Gracias? { enviadas.first { $0.conexionId == id } }
}

nonisolated enum GraciasTexto {
    /// «Ana» de «Ana López».
    static func nombreCorto(_ nombre: String) -> String {
        nombre.split(separator: " ").first.map(String.init) ?? nombre
    }

    /// Lo que verá la otra persona: «Gracias por tu claridad».
    static func vista(_ rasgos: [RasgoGracias]) -> String {
        rasgos.isEmpty ? "Gracias" : "Gracias por \(RasgoGracias.frase(rasgos))"
    }

    /// «Ana te da las gracias por tu claridad y tu paciencia».
    static func recibida(_ g: Gracias) -> String {
        let frase = RasgoGracias.frase(g.rasgos)
        let nombre = nombreCorto(g.de.nombre)
        return frase.isEmpty ? "\(nombre) te da las gracias" : "\(nombre) te da las gracias por \(frase)"
    }
}
