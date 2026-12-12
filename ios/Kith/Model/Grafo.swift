import Foundation

/// Grafo de caminos (`GET /api/grafo`): tú, tus kith y, de cada kith, gente de su red que te podría presentar.
/// Las ocultas solo traen su frase y el porqué: ni nombre ni empresa hasta que haya presentación y café.
nonisolated struct Grafo: Codable, Hashable, Sendable {
    var yo: GrafoYo
    var kith: [GrafoKith]

    static let vacio = Grafo(yo: GrafoYo(id: "", nombre: ""), kith: [])
    /// Hay algo que dibujar: al menos un kith con un camino por desbloquear.
    var tieneCaminos: Bool { kith.contains { !$0.ocultos.isEmpty } }
}

nonisolated struct GrafoYo: Codable, Hashable, Sendable {
    var id: String
    var nombre: String
}

nonisolated struct GrafoKith: Codable, Hashable, Identifiable, Sendable {
    var conexionId: String
    var id: String
    var nombre: String
    var fotoUrl: String?
    var ocultos: [GrafoOculto]
}

nonisolated struct GrafoOculto: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var cita: String
    var porque: String
    /// Cuántas personas más hay detrás de esta (su red), para enseñar que el árbol sigue.
    var caminos: Int
}
