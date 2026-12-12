import SwiftUI

/// Sello pequeño de la cita: la frase es literal del perfil de la otra persona y Claude la ha comprobado.
/// Solo se pinta en modo demo. No lleva nombre, empresa ni id.
struct CitaVerificadaView: View {
    let texto: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Capsule().fill(.white.opacity(0.6)).frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                Text("«\(texto)»")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.tinta)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Frase literal de su perfil")
                    .font(.kithTexto(14, .bold))
                    .foregroundStyle(Theme.cielo)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCristal(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Frase literal de su perfil, comprobada: \(texto)")
    }
}

/// Etiqueta discreta (solo demo): el perfil de la otra persona está comprobado. Sin marca de terceros.
struct SelloVerificado: View {
    var body: some View {
        Label("Perfil comprobado", systemImage: "checkmark.seal.fill")
            .font(.kithTexto(13, .bold))
            .foregroundStyle(Theme.tinta)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(minHeight: 26)
            .kithCristal(in: Capsule())
    }
}
