import SwiftUI

/// Etiqueta pequeña con el nombre de una comunidad ("Nova", "Claude Community Madrid").
/// Si el servidor no manda la comunidad (o la manda vacía), no se pinta nada.
struct ComunidadChip: View {
    let comunidad: String?
    /// Texto delante del nombre, por ejemplo "Os conocisteis en".
    var prefijo: String? = nil

    /// Nombre listo para pintar, o nil si no hay comunidad que enseñar.
    nonisolated static func texto(_ comunidad: String?) -> String? {
        guard let limpio = comunidad?.trimmingCharacters(in: .whitespacesAndNewlines), !limpio.isEmpty else { return nil }
        return limpio
    }

    var body: some View {
        if let nombre = Self.texto(comunidad) {
            HStack(spacing: 5) {
                Image(systemName: "person.2.fill")
                    .font(.kithTexto(11, .semibold, relativeTo: .caption))
                    .foregroundStyle(Theme.azul700)
                    .accessibilityHidden(true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 4) {
                        if let prefijo { Text(prefijo).foregroundStyle(Theme.pizarra) }
                        Text(nombre).foregroundStyle(Theme.noche)
                    }
                    .fixedSize()
                    if prefijo != nil {
                        HStack(spacing: 4) {
                            Text("En").foregroundStyle(Theme.pizarra)
                            Text(nombre).foregroundStyle(Theme.noche)
                        }
                        .fixedSize()
                    }
                    Text(nombre).foregroundStyle(Theme.noche).fixedSize()
                    Text(nombre).foregroundStyle(Theme.noche).lineLimit(1).minimumScaleFactor(0.8)
                }
                .font(.kithTexto(13, .semibold, relativeTo: .footnote))
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 26)
            .background(Theme.hielo, in: .capsule)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(prefijo.map { "\($0) \(nombre)" } ?? "Comunidad \(nombre)")
        }
    }
}

extension Propuesta {
    /// La comunidad de la propuesta: la de arriba si llega, si no la de la ficha (es donde la manda el servidor v1.3).
    nonisolated var comunidadVisible: String? {
        ComunidadChip.texto(comunidad) ?? ComunidadChip.texto(otro.comunidad)
    }
}
