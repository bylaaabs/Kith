import SwiftUI

/// Fila tranquila para un café cancelado: se ve, no se esconde, y nunca dice quién lo canceló.
struct QuedadaCanceladaFila: View {
    let quedada: Quedada

    /// "Café cancelado · Pez Tortilla, jue 18:30".
    static func texto(_ q: Quedada) -> String {
        let donde = [q.local?.nombre, q.hora.map { Formato.hora($0) }].compactMap { $0 }.joined(separator: ", ")
        return donde.isEmpty ? "Café cancelado" : "Café cancelado · \(donde)"
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "xmark.circle")
                .font(.kith(.body, .semibold))
                .accessibilityHidden(true)
            Text(Self.texto(quedada))
                .font(.kithTexto(15))
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white.opacity(0.7))
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: Theme.minTouch)
        .background { Color.clear.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius)).opacity(0.55) }
        .accessibilityElement(children: .combine)
    }
}
