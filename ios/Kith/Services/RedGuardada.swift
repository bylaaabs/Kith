import Foundation

/// Última copia de Tus kith en disco (Application Support), por usuario: sin red, en un café, tu lista sigue ahí.
/// Solo guarda lo que ya devolvió el servidor real; nunca inventa nada.
nonisolated enum RedGuardada {
    struct Copia: Codable, Sendable {
        var usuario: String
        var guardada: Date
        var conexiones: [Conexion]
    }

    private static var url: URL? {
        guard let dir = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        else { return nil }
        return dir.appendingPathComponent("kith-red.json")
    }

    static func guardar(_ conexiones: [Conexion], usuario: String) {
        guard let url else { return }
        let copia = Copia(usuario: usuario, guardada: .now, conexiones: conexiones)
        guard let data = try? KithJSON.encoder().encode(copia) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    /// La copia de ese usuario, o nil si no hay o es de otra cuenta. Sin usuario (arranque sin red) vale la que haya:
    /// se borra al cerrar sesión y al entrar con otra cuenta.
    static func leer(usuario: String?) -> Copia? {
        guard let url, let data = try? Data(contentsOf: url),
              let copia = try? KithJSON.decoder().decode(Copia.self, from: data), usuario == nil || copia.usuario == usuario
        else { return nil }
        return copia
    }

    static func borrar() {
        guard let url else { return }
        try? FileManager.default.removeItem(at: url)
    }
}
