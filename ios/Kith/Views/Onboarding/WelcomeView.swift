import AuthenticationServices
import SwiftUI

/// 01 Bienvenida. El sobre de la marca sale "impreso" por debajo de la Dynamic Island, cae al centro con muelle y se revela.
/// Al elegir cómo entrar, la solapa se abre y la carta sube hacia la tarjeta del primer paso.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var loading = false
    @State private var aparecido = false
    @State private var salida = false
    @State private var hueco: CGRect = .zero
    @State private var arrancado = false

    // Movimiento del sobre
    @State private var abre = 0.0
    @State private var detalle = 0.0
    @State private var escala: CGFloat = 0.45
    @State private var desplaza: CGFloat = -400
    @State private var giro = 0.0
    @State private var sobreVisible = false
    @State private var recorte = true
    @State private var islaGrande = false
    @State private var g1 = 0
    @State private var g2 = 0

    private let ancho: CGFloat = 290
    private var alto: CGFloat { ancho * 9 / 14 }

    var body: some View {
        // Los márgenes seguros se leen fuera; el contenido ocupa toda la pantalla para que el sobre salga de la isla.
        GeometryReader { fuera in cuerpo(arriba: fuera.safeAreaInsets.top, abajo: fuera.safeAreaInsets.bottom).ignoresSafeArea() }
            .preferredColorScheme(.light)
            .transition(.opacity)
            .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
            .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
            .sensoryFeedback(.error, trigger: app.errorMessage) { antes, ahora in antes == nil && ahora != nil }
    }

    private func cuerpo(arriba: CGFloat, abajo: CGFloat) -> some View {
        GeometryReader { geo in
            let islaY = max(8, arriba - 48)
            let islaAbajo = islaY + 37 * 1.3 + 2
            ZStack {
                Theme.azul
                contenido
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, arriba)
                    .padding(.bottom, abajo + 8)
                    .opacity(salida ? 0 : 1)
                    .animation(.smooth(duration: 0.3), value: salida)
                capaSobre(islaAbajo: islaAbajo)
                if !reduceMotion { isla(y: islaY) }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .task(id: hueco) { await entrada(islaAbajo: islaAbajo) }
        }
    }

    // MARK: Piezas

    private var contenido: some View {
        VStack(alignment: .leading, spacing: 0) {
            KithWordmark(tinta: Theme.noche)
                .padding(.top, 8)
                .entradaSuave(aparecido, orden: 0)
            Spacer(minLength: 12)
            // Reserva el sitio del sobre, que se pinta en otra capa para poder salir de la isla.
            Color.clear
                .frame(width: ancho, height: alto)
                .frame(maxWidth: .infinity)
                .padding(.top, 36)
                .background(GeometryReader { g in
                    Color.clear.onAppear { fijarHueco(g) }.onChange(of: g.frame(in: .global)) { _, _ in fijarHueco(g) }
                })
            Spacer(minLength: 20)
            Text("No sabrás con quién. Sabrás por qué.")
                .font(.kithDisplay(36, .heavy, relativeTo: .largeTitle))
                .tracking(-0.9)
                .foregroundStyle(Theme.noche)
                .fixedSize(horizontal: false, vertical: true)
                .entradaSuave(aparecido, orden: 1)
            Text("Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar.")
                .font(.kithTexto(17, .regular, relativeTo: .body))
                .foregroundStyle(Theme.noche)
                .padding(.top, 10)
                .entradaSuave(aparecido, orden: 2)
            Spacer(minLength: 20)
            SignInWithAppleButton(.continue) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                handle(result)
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: Theme.buttonHeight)
            .clipShape(.capsule)
            .disabled(loading || !aparecido)
            .entradaSuave(aparecido, orden: 3)

            Button {
                Haptics.confirmarAhora()
                Task { await abrirYContinuar { app.paso = .alta } }
            } label: {
                Text("Entrar con la demo")
            }
            .buttonStyle(SoftPressStyle(base: BotonSobreAzul()))
            .padding(.top, 10)
            .disabled(loading || !aparecido)
            .entradaSuave(aparecido, orden: 4)
        }
    }

    /// El sobre, en una capa a pantalla completa: recortado por debajo de la isla mientras se imprime.
    private func capaSobre(islaAbajo: CGFloat) -> some View {
        ZStack {
            SobreView(ancho: ancho, abre: abre, detalle: detalle) {
                Text("Te ha tocado un café.")
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.noche)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.horizontal, 18).padding(.top, 14)
            }
            .scaleEffect(escala, anchor: .top)
            .rotationEffect(.degrees(giro))
            .position(x: hueco.midX, y: hueco.minY + alto / 2 + desplaza)
            .opacity(sobreVisible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .mask(alignment: .top) {
            Rectangle().padding(.top, recorte && !reduceMotion ? islaAbajo : 0)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Cápsula negra exacta sobre la Dynamic Island (126×37): se agranda con muelle y vuelve a su tamaño.
    private func isla(y: CGFloat) -> some View {
        Capsule().fill(Color.black)
            .frame(width: 126, height: 37)
            .scaleEffect(islaGrande ? 1.3 : 1, anchor: .top)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func fijarHueco(_ g: GeometryProxy) {
        let f = g.frame(in: .global)
        if abs(f.minY - hueco.minY) > 0.5 || abs(f.midX - hueco.midX) > 0.5 { hueco = f }
    }

    // MARK: Secuencia de entrada

    private func entrada(islaAbajo: CGFloat) async {
        guard hueco != .zero, !arrancado else { return }
        arrancado = true
        let islaDesplaza = islaAbajo - hueco.minY - alto * 0.45 - 4
        if reduceMotion {
            escala = 1; desplaza = 0; detalle = 1; recorte = false
            withAnimation(.easeOut(duration: 0.4)) { sobreVisible = true; aparecido = true }
            return
        }
        desplaza = islaDesplaza
        try? await Task.sleep(for: .milliseconds(250))
        // 1. La isla se agranda.
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { islaGrande = true }
        g1 += 1
        try? await Task.sleep(for: .milliseconds(380))
        // 2. El sobre se imprime hacia abajo.
        sobreVisible = true
        PatronAnillos.shared.imprimir(duracion: 1.1)
        withAnimation(.easeInOut(duration: 1.1)) { desplaza = islaDesplaza + alto * 0.45 + 24 }
        try? await Task.sleep(for: .milliseconds(1200))
        // 3. Se suelta y cae al centro con muelle, girando y bamboleando.
        recorte = false
        giro = 7
        withAnimation(.spring(duration: 0.8, bounce: 0.35)) { desplaza = 0; escala = 1 }
        withAnimation(.spring(duration: 1.0, bounce: 0.55)) { giro = 0 }
        try? await Task.sleep(for: .milliseconds(330))
        g2 += 1
        withAnimation(.spring(duration: 0.4, bounce: 0.3)) { islaGrande = false }
        try? await Task.sleep(for: .milliseconds(500))
        // 4. Se revela: de lavado a nítido, y entran titular y botones.
        withAnimation(.easeOut(duration: 0.8)) { detalle = 1 }
        try? await Task.sleep(for: .milliseconds(450))
        aparecido = true
        #if DEBUG
        // Solo para capturas: `-kithAutoDemo 1` pulsa "Entrar con la demo" a los 1,5 s.
        if UserDefaults.standard.string(forKey: "kithAutoDemo") == "1" {
            try? await Task.sleep(for: .milliseconds(1500))
            await abrirYContinuar { app.paso = .alta }
        }
        #endif
    }

    /// La solapa se abre y la carta sube hacia la tarjeta del primer paso.
    private func abrirYContinuar(_ ir: @escaping () -> Void) async {
        guard !salida else { return }
        salida = true
        g1 += 1
        if reduceMotion { ir(); return }
        withAnimation(.timingCurve(0.3, 0, 0.2, 1, duration: 0.8)) { abre = 1 }
        try? await Task.sleep(for: .milliseconds(450))
        g2 += 1
        try? await Task.sleep(for: .milliseconds(450))
        ir()
    }

    // MARK: Entrar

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
            await abrirYContinuar { app.paso = .alta }
        }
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
