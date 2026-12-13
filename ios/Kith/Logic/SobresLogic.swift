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
    /// Con un sobre abierto, todos bajan a una fila con el mismo ancho; el abierto se distingue por la solapa.
    static let anchoFila: CGFloat = 76
    static let huecoFila: CGFloat = 16
    static let hueco: CGFloat = 12

    /// Alto de la fila: el sobre más lo que asoma su solapa abierta (62 % de su alto) y un respiro.
    static var altoFila: CGFloat { anchoFila * proporcion * 1.62 + 8 }

    /// Centro horizontal del sobre `indice` en la fila centrada: de ahí sale y ahí vuelve la carta.
    static func centroFila(indice: Int, total: Int, pantalla: CGFloat) -> CGFloat {
        let n = CGFloat(max(1, total))
        let ancho = n * anchoFila + (n - 1) * huecoFila
        return (pantalla - ancho) / 2 + CGFloat(indice) * (anchoFila + huecoFila) + anchoFila / 2
    }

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

extension SobresMedidas {
    /// Se permite un gesto corto si tiene impulso, pero leer en vertical nunca cambia de persona.
    static func pasoHorizontal(_ gesto: CGSize, previsto: CGFloat) -> Int {
        let distancia = abs(gesto.width)
        guard distancia > abs(gesto.height) * 1.5, distancia >= 24,
              distancia >= 62 || (abs(previsto) >= 110 && previsto.sign == gesto.width.sign) else { return 0 }
        return gesto.width < 0 ? 1 : -1
    }
}
