import AuthenticationServices
import SwiftUI

/// 01 Bienvenida: el sobre de la marca a sangre sobre azul. Al entrar se abre y la carta sube.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var loading = false
    @State private var aparecido = false
    @State private var abre = 0.0
    @State private var g1 = 0
    @State private var g2 = 0
    @State private var g3 = 0

    var body: some View {
        ZStack {
            Theme.azul.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                KithWordmark(tinta: Theme.noche)
                    .padding(.top, 8)
                    .entradaSuave(aparecido, orden: 0)
                Spacer(minLength: 12)
                SobreView(ancho: 290, abre: abre) {
                    Text("Te ha tocado un café.")
                        .font(.kithDisplay(17, .bold, relativeTo: .headline))
                        .foregroundStyle(Theme.noche)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(.horizontal, 18).padding(.top, 14)
                }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 36)
                    .entradaSuave(aparecido, orden: 1)
                Spacer(minLength: 20)
                Text("No sabrás con quién. Sabrás por qué.")
                    .font(.kithDisplay(36, .heavy, relativeTo: .largeTitle))
                    .tracking(-0.9)
                    .lineSpacing(-2)
                    .foregroundStyle(Theme.noche)
                    .fixedSize(horizontal: false, vertical: true)
                    .entradaSuave(aparecido, orden: 2)
                Text("Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar.")
                    .font(.kithTexto(17, .regular, relativeTo: .body))
                    .foregroundStyle(Theme.noche)
                    .padding(.top, 10)
                    .entradaSuave(aparecido, orden: 3)
                Spacer(minLength: 20)
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    handle(result)
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: Theme.buttonHeight)
                .clipShape(.capsule)
                .disabled(loading)
                .entradaSuave(aparecido, orden: 4)

                Button {
                    entrarDemo()
                } label: {
                    if loading { ProgressView().tint(Theme.noche) } else { Text("Entrar con la demo") }
                }
                .buttonStyle(SoftPressStyle(base: BotonSobreAzul()))
                .padding(.top, 10)
                .disabled(loading)
                .entradaSuave(aparecido, orden: 5)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 8)
        }
        .preferredColorScheme(.light)
        .transicionPaso()
        .onAppear { aparecido = true }
        .task { await abrirSobre() }
        .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
        .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
        .sensoryFeedback(Haptics.golpeSuave, trigger: g3)
        .sensoryFeedback(.error, trigger: app.errorMessage) { antes, ahora in antes == nil && ahora != nil }
    }

    /// Tres golpes suaves: la solapa se levanta, llega al tope y la carta sube.
    private func abrirSobre() async {
        guard !reduceMotion else { abre = 1; return }
        try? await Task.sleep(for: .milliseconds(900))
        g1 += 1
        withAnimation(.timingCurve(0.3, 0, 0.2, 1, duration: 1.5)) { abre = 1 }
        try? await Task.sleep(for: .milliseconds(380))
        g2 += 1
        try? await Task.sleep(for: .milliseconds(600))
        g3 += 1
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
            app.errorMessage = "No se ha podido entrar con Apple. Prueba con la demo."
        }
    }

    private func alta(appleUser: String, nombre: String, email: String?) async {
        loading = true
        defer { loading = false }
        let novaPerfil = nombre.isEmpty ? nil : nombre
        if let sesion = await app.intentar({ try await $0.alta(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: novaPerfil) }) {
            app.guardarSesion(sesion)
            app.paso = .alta
        }
    }

    /// La demo es una cuenta nueva: no hay sesión hasta que dice su nombre en el primer paso del alta.
    private func entrarDemo() {
        Haptics.confirmarAhora()
        app.paso = .alta
    }
}

/// Botón blanco con texto noche para ir sobre el azul.
private struct BotonSobreAzul: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.noche)
            .background(Color.white, in: .capsule)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(.capsule)
    }
}
