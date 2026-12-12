import Foundation

/// De quién es el siguiente paso de una quedada, para verlo en la lista sin entrar en ella.
nonisolated enum TurnoQuedada: Equatable, Sendable {
    /// Te toca a ti: el texto dice qué hacer.
    case teToca(String)
    /// La pelota está en el otro lado.
    case esperando(String)
    /// Cerrada: no hay nada pendiente hasta el café.
    case listo(String)

    var texto: String {
        switch self {
        case .teToca(let t), .esperando(let t), .listo(let t): t
        }
    }

    var esMio: Bool { if case .teToca = self { true } else { false } }
}

nonisolated extension Quedada {
    var turno: TurnoQuedada {
        switch estado {
        case .eligiendo: return .teToca("Te toca elegir sitio y hora")
        case .propuesta where propuestaPorKith:
            return yoAcepto == true ? .esperando("Esperando a que diga que sí") : .teToca("Te toca aceptar o cambiar")
        case .propuesta:
            return propuestaPorMi == true ? .esperando("Esperando a que diga que sí") : .teToca("Te toca aceptar o cambiar")
        case .confirmada: return .listo("Confirmada")
        case .llegado:
            if yoLlegado && otroLlegado { return .teToca("Estáis los dos: juntad los iPhone") }
            return yoLlegado ? .esperando("Esperando a que llegue") : .teToca("Ya ha llegado: avisa al llegar")
        case .conectados: return .listo("Ya sois kith")
        case .cancelada: return .listo("Esta vez no ha podido ser")
        }
    }

    /// Se puede aceptar tal cual, sin elegir nada: la propuesta de Kith o la de la otra persona.
    var sePuedeAceptar: Bool {
        guard estado == .propuesta, local != nil, hora != nil else { return false }
        return propuestaPorKith ? yoAcepto != true : propuestaPorMi != true
    }

    /// Cómo quedará al proponer sitio y hora, para enseñarlo antes de que conteste el servidor.
    func proponiendo(local nuevo: Local, hora nuevaHora: String) -> Quedada {
        var q = self
        q.local = nuevo
        q.hora = nuevaHora
        q.estado = .propuesta
        q.propuestaPor = "yo"
        q.propuestaPorMi = true
        q.yoAcepto = nil
        q.otroAcepto = nil
        return q
    }

    /// Cómo quedará al aceptar la propuesta: con Kith hacen falta los dos; si la propuso la otra persona, queda cerrada.
    func aceptando() -> Quedada {
        guard sePuedeAceptar else { return self }
        var q = self
        if propuestaPorKith {
            q.yoAcepto = true
            if otroAcepto == true { q.estado = .confirmada }
        } else {
            q.estado = .confirmada
        }
        return q
    }
}
