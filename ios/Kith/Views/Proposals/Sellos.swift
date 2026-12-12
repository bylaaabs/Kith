import SwiftUI

/// Sello pequeño de la cita: la frase es literal del perfil de la otra persona y Claude la ha comprobado.
/// Solo se pinta en modo demo. No lleva nombre, empresa ni id.
struct CitaVerificadaView: View {
    let texto: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("«\(texto)»")
                .font(.kith(.callout))
                .fixedSize(horizontal: false, vertical: true)
            Label("Frase literal de su perfil", systemImage: "checkmark.seal.fill")
                .font(.kith(.caption, .semibold))
                .foregroundStyle(Theme.cielo)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface2, in: .rect(cornerRadius: Theme.cornerRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Frase literal de su perfil, comprobada: \(texto)")
    }
}

/// Etiqueta discreta: la otra persona viene de la red de Nova Recruiter.
struct SelloEncontradoConNova: View {
    var body: some View {
        Label("Encontrado con Nova", systemImage: "sparkle.magnifyingglass")
            .font(.kith(.caption, .semibold))
            .foregroundStyle(Theme.cielo)
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .background(Theme.surface2, in: .capsule)
            .overlay(Capsule().strokeBorder(Theme.line))
            .lineLimit(1)
    }
}
