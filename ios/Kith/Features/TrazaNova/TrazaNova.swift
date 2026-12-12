import Foundation

/// `GET /api/propuestas/:id/traza` (shared/api.md, v1.5 Traza Nova): cómo ha llegado el motor a esta propuesta
/// y cuánto ha decidido Nova Recruiter. Con `disponible: false` no trae nada más.
nonisolated struct TrazaNova: Decodable, Equatable, Sendable {
    var disponible: Bool
    var criterios: Criterios?
    /// "nova" o "reglas" (Nova aún no ha leído lo que buscas: lo ha leído Kith).
    var fuenteCriterios: String?
    var embudo: Embudo?
    var nova: Nova?
    var desglose: Desglose?
    var contrafactual: Contrafactual?

    nonisolated struct Criterios: Decodable, Equatable, Sendable {
        var roles: [String] = []
        var sectores: [String] = []
        var seniority: [String] = []
        var ubicaciones: [String] = []

        /// Todos los criterios en el orden en que se enseñan.
        var todos: [String] { roles + sectores + seniority + ubicaciones }
    }

    nonisolated struct Embudo: Decodable, Equatable, Sendable {
        var comunidad: Int
        var deNova: Int
        var comparten: Int
        var pasanTau: Int
        var aClaude: Int
        var porSemana: Int
    }

    nonisolated struct Nova: Decodable, Equatable, Sendable {
        var e: Double
        var motivos: [String]
        var peso: Double
    }

    nonisolated struct Desglose: Decodable, Equatable, Sendable {
        var sinNova: Double
        var final: Double
        var aporteNova: Double
    }

    nonisolated struct Contrafactual: Decodable, Equatable, Sendable {
        var rangoConNova: Int
        var rangoSinNova: Int
        var sinNova: [FichaAlternativa]
    }

    /// Solo rol, nivel, ciudad y sector: nunca id ni nombre.
    nonisolated struct FichaAlternativa: Decodable, Equatable, Sendable {
        var rol: String
        var nivel: String
        var ciudad: String
        var sector: String

        /// "Diseño · Senior · Valencia" (sin huecos vacíos).
        var linea: String {
            [rol, nivel, ciudad].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
        }
    }

    /// Parte del encaje final que sale de Nova, entre 0 y 1 (0 si Nova no lo ha subido).
    var fraccionNova: Double {
        guard let d = desglose, d.final > 0 else { return 0 }
        return min(1, max(0, d.aporteNova / d.final))
    }

    /// Lo que Kith ha leído de lo que buscas: Nova Recruiter o sus propias reglas.
    var leidoPorNova: Bool { fuenteCriterios == "nova" }
}

nonisolated enum TrazaFormato {
    /// 0,38 → "38 %" (con espacio irrompible, como se escribe en español).
    static func porcentaje(_ x: Double) -> String {
        "\(Int((min(1, max(0, x)) * 100).rounded()))\u{00A0}%"
    }

    /// 9 → "9.ª" (esta persona).
    static func ordinal(_ n: Int) -> String { "\(n).ª" }
}

nonisolated extension APIClient {
    func traza(propuesta id: String) async throws -> TrazaNova {
        try await get("/api/propuestas/\(esc(id))/traza")
    }
}
