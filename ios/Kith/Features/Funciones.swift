import Foundation

/// Funciones que entraron en main el sábado por la noche y chocan con docs/decisiones-app.md.
/// Se quedan en el código, apagadas; para volver a encenderlas basta con cambiar una línea.
enum Funciones {
    /// «Gracias con rasgo»: un mensaje que el otro ve, con respuesta de un toque.
    /// Choca con la decisión 14 (después del café solo una valoración privada de 2 toques)
    /// y, además, le cuenta al otro que tu valoración fue «Sí».
    static let gracias = false
    /// «De qué hablar»: tres temas sacados de las palabras del otro, antes del café.
    /// Choca con la 3b (antes del café, solo una frase con el porqué).
    static let deQueHablar = false
}
