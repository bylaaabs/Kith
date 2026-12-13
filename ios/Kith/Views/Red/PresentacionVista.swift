import Foundation

/// Modelo de vista local de una presentación. No depende de `Model/`: quien integre mapea el modelo real a esto.
///
/// Los papeles siguen el contrato v1.4 del servidor (`shared/api.md`):
///
/// | Papel          | Quién eres | `quien` | `otra`                                               |
/// |----------------|------------|---------|------------------------------------------------------|
/// | `presentas`    | Ana        | Bruno   | Carla, con nombre y foto                             |
/// | `tePresentan`  | Carla      | Ana     | Bruno (solo nombre; sin foto hasta el café)          |
/// | `recibes`      | Bruno      | Ana     | nil hasta que Carla acepta; luego Carla (sin puesto) |
///
/// El nombre del papel casa 1 a 1 con el de `Presentacion` de `Model/` (`presentas`, `te_presentan`, `recibes`).
struct PresentacionVista: Identifiable, Equatable, Sendable {
    enum Papel: Sendable { case presentas, tePresentan, recibes }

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
    /// Bruno ya se lo ha pedido a Ana (lo dice el servidor): Ana lo ve en su tarjeta y Bruno no puede pedirlo otra vez.
    var pedida = false
}

extension PresentacionVista {
    /// Ana y Bruno nunca ven un rechazo: se quedan en espera. Carla que pasa lo ve cerrado.
    var estadoVisible: Estado {
        guard estado == .rechazada, papel != .tePresentan else { return estado }
        return .propuesta
    }

    /// Una en espera (o cerrada) cuyo plazo ya pasó: desaparece de la lista con un fundido.
    func haCaducado(en ahora: Date = .now) -> Bool {
        guard let venceEl, venceEl < ahora else { return false }
        return estado == .propuesta || estado == .rechazada
    }

    /// Carla que pasó o una caducada: no hay nada que enseñar en la lista.
    func seMuestraEnLista(en ahora: Date = .now) -> Bool {
        !(papel == .tePresentan && estado == .rechazada) && !haCaducado(en: ahora)
    }

    /// Bruno solo ve a Carla cuando ella ha aceptado.
    var estaRevelada: Bool { papel == .recibes && estadoVisible == .aceptada && otra != nil }

    /// Hay un café al que ir (Bruno y Carla).
    /// Solo mientras el café sigue a ciegas: tras el tap el servidor ya manda a la otra persona (`otra`) y ya sois kith.
    var puedeVerCafe: Bool { conCafe && quedadaId != nil && estado == .aceptada && papel != .presentas && otra == nil }

    var titulo: String {
        switch papel {
        case .presentas:
            "En tu red está \(otra?.pila ?? "alguien"). Le puede interesar a \(quien.pila)"
        case .recibes:
            estaRevelada
                ? "\(otra?.pila ?? "") quiere conocerte"
                : "\(quien.pila) conoce a alguien que te puede interesar"
        case .tePresentan:
            "\(quien.pila) te quiere presentar a \(otra?.pila ?? "alguien")"
        }
    }

    /// Lo que Ana tiene que saber antes que nada: Bruno se lo ha pedido.
    var avisoPedida: String? {
        papel == .presentas && estado == .sugerida && pedida ? "\(quien.pila) te lo ha pedido" : nil
    }

    var tituloCompacto: String {
        switch papel {
        case .presentas: "Presenta a \(otra?.pila ?? "alguien") a \(quien.pila)"
        case .recibes: "\(quien.pila) conoce a alguien para ti"
        case .tePresentan: "\(quien.pila) te quiere presentar a \(otra?.pila ?? "alguien")"
        }
    }
}
