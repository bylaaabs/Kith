import AuthenticationServices
import SwiftUI

/// 01 Bienvenida.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @State private var loading = false
    @State private var aparecido = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            KithWordmark()
                .padding(.top, 8)
                .entradaSuave(aparecido, orden: 0)
            Spacer(minLength: 24)
            AnillosBienvenida(visible: aparecido)
                .padding(.bottom, 24)
                .entradaSuave(aparecido, orden: 1)
            Text("Solo conoces a alguien cuando lo has visto.")
                .font(.largeTitle.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
                .entradaSuave(aparecido, orden: 2)
            Text("Tu agente encuentra a quien te aporta. Quedáis a ciegas. La conexión solo existe cuando os veis.")
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .padding(.top, 12)
                .entradaSuave(aparecido, orden: 3)
            Spacer(minLength: 24)
            Group {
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
            }
            .entradaSuave(aparecido, orden: 4)

            Button {
                Task { await entrarDemo() }
            } label: {
                if loading { ProgressView() } else { Text("Entrar como persona de demo") }
            }
            .buttonStyle(SoftPressStyle(base: .kithSecondary))
            .padding(.top, 12)
            .disabled(loading)
            .animation(.smooth(duration: 0.2), value: loading)
            .entradaSuave(aparecido, orden: 5)

            Text("Importaremos tu perfil profesional con Nova")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .entradaSuave(aparecido, orden: 6)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .transicionPaso()
        .onAppear {
            aparecido = true
            Haptics.vieneDeBienvenida = true
        }
        // Soltar el botón lanza la entrada: medio. El hundido (ligero) lo pone el estilo del botón.
        .sensoryFeedback(Haptics.confirmar, trigger: loading) { _, cargando in cargando }
        // Falla la entrada (aparece la alerta).
        .sensoryFeedback(.error, trigger: app.errorMessage) { antes, ahora in antes == nil && ahora != nil }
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

/// Los dos anillos: entran separados, se acercan hasta solaparse y luego respiran muy despacio.
private struct AnillosBienvenida: View {
    let visible: Bool
    @State private var juntos = false
    @State private var contacto = false
    @State private var respira = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let separacion: CGFloat = juntos ? 0 : 18
        let acerca: CGFloat = respira ? 2 : 0
        HStack(spacing: -14) {
            Circle().fill(Theme.surface2).frame(width: 56, height: 56)
                .offset(x: -separacion + acerca)
            Circle().fill(Theme.accent).frame(width: 56, height: 56)
                .offset(x: separacion - acerca)
                .scaleEffect(respira ? 1.03 : 1)
        }
        .accessibilityHidden(true)
        .sensoryFeedback(Haptics.anillosAsentados, trigger: contacto) { _, ahora in ahora }
        .task(id: visible) {
            guard visible, !juntos else { return }
            if reduceMotion {
                juntos = true
                return
            }
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.spring(duration: 0.9, bounce: 0.12)) { juntos = true }
            // Tick suave cuando los anillos se tocan, no al final del muelle.
            try? await Task.sleep(for: .milliseconds(420))
            contacto = true
            try? await Task.sleep(for: .milliseconds(480))
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { respira = true }
        }
    }
}
