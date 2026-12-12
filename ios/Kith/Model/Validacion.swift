import Foundation

nonisolated enum Validacion {
    /// Correo con forma de `algo@dominio.tld`: sin espacios, una sola arroba y un punto en el dominio con texto a los lados.
    static func correoValido(_ texto: String) -> Bool {
        let t = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.contains(where: \.isWhitespace) else { return false }
        let partes = t.split(separator: "@", omittingEmptySubsequences: false)
        guard partes.count == 2, !partes[0].isEmpty else { return false }
        let dominio = partes[1].split(separator: ".", omittingEmptySubsequences: false)
        return dominio.count >= 2 && dominio.allSatisfy { !$0.isEmpty } && (dominio.last?.count ?? 0) >= 2
    }
}
