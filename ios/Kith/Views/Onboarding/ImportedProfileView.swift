import SwiftUI

/// Perfil importado de Nova, antes de la entrevista.
struct ImportedProfileView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            OnboardingProgress(step: 1)
            Text("Tu perfil")
                .font(.kith(.largeTitle).weight(.bold))
            if let u = app.usuario {
                ProfileCard(usuario: u)
                Text(u.novaImportado
                     ? "Lo hemos importado de Nova para que tu agente te conozca sin formularios. Nadie lo ve hasta que os juntéis en persona."
                     : "No hemos encontrado tu perfil en Nova. Tu agente te preguntará lo necesario.")
                    .font(.kith(.callout))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ProgressView().frame(maxWidth: .infinity)
            }
            Spacer()
            Button("Hablar con mi agente") { app.paso = .entrevista }
                .buttonStyle(.kithPrimary)
            Button("Volver") { app.cerrarSesion() }
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .foregroundStyle(Theme.textSecondary)
        }
        .kithFondo(.bienvenida)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .task {
            if app.usuario == nil { app.usuario = await app.intentar { try await $0.yo() } }
        }
    }
}

struct OnboardingProgress: View {
    let step: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Capsule()
                    .fill(i <= step ? Theme.accent : Theme.surface2)
                    .frame(height: 4)
            }
        }
        .padding(.top, 8)
        .accessibilityLabel("Paso \(step + 1) de 3")
    }
}

/// Tarjeta del perfil (Nova) con busca / ofrece.
struct ProfileCard: View {
    let usuario: Usuario

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(usuario.nombre).font(.kith(.headline))
                    Text([usuario.puesto, usuario.empresa, usuario.ciudad].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.kith(.subheadline))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                if usuario.novaImportado {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Theme.accent)
                        .accessibilityLabel("Importado de Nova")
                }
            }
            if !usuario.busca.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Busca").sectionLabel()
                    Text(usuario.busca.joined(separator: " · ")).font(.kith(.callout))
                }
            }
            if !usuario.ofrece.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ofrece").sectionLabel()
                    Text(usuario.ofrece.joined(separator: " · ")).font(.kith(.callout))
                }
            }
            if let regla = usuario.regla, !regla.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cómo escribirte").sectionLabel()
                    Text(regla).font(.kith(.callout))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCard()
    }
}
