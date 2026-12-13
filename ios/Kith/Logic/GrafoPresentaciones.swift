import Foundation

/// El grafo de Presentaciones: tú en el centro, tus kith alrededor y, colgando de ellos, cada presentación en marcha.
/// Se arma con lo que ya hay (Tus kith + `GET /api/presentaciones`), sin contadores ni «+N»: solo caminos reales.
///
/// - `recibes` (Bruno): una rama oculta bajo Ana, que es quien te puede presentar a alguien.
/// - `tePresentan` (Carla): una rama oculta bajo Ana, que te quiere presentar a alguien.
/// - `presentas` (Ana): un puente entre Carla y Bruno (si los dos están en tus kith) con un bocadillo «¿Les presentas?».
nonisolated struct GrafoPresentaciones: Equatable, Sendable {
    struct Kith: Identifiable, Equatable, Sendable {
        var id: String          // persona
        var conexionId: String
        var nombre: String
        var fotoUrl: String?
    }

    enum Tono: Equatable, Sendable {
        /// Te toca hacer algo: el bocadillo va en blanco.
        case teToca
        /// Esperando a otra persona.
        case espera
        /// Hecho: café a ciegas en marcha o ya os conocéis.
        case hecho
    }

    struct Rama: Identifiable, Equatable, Sendable {
        var id: String           // presentación
        var kith: String         // de qué kith cuelga (persona)
        /// En `presentas`: el otro kith del puente (Carla). Si no está en el dibujo, la rama cuelga como las demás.
        var puente: String?
        /// Nombre de la persona de la rama si ya se puede ver; si no, va con candado.
        var nombre: String?
        var bocadillo: String
        var tono: Tono
        var cafe: Bool
    }

    var kith: [Kith]
    var ramas: [Rama]

    var vacio: Bool { kith.isEmpty }
    var teTocan: Int { ramas.filter { $0.tono == .teToca }.count }

    static func desde(red: [Conexion], presentaciones: [Presentacion]) -> GrafoPresentaciones {
        let kith = red.map { Kith(id: $0.otra.id, conexionId: $0.id, nombre: $0.otra.nombre, fotoUrl: $0.otra.fotoUrl) }
        let porConexion = Dictionary(kith.map { ($0.conexionId, $0) }, uniquingKeysWith: { a, _ in a })
        let ids = Set(kith.map(\.id))
        let pila = { (n: String) in n.split(separator: " ").first.map(String.init) ?? n }

        let ramas: [Rama] = presentaciones.compactMap { p in
            switch p.papel {
            case .recibes:
                guard let ana = porConexion[p.conexionId] else { return nil }
                let n = pila(ana.nombre)
                switch p.estado {
                case .sugerida:
                    return Rama(id: p.id, kith: ana.id, nombre: nil,
                                bocadillo: p.pedida ? "Se lo has pedido a \(n)" : "\(n) puede presentarte a alguien",
                                tono: p.pedida ? .espera : .teToca, cafe: false)
                case .propuesta, .rechazada: // Bruno no ve el rechazo
                    return Rama(id: p.id, kith: ana.id, nombre: nil, bocadillo: "\(n) te ha presentado", tono: .espera, cafe: p.conCafe)
                case .aceptada:
                    if let otra = p.otra { return Rama(id: p.id, kith: ana.id, nombre: otra.nombre, bocadillo: "Os presentó \(n)", tono: .hecho, cafe: false) }
                    return Rama(id: p.id, kith: ana.id, nombre: nil, bocadillo: "Café a ciegas", tono: .teToca, cafe: true)
                }
            case .tePresentan:
                guard let ana = p.presenta.flatMap({ pr in kith.first { $0.id == pr.id } }) else { return nil }
                let n = pila(ana.nombre)
                switch p.estado {
                case .rechazada: return nil
                case .sugerida, .propuesta:
                    return Rama(id: p.id, kith: ana.id, nombre: nil, bocadillo: "\(n) quiere presentarte a alguien", tono: .teToca, cafe: p.conCafe)
                case .aceptada:
                    if let otra = p.otra { return Rama(id: p.id, kith: ana.id, nombre: otra.nombre, bocadillo: "Os presentó \(n)", tono: .hecho, cafe: false) }
                    return Rama(id: p.id, kith: ana.id, nombre: nil, bocadillo: "Café a ciegas", tono: .teToca, cafe: true)
                }
            case .presentas:
                guard let bruno = porConexion[p.conexionId] else { return nil }
                let carla = p.otra
                let puente = carla.flatMap { ids.contains($0.id) ? $0.id : nil }
                let nc = carla.map { pila($0.nombre) } ?? "alguien"
                switch p.estado {
                case .sugerida:
                    return Rama(id: p.id, kith: bruno.id, puente: puente, nombre: carla?.nombre,
                                bocadillo: p.pedida ? "\(pila(bruno.nombre)) te lo pide" : puente == nil ? "¿Le presentas a \(nc)?" : "¿Presentas a \(nc)?", tono: .teToca, cafe: false)
                case .propuesta:
                    return Rama(id: p.id, kith: bruno.id, puente: puente, nombre: carla?.nombre, bocadillo: "Esperando a \(nc)", tono: .espera, cafe: p.conCafe)
                case .aceptada:
                    return Rama(id: p.id, kith: bruno.id, puente: puente, nombre: carla?.nombre, bocadillo: "Presentados", tono: .hecho, cafe: p.conCafe)
                case .rechazada:
                    return nil
                }
            }
        }
        return GrafoPresentaciones(kith: kith, ramas: ramas)
    }
}

extension GrafoPresentaciones {
    /// Prefijo de los kith y ramas de ejemplo de la demo: no abren nada al tocarlos.
    static let prefijoEjemplo = "demo-"

    static func esEjemplo(_ id: String) -> Bool { id.hasPrefix(prefijoEjemplo) }

    /// Solo en la demo (servidor con atajos): completa el grafo con kith de ejemplo y sus caminos para enseñar
    /// cómo se ve una red de unos meses. Los tuyos de verdad van primero; los de ejemplo, detrás y sin acciones.
    func conEjemplos() -> GrafoPresentaciones {
        let nombres = ["Lucía Romero", "Marcos Gil", "Sara Núñez", "Diego Calvo", "Elena Prieto", "Javier Soler", "Irene Vidal"]
        // Caminos por kith de ejemplo: candados (alguien en su red) y alguno ya hecho, sin texto.
        let caminos: [[Tono]] = [[.espera, .espera], [.hecho], [.espera], [], [.espera, .hecho, .espera], [.espera], []]
        var g = self
        for (i, nombre) in nombres.enumerated() {
            let id = "\(Self.prefijoEjemplo)k\(i)"
            g.kith.append(Kith(id: id, conexionId: id, nombre: nombre, fotoUrl: nil))
            for (j, tono) in caminos[i].enumerated() {
                g.ramas.append(Rama(id: "\(Self.prefijoEjemplo)r\(i)-\(j)", kith: id, nombre: nil, bocadillo: "",
                                    tono: tono, cafe: false))
            }
        }
        // Un puente entre dos de ejemplo: «les podrías presentar».
        g.ramas.append(Rama(id: "\(Self.prefijoEjemplo)p", kith: "\(Self.prefijoEjemplo)k0", puente: "\(Self.prefijoEjemplo)k2",
                            nombre: nil, bocadillo: "", tono: .espera, cafe: false))
        return g
    }
}
