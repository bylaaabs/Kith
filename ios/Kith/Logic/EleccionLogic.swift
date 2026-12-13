import Foundation

/// La primera vez: seis sobres, eliges tres. Lógica pura de lo marcado.
struct EleccionEstado: Equatable {
    let elegir: Int
    let total: Int
    private(set) var marcados: [String] = []

    init(elegir: Int, total: Int, marcados: [String] = []) {
        self.elegir = elegir
        self.total = total
        var unicos: [String] = []
        for id in marcados where !unicos.contains(id) && unicos.count < elegir { unicos.append(id) }
        self.marcados = unicos
    }

    enum Resultado: Equatable { case marcado, desmarcado, cupoLleno }

    var completa: Bool { marcados.count >= elegir }
    func estaMarcado(_ id: String) -> Bool { marcados.contains(id) }

    /// Marca o desmarca. Con el cupo lleno, tocar uno sin marcar no cambia nada.
    func alternando(_ id: String) -> (estado: EleccionEstado, resultado: Resultado) {
        if estaMarcado(id) {
            return (EleccionEstado(elegir: elegir, total: total, marcados: marcados.filter { $0 != id }), .desmarcado)
        }
        guard !completa else { return (self, .cupoLleno) }
        return (EleccionEstado(elegir: elegir, total: total, marcados: marcados + [id]), .marcado)
    }

    var contador: String {
        let quedan = elegir - marcados.count
        if marcados.isEmpty { return "Elige \(elegir)" }
        if quedan >= 2 { return "Te quedan \(quedan)" }
        if quedan == 1 { return "Te queda 1" }
        return "Listo"
    }

    var avisoCupo: String { "Ya tienes \(elegir). Toca uno para quitarlo." }

    var apoyo: String { "Toca un sobre para guardarlo. Los otros \(total - elegir) se quedan sin abrir." }
}

/// Lo marcado se guarda por semana: si sales a medias, al volver sigue donde lo dejaste.
enum EleccionGuardado {
    static func clave(semana: String) -> String { "kith.eleccion.\(semana)" }

    static func guardar(_ ids: [String], semana: String, en defaults: UserDefaults = .standard) {
        defaults.set(ids, forKey: clave(semana: semana))
    }

    /// Solo vuelven los ids que siguen siendo candidatas hoy.
    static func recuperar(semana: String, candidatas: [String], en defaults: UserDefaults = .standard) -> [String] {
        let guardados = defaults.stringArray(forKey: clave(semana: semana)) ?? []
        return guardados.filter { candidatas.contains($0) }
    }
}
