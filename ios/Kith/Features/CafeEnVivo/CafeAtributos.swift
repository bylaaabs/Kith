import ActivityKit
import Foundation

/// "Tu café" en la Dynamic Island y la pantalla de bloqueo. Lo comparten la app y la extensión KithIsla.
/// Solo lleva el sitio y la hora: nada de la otra persona (ni nombre, ni foto, ni puesto).
nonisolated struct CafeAtributos: ActivityAttributes {
    let quedadaId: String
    let local: String
    let barrio: String?
    let hora: Date
    let aCiegas: Bool

    nonisolated struct ContentState: Codable, Hashable, Sendable {
        nonisolated enum Fase: String, Codable, Sendable {
            case hoy, yaEstaAlli, estoyAqui, losDos, juntos, cancelada
        }

        var fase: Fase
        var metros: Int?
        var minutosAndando: Int?
    }
}
