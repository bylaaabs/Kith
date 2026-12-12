import Foundation

/// Trío inventado de la demo: Ana (Marta Ruiz, la usuaria de demo) tiene en Mi red a Carla
/// y le puede interesar a Bruno (Diego Martín, la conexión C1). Un solo estado, tres vistas.
nonisolated struct TrioDemo: Sendable {
    static let id = "PR1"
    static let conexionPorDefecto = "C1"

    static let carla = PersonaRevelada(
        id: "R300", nombre: "Carla Vidal", fotoUrl: nil, puesto: "Data Lead", empresa: "Paack", ciudad: "Madrid")
    static let bruno = PersonaRevelada(
        id: "R045", nombre: "Diego Martín", fotoUrl: nil, puesto: "Engineering Manager", empresa: "Cabify", ciudad: "Madrid")

    var generada = false
    var conexionId = TrioDemo.conexionPorDefecto
    var estado: EstadoPresentacion = .sugerida
    var conCafe = false

    /// `nil` hasta que pasan las 24 h (y, para Carla, hasta que Ana presenta).
    func vista(_ papel: PapelPresentacion) -> Presentacion? {
        guard generada else { return nil }
        if papel == .presentas, estado == .sugerida { return nil }
        return vistaDelPapel(papel)
    }

    func vistaDelPapel(_ papel: PapelPresentacion) -> Presentacion {
        let porque: String
        let otra: PersonaRevelada?
        switch papel {
        case .recibes:
            porque = "Carla montó el equipo de datos de Paack de 3 a 12 personas y Diego busca justo eso."
            otra = Self.carla
        case .tePresentan:
            porque = "Ana conoce a alguien que montó un equipo de datos desde cero, justo lo que buscas."
            otra = estado == .aceptada ? Self.carla : nil
        case .presentas:
            porque = "Ana te quiere presentar a Diego, que está montando un equipo desde cero."
            otra = Self.bruno
        }
        return Presentacion(
            id: Self.id, conexionId: conexionId, papel: papel, estado: estado,
            porque: porque, otra: otra, conCafe: conCafe, quedadaId: nil)
    }
}
