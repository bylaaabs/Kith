import Foundation

/// Trío inventado de la demo: la usuaria de demo (Marta, `recibes`) tiene en Mi red a Carla y le puede
/// interesar a Bruno, que es la conexión elegida al adelantar. Un solo estado, tres vistas.
nonisolated struct TrioDemo: Sendable {
    static let id = "PR1"

    static let carla = PersonaRevelada(
        id: "R300", nombre: "Carla Vidal", fotoUrl: nil, puesto: "Data Lead", empresa: "Paack", ciudad: "Madrid")

    var generada = false
    var conexionId = ""
    /// Quien recibe la presentación: la conexión sobre la que se adelantó.
    var bruno = DemoData.conexiones[0].otra
    /// Quien presenta: el nombre de pila de la usuaria de demo.
    var ana = "Marta"
    var estado: EstadoPresentacion = .sugerida
    var conCafe = false
    var quedadaId: String?

    private static func nombrePila(_ p: PersonaRevelada) -> String {
        p.nombre.split(separator: " ").first.map(String.init) ?? p.nombre
    }

    /// `nil` hasta que pasan las 24 h (y, para Carla, hasta que Ana presenta).
    func vista(_ papel: PapelPresentacion) -> Presentacion? {
        guard generada else { return nil }
        if papel == .presentas, estado == .sugerida { return nil }
        return vistaDelPapel(papel)
    }

    func vistaDelPapel(_ papel: PapelPresentacion) -> Presentacion {
        let porque: String
        let otra: PersonaRevelada?
        let brunoNombre = Self.nombrePila(bruno)
        switch papel {
        case .recibes:
            porque = "Carla montó el equipo de datos de Paack de 3 a 12 personas y \(brunoNombre) busca justo eso."
            otra = Self.carla
        case .tePresentan:
            porque = "\(ana) conoce a alguien que montó un equipo de datos desde cero, justo lo que buscas."
            otra = estado == .aceptada ? Self.carla : nil
        case .presentas:
            porque = "\(ana) te quiere presentar a \(brunoNombre), que está montando un equipo desde cero."
            otra = bruno
        }
        return Presentacion(
            id: Self.id, conexionId: conexionId, papel: papel, estado: estado,
            porque: porque, otra: otra, conCafe: conCafe, quedadaId: quedadaId)
    }
}
