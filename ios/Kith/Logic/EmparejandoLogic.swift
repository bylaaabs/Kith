import Foundation

/// Pasos de la pantalla de emparejamiento que sigue al alta (#151).
nonisolated enum PasoEmparejando: Int, CaseIterable, Sendable {
    case leyendo, nova, comparando, escribiendo
}

nonisolated enum EmparejandoLogic {
    /// Milisegundos desde que aparece la pantalla.
    static let suelo = 3600
    static let aviso = 8000
    static let techo = 12000

    static let textoAviso = "El primer café lleva su tiempo"
    static let textoEntrarYa = "Entrar ya"
    static let textoFallo = "Tus sobres siguen llegando"

    /// Los pasos 1 y 2 van por tiempo; el 3 y el 4 se cierran con la respuesta real.
    static func paso(ms: Int) -> PasoEmparejando {
        switch ms {
        case ..<900: .leyendo
        case ..<1800: .nova
        case ..<2700: .comparando
        default: .escribiendo
        }
    }

    static func texto(_ paso: PasoEmparejando, candidatos n: Int) -> String {
        switch paso {
        case .leyendo: "Leyendo tu carta"
        case .nova: "Nova busca a quien pides"
        case .comparando: n > 0 ? "Comparando con \(n) personas" : "Buscando a quien encaje contigo"
        case .escribiendo: "Escribiendo por qué os conviene"
        }
    }

    /// Línea final con el número real de sobres. `nil`: la espera falló o no llegó.
    static func final(_ s: PropuestasSemana?) -> String {
        guard let s else { return textoFallo }
        if s.requiereEleccion, let e = s.eleccion {
            return "\(s.sobresEncontrados) personas encajan con los dos. Eliges \(e.elegir)"
        }
        switch s.sobresEncontrados {
        case 0: return "Todavía no hay nadie que encaje. Seguimos buscando"
        case 1: return "1 sobre para ti esta semana"
        case let k: return "\(k) sobres para ti esta semana"
        }
    }

    /// Cuánto se enseña la línea final antes de entrar.
    static func pausaFinal(_ s: PropuestasSemana?) -> Int {
        guard let s else { return 1200 }
        return s.sobresEncontrados == 0 && !s.requiereEleccion ? 1500 : 900
    }
}
