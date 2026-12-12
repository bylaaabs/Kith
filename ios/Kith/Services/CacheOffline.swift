import CryptoKit
import Foundation

/// Lo último que el servidor te enseñó (tus propuestas, quedadas, red y ficha), guardado en este iPhone por sesión.
/// Si el servidor no responde, la app lo enseña en solo lectura con la franja de "Sin conexión":
/// nunca son datos de ejemplo, son los tuyos de la última vez.
nonisolated struct CacheOffline: Sendable {
    let carpeta: URL

    /// Marca, por tarea, que la respuesta salió de aquí y no del servidor (la lee `AppModel.intentar`).
    @TaskLocal static var marca: MarcaCache?

    static var raiz: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("kith-offline", isDirectory: true)
    }

    /// Una carpeta por sesión: otra cuenta en el mismo iPhone no ve lo de la anterior.
    init(token: String) {
        carpeta = Self.raiz.appendingPathComponent(Self.hash(token), isDirectory: true)
    }

    /// GET que se pueden enseñar sin red. La salud y la sala del evento son del momento: no se guardan.
    static func guardable(_ path: String) -> Bool {
        path.hasPrefix("/api/") && path != "/api/salud" && !path.hasSuffix("/sala") && !path.hasPrefix("/api/demo")
    }

    func leer(_ path: String) -> Data? {
        try? Data(contentsOf: archivo(path))
    }

    func guardar(_ data: Data, para path: String) {
        try? FileManager.default.createDirectory(at: carpeta, withIntermediateDirectories: true)
        try? data.write(to: archivo(path), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    var tieneDatos: Bool {
        ((try? FileManager.default.contentsOfDirectory(atPath: carpeta.path)) ?? []).isEmpty == false
    }

    static func borrarTodo() {
        try? FileManager.default.removeItem(at: raiz)
    }

    private func archivo(_ path: String) -> URL {
        carpeta.appendingPathComponent(Self.hash(path) + ".json")
    }

    private static func hash(_ texto: String) -> String {
        SHA256.hash(data: Data(texto.utf8)).prefix(12).map { String(format: "%02x", $0) }.joined()
    }
}

/// Se pone a `true` si alguna respuesta de la tarea vino de la caché.
nonisolated final class MarcaCache: @unchecked Sendable {
    private let lock = NSLock()
    private var _usada = false
    var usada: Bool { lock.withLock { _usada } }
    func usar() { lock.withLock { _usada = true } }
}
