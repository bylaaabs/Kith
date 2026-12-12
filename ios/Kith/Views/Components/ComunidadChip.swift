import SwiftUI

/// Etiqueta pequeña con el nombre de una comunidad ("Nova", "Claude Community Madrid").
/// Si el servidor no manda la comunidad (o la manda vacía), no se pinta nada.
struct ComunidadChip: View {
    let comunidad: String?
    /// Texto delante del nombre, por ejemplo "Vía".
    var prefijo: String? = nil

    /// Nombre listo para pintar, o nil si no hay comunidad que enseñar.
    nonisolated static func texto(_ comunidad: String?) -> String? {
        guard let limpio = comunidad?.trimmingCharacters(in: .whitespacesAndNewlines), !limpio.isEmpty else { return nil }
        return limpio
    }

    /// Sobre el azul (filas de cristal de Tus kith): texto e icono blancos en una cápsula blanca translúcida.
    /// Sin él, la cápsula hielo con texto noche de las tarjetas blancas.
    var sobreAzul = false

    private var colorIcono: Color { sobreAzul ? .white : Theme.azul700 }
    private var colorPrefijo: Color { sobreAzul ? Theme.blancoSuave : Theme.pizarra }
    private var colorNombre: Color { sobreAzul ? .white : Theme.noche }

    var body: some View {
        if let nombre = Self.texto(comunidad) {
            HStack(spacing: 5) {
                Image(systemName: "person.2.fill")
                    .font(.kithTexto(11, .semibold, relativeTo: .caption))
                    .foregroundStyle(colorIcono)
                    .accessibilityHidden(true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 4) {
                        if let prefijo { Text(prefijo).foregroundStyle(colorPrefijo) }
                        Text(nombre).foregroundStyle(colorNombre)
                    }
                    .fixedSize()
                    Text(nombre).foregroundStyle(colorNombre).fixedSize()
                    Text(nombre).foregroundStyle(colorNombre).lineLimit(1).minimumScaleFactor(0.8)
                }
                .font(.kithTexto(13, .semibold, relativeTo: .footnote))
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 26)
            .background(sobreAzul ? Color.white.opacity(0.18) : Theme.hielo, in: .capsule)
            .overlay { if sobreAzul { Capsule().strokeBorder(Color.white.opacity(0.28), lineWidth: 1) } }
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
