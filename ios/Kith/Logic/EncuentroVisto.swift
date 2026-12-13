import Foundation

/// Recuerda qué quedadas ya abrieron su encuentro solas, para que volver a Home no lo repita.
enum EncuentroVisto {
    static func clave(_ qid: String) -> String { "kith.encuentroAbierto.\(qid)" }

    static func visto(_ qid: String, en d: UserDefaults = .standard) -> Bool {
        d.bool(forKey: clave(qid))
    }

    static func marcar(_ qid: String, en d: UserDefaults = .standard) {
        d.set(true, forKey: clave(qid))
    }

    /// Si el encuentro puede abrirse solo: hay quedada, no hay otra pantalla encima y no se abrió ya.
    static func abrirSolo(quedadaId: String?, ocupado: Bool, en d: UserDefaults = .standard) -> Bool {
        guard let qid = quedadaId, !ocupado else { return false }
        return !visto(qid, en: d)
    }
}
