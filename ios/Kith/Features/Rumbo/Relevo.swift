import Foundation

/// El relevo de la ruta: del café (GPS) a la persona (UWB / Multipeer) sin cambiar de pantalla.
/// Con histéresis para que el ruido del GPS no haga parpadear el aviso.
nonisolated enum Relevo {
    enum Fase: Equatable, Sendable {
        /// De camino: solo la flecha hacia el café.
        case cafe
        /// A menos de 60 m: «Casi estás».
        case llegando
        /// A menos de 40 m: «Ya estás. ¿Le buscamos?».
        case dentro
        /// Ya hay señal del otro iPhone: manda el buscador de personas.
        case persona
    }

    /// Entra en `.llegando` por debajo de esto y sale de `.dentro` por encima.
    static let umbralLlegando: Double = 60
    /// Entra en `.dentro` por debajo de esto.
    static let umbralDentro: Double = 40
    /// Sale de `.llegando` (vuelve a `.cafe`) por encima de esto.
    static let umbralSalida: Double = 90

    /// - Parameters:
    ///   - distanciaCafe: metros al café por GPS; `nil` sin ubicación (se queda como estaba).
    ///   - otroLlegado: no cambia la fase (el aviso cambia el título); está para que la vista pase un solo estado.
    ///   - parConectado: Multipeer conectado con el iPhone de la quedada.
    ///   - uwb: distancia real por NearbyInteraction.
    static func fase(anterior: Fase, distanciaCafe: Double?, otroLlegado: Bool, parConectado: Bool, uwb: Float?) -> Fase {
        if parConectado || uwb != nil { return .persona }
        // Se perdió la señal del otro: vuelve a lo que diga el GPS desde «dentro».
        let base: Fase = anterior == .persona ? .dentro : anterior
        guard let d = distanciaCafe, d.isFinite else { return base }
        switch base {
        case .cafe, .persona:
            if d < umbralDentro { return .dentro }
            if d < umbralLlegando { return .llegando }
            return .cafe
        case .llegando:
            if d < umbralDentro { return .dentro }
            if d > umbralSalida { return .cafe }
            return .llegando
        case .dentro:
            if d > umbralSalida { return .cafe }
            if d > umbralLlegando { return .llegando }
            return .dentro
        }
    }
}
