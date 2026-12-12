import Foundation

/// Modelo de vista local de una presentación. No depende de `Model/`: quien integre mapea el modelo real a esto.
///
/// Los papeles siguen el contrato del servidor (`shared/api.md`; el plan de #55 los nombraba al revés y vale el contrato):
///
/// | Papel          | Quién eres | `quien` | `otra`                                              |
/// |----------------|------------|---------|-----------------------------------------------------|
/// | `recibes`      | Ana        | Bruno   | Carla, con nombre y foto                            |
/// | `presentas`    | Carla      | Ana     | Bruno (solo nombre; sin foto hasta el café)         |
/// | `tePresentan`  | Bruno      | Ana     | nil hasta que Carla acepta; luego Carla (sin puesto) |
///
/// El nombre del papel casa 1 a 1 con el de `Presentacion` de `Model/` (`recibes`, `presentas`, `te_presentan`).
struct PresentacionVista: Identifiable, Equatable, Sendable {
    enum Papel: Sendable { case recibes, presentas, tePresentan }

    /// `rechazada` existe en el dato pero la interfaz nunca la enseña como rechazo a Ana ni a Bruno.
    enum Estado: Sendable { case sugerida, propuesta, aceptada, rechazada }

    struct Persona: Equatable, Sendable {
        let nombre: String
        var fotoUrl: String?

        /// Nombre de pila: en los textos nunca va el nombre completo.
        var pila: String { String(nombre.split(separator: " ").first ?? Substring(nombre)) }
    }

    /// El porqué con palabras de la gente. Dos lados: primero lo que aportas, luego lo que te aporta.
    struct Porque: Equatable, Sendable {
        let frase: String
        var leAportas: String?
        var teAporta: String?
        /// Cita literal verificable y su sello ("Palabras tuyas"). Solo palabras de quien la ve.
        var cita: String?
        var citaDe: String?
    }

    let id: String
    let papel: Papel
    var estado: Estado
    let quien: Persona
    var otra: Persona?
    let porque: Porque
    /// Con café: al aceptar Carla nace una quedada entre Bruno y ella.
    var conCafe = true
    var quedadaId: String?
    /// Plazo para responder, en texto ("el jueves"). Con `venceEl`, pasada esa fecha la tarjeta se retira.
    var plazo: String?
    var venceEl: Date?
}

extension PresentacionVista {
    /// Ana y Bruno nunca ven un rechazo: se quedan en espera. Carla que pasa lo ve cerrado.
    var estadoVisible: Estado {
        guard estado == .rechazada, papel != .presentas else { return estado }
        return .propuesta
    }

    /// Una en espera (o cerrada) cuyo plazo ya pasó: desaparece de la lista con un fundido.
    func haCaducado(en ahora: Date = .now) -> Bool {
        guard let venceEl, venceEl < ahora else { return false }
        return estado == .propuesta || estado == .rechazada
    }

    /// Carla que pasó o una caducada: no hay nada que enseñar en la lista.
    func seMuestraEnLista(en ahora: Date = .now) -> Bool {
        !(papel == .presentas && estado == .rechazada) && !haCaducado(en: ahora)
    }

    /// Bruno solo ve a Carla cuando ella ha aceptado.
    var estaRevelada: Bool { papel == .tePresentan && estadoVisible == .aceptada && otra != nil }

    /// Hay un café al que ir (Bruno y Carla).
    var puedeVerCafe: Bool { conCafe && quedadaId != nil && estado == .aceptada && papel != .recibes }

    var titulo: String {
        switch papel {
        case .recibes:
            "En tu red está \(otra?.pila ?? "alguien"). Le puede interesar a \(quien.pila)"
        case .tePresentan:
            estaRevelada
                ? "\(otra?.pila ?? "") quiere conocerte"
                : "\(quien.pila) conoce a alguien que te puede interesar"
        case .presentas:
            "\(quien.pila) te quiere presentar a \(otra?.pila ?? "alguien")"
        }
    }

    var tituloCompacto: String {
        switch papel {
        case .recibes: "Presenta a \(otra?.pila ?? "alguien") a \(quien.pila)"
        case .tePresentan: "\(quien.pila) conoce a alguien para ti"
        case .presentas: "\(quien.pila) te quiere presentar a \(otra?.pila ?? "alguien")"
        }
    }
}
