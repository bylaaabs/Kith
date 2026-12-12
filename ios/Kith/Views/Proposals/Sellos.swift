import SwiftUI

/// Sello pequeño de la cita: la frase es literal del perfil de la otra persona y Claude la ha comprobado.
/// Solo se pinta en modo demo. No lleva nombre, empresa ni id.
struct CitaVerificadaView: View {
    let texto: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle().fill(Theme.azul).frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                Text("«\(texto)»")
                    .font(.kithTexto(16, .medium))
                    .foregroundStyle(Theme.noche)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Frase literal de su perfil")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.azul700)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: .rect(cornerRadius: Theme.cornerRadius))
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Frase literal de su perfil, comprobada: \(texto)")
    }
}

/// Etiqueta discreta: la otra persona viene de la red de Nova Recruiter.
struct SelloEncontradoConNova: View {
    var body: some View {
        Text("Encontrado con Nova")
            .font(.kithTexto(13, .semibold))
            .foregroundStyle(Theme.azul700)
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .background(Theme.hielo, in: .capsule)
            .lineLimit(1)
    }
}
