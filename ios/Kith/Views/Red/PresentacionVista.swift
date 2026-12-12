import Foundation

/// Modelo de vista local de una presentación. No depende de `Model/`: quien integre mapea el modelo real a esto.
///
/// Papeles (Ana presenta a Carla con Bruno):
/// - `presentas`: eres Ana. `quien` = Bruno, `otra` = Carla con nombre, foto y puesto.
/// - `recibes`: eres Bruno. `quien` = Ana, `otra` = nil hasta que Carla acepta (entonces viene con todo).
/// - `tePresentan`: eres Carla. `quien` = Ana, `otra` = Bruno (solo el nombre; sigue a ciegas hasta el café).
struct PresentacionVista: Identifiable, Equatable, Sendable {
    enum Papel: Sendable { case presentas, recibes, tePresentan }

    /// `rechazada` existe en el dato pero la interfaz nunca la enseña como rechazo a Ana ni a Bruno.
    enum Estado: Sendable { case sugerida, propuesta, aceptada, rechazada }

    struct Persona: Equatable, Sendable {
        let nombre: String
        var puesto: String?
        var fotoUrl: String?
    }

    /// El porqué con palabras de la gente. Dos lados: primero lo que aportas, luego lo que te aporta.
    struct Porque: Equatable, Sendable {
        let frase: String
        var leAportas: String?
        var teAporta: String?
        /// Cita literal verificable y su sello ("Lo dijo Bruno", "Palabras tuyas").
        var cita: String?
        var citaDe: String?
    }

    let id: String
    let papel: Papel
    var estado: Estado
    let quien: Persona
    var otra: Persona?
    let porque: Porque
}

extension PresentacionVista {
    /// Ana y Bruno nunca ven un rechazo: se quedan en espera. Carla que pasa lo ve cerrado.
    var estadoVisible: Estado {
        guard estado == .rechazada, papel != .tePresentan else { return estado }
        return .propuesta
    }

    /// Carla que pasó: no hay nada que enseñar en la lista.
    var seMuestraEnLista: Bool { !(papel == .tePresentan && estado == .rechazada) }

    /// Bruno solo ve a Carla cuando ella ha aceptado.
    var estaRevelada: Bool { papel == .recibes && estadoVisible == .aceptada && otra != nil }

    var titulo: String {
        switch papel {
        case .presentas:
            "En tu red está \(otra?.nombre ?? "alguien"). Le puede interesar a \(quien.nombre)"
        case .recibes:
            estaRevelada
                ? "\(otra?.nombre ?? "") quiere conocerte"
                : "\(quien.nombre) conoce a alguien que te puede interesar"
        case .tePresentan:
            "\(quien.nombre) te quiere presentar a \(otra?.nombre ?? "alguien")"
        }
    }

    var tituloCompacto: String {
        switch papel {
        case .presentas: "Presenta a \(otra?.nombre ?? "alguien") a \(quien.nombre)"
        case .recibes: "\(quien.nombre) conoce a alguien para ti"
        case .tePresentan: "\(quien.nombre) te quiere presentar a \(otra?.nombre ?? "alguien")"
        }
    }
}
