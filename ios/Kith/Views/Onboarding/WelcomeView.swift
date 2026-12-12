import AuthenticationServices
import SwiftUI

/// 01 Bienvenida.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @State private var loading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            KithWordmark()
                .padding(.top, 8)
            Spacer(minLength: 24)
            Image("SimboloCristal")
                .resizable()
                .scaledToFit()
                .frame(width: 124, height: 132)
                .shadow(color: Theme.accent.opacity(0.35), radius: 30, y: 10)
                .accessibilityHidden(true)
                .padding(.bottom, 28)
            Text("Solo conoces a alguien cuando lo has visto.")
                .font(.kith(.largeTitle).weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
            Text("Tu agente encuentra a quien te aporta. Quedáis a ciegas. La conexión solo existe cuando os veis.")
                .font(.kith(.body))
                .foregroundStyle(Theme.textSecondary)
                .padding(.top, 12)
            Spacer(minLength: 24)
            DemoBanner().padding(.bottom, 12)
            SignInWithAppleButton(.continue) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                handle(result)
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: Theme.buttonHeight)
            .clipShape(.capsule)
            .disabled(loading)

            Button {
                Task { await entrarDemo() }
            } label: {
                if loading { ProgressView() } else { Text("Entrar como persona de demo") }
            }
            .buttonStyle(.kithSecondary)
            .padding(.top, 12)
            .disabled(loading)

            Text("Importaremos tu perfil profesional con Nova")
                .font(.kith(.footnote))
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
        }
        .kithFondo(.bienvenida)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
    }

    private func handle(_ result: Result<ASAuthorization, any Error>) {
        switch result {
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential else { return }
            let user = credential.user
            let nombre = [credential.fullName?.givenName, credential.fullName?.familyName]
                .compactMap { $0 }.joined(separator: " ")
            let email = credential.email
            Task { await alta(appleUser: user, nombre: nombre, email: email) }
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code == .canceled { return }
            app.errorMessage = "No se ha podido entrar con Apple. Prueba con la persona de demo."
        }
    }

    private func alta(appleUser: String, nombre: String, email: String?) async {
        loading = true
        defer { loading = false }
        let novaPerfil = nombre.isEmpty ? nil : nombre
        if let sesion = await app.intentar({ try await $0.alta(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: novaPerfil) }) {
            app.guardarSesion(sesion)
            app.paso = .perfil
        }
    }

    private func entrarDemo() async {
        loading = true
        defer { loading = false }
        if let sesion = await app.intentar({ try await $0.entrarDemo(personaId: DemoData.personaDemoId) }) {
            app.guardarSesion(sesion)
            app.paso = .perfil
        }
    }
}
