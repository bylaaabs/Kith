import CoreGraphics

/// Qué sobre está abierto en Home. Nunca hay dos a la vez.
enum FaseSobres: Equatable {
    case cerrados
    case abierto(String)

    enum Evento: Equatable {
        /// Tocar un sobre: lo abre; si ya estaba abierto lo cierra; si había otro abierto, cambia.
        case toca(String)
        /// La propuesta deja la baraja (aceptada con match, pasada...).
        case sale(String)
        /// Llegó la baraja de nuevo: si el abierto ya no está, todo se cierra.
        case recarga([String])
    }

    var abiertoId: String? {
        if case let .abierto(id) = self { return id }
        return nil
    }

    func reducir(_ evento: Evento) -> FaseSobres {
        switch evento {
        case .toca(let id):
            return abiertoId == id ? .cerrados : .abierto(id)
        case .sale(let id):
            return abiertoId == id ? .cerrados : self
        case .recarga(let ids):
            guard let abierto = abiertoId else { return self }
            return ids.contains(abierto) ? self : .cerrados
        }
    }
}

/// Medidas de los sobres de Home. El sobre de la marca mide ancho x 9/14 de alto.
enum SobresMedidas {
    static let proporcion: CGFloat = 9.0 / 14.0
    static let anchoAbierto: CGFloat = 120
    static let anchoPequeno: CGFloat = 64
    static let hueco: CGFloat = 12

    /// Ancho de cada sobre cerrado: el 62 % de la pantalla, o lo que quepa en tres filas.
    static func anchoCerrado(pantalla: CGFloat, altoLibre: CGFloat) -> CGFloat {
        let porAlto = (altoLibre - 2 * hueco) / 3 / proporcion
        return max(60, min(0.62 * pantalla, porAlto))
    }

    /// La línea bajo la cabecera.
    static func linea(sobres n: Int) -> String {
        n == 1 ? "1 sobre para ti" : "\(n) sobres. Abre el que quieras"
    }
}
