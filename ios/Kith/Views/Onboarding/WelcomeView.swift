import AuthenticationServices
import SwiftUI

/// "Empezar otra carta" con una cuenta ya completa: el alta no debe mandarte directa a las pestañas.
enum InicioAlta {
    static var otraCarta = false
}

/// 01 Bienvenida. La Dynamic Island se abre y "imprime" el sobre de la marca, que cae al centro y se posa.
/// En iPhone con muesca sale de debajo de la muesca; sin ninguna (SE) cae desde arriba. Un toque salta la animación.
/// Al pulsar "Escribir mi carta" la carta asoma del sobre y entra la primera pregunta.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var aparecido = false
    @State private var salida = false
    @State private var hueco: CGRect = .zero
    @State private var arrancado = false
    @State private var saltado = false
    /// Cuenta ya completa en este iPhone: "Seguir como…".
    @State private var cuentaLista: Usuario?
    @State private var pidiendoCuenta = false

    // Movimiento del sobre
    @State private var abre = 0.0
    @State private var detalle = 0.0
    @State private var escala: CGFloat = 0.45
    @State private var desplaza: CGFloat = -1000
    @State private var inclinacion = 0.0
    @State private var sobreVisible = false
    @State private var recorte = true
    @State private var islaAbierta = false
    @State private var g1 = 0
    @State private var g2 = 0

    private let ancho: CGFloat = 290
    private var alto: CGFloat { ancho * 9 / 14 }
    private static let espacio = "bienvenida"

    var body: some View {
        // Los márgenes seguros se leen fuera; el contenido ocupa toda la pantalla para que el sobre salga de la isla.
        GeometryReader { fuera in cuerpo(arriba: fuera.safeAreaInsets.top, abajo: fuera.safeAreaInsets.bottom).ignoresSafeArea() }
            .preferredColorScheme(.light)
            .transition(.opacity)
            .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
            .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
            .sensoryFeedback(.error, trigger: app.errorMessage) { antes, ahora in antes == nil && ahora != nil }
            .task { await buscarCuenta() }
            .sheet(isPresented: $pidiendoCuenta) { CuentaExistente() }
    }

    private func cuerpo(arriba: CGFloat, abajo: CGFloat) -> some View {
        GeometryReader { geo in
            let isla = IslaGeometria.actual(ancho: geo.size.width)
            ZStack {
                FondoKith(fondo: .bienvenida)
                contenido
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, arriba)
                    .padding(.bottom, abajo + 8)
                    .opacity(salida ? 0 : 1)
                    .animation(.smooth(duration: 0.3), value: salida)
                capaSobre(isla: isla)
                if !reduceMotion { islaViva(isla) }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .coordinateSpace(.named(Self.espacio))
            .contentShape(.rect)
            .onTapGesture { if !aparecido, arrancado { saltar() } }
            .task(id: hueco) { await entrada(isla: isla) }
        }
    }

    // MARK: Piezas

    private var contenido: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 20)
            // Reserva el sitio del sobre, que se pinta en otra capa para poder salir de la isla.
            Color.clear
                .frame(width: ancho, height: alto)
                .frame(maxWidth: .infinity)
                .padding(.top, 36)
                .background(GeometryReader { g in
                    Color.clear.onAppear { fijarHueco(g) }
                        .onChange(of: g.frame(in: .named(Self.espacio))) { _, _ in fijarHueco(g) }
                })
            Spacer(minLength: 20)
            if cuentaLista != nil {
                Text("Hola de nuevo.")
                    .font(.kithDisplay(22, .bold, relativeTo: .title2))
                    .foregroundStyle(Color.white)
                    .padding(.bottom, 6)
                    .entradaSuave(aparecido, orden: 0)
            }
            Text("No sabrás con quién. Sabrás por qué.")
                .font(.kithDisplay(36, .heavy, relativeTo: .largeTitle))
                .tracking(-0.9)
                .foregroundStyle(Color.white)
                .shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 4)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .entradaSuave(aparecido, orden: 1)
            Text("Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar.")
                .font(.kithTexto(17, .semibold, relativeTo: .body))
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
                .entradaSuave(aparecido, orden: 2)
            Spacer(minLength: 20)
            Button {
                if cuentaLista != nil {
                    Haptics.confirmarAhora()
                    app.paso = .listo
                } else {
                    Task { await abrirYContinuar { app.paso = .alta } }
                }
            } label: {
                Text(cuentaLista.map { "Seguir como \(primerNombre($0))" } ?? "Escribir mi carta")
            }
            .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            .disabled(!aparecido || salida)
            .entradaSuave(aparecido, orden: 3)

            Button {
                if cuentaLista != nil {
                    InicioAlta.otraCarta = true
                    Task { await abrirYContinuar { app.paso = .alta } }
                } else {
                    pidiendoCuenta = true
                }
            } label: {
                Text(cuentaLista == nil ? "Ya tengo cuenta" : "Empezar otra carta")
                    .font(.kith(.headline))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    .contentShape(.rect)
            }
            .buttonStyle(.softPlain)
            .disabled(!aparecido || salida)
            .padding(.top, 6)
            .entradaSuave(aparecido, orden: 4)
        }
    }

    private func primerNombre(_ u: Usuario) -> String {
        u.nombre.split(separator: " ").first.map(String.init) ?? u.nombre
    }

    /// El sobre, en una capa a pantalla completa: recortado por la línea de la isla (o la muesca) mientras se imprime.
    private func capaSobre(isla: IslaGeometria) -> some View {
        ZStack {
            SobreView(ancho: ancho, abre: abre, detalle: detalle, inclinacion: inclinacion)
                .scaleEffect(escala, anchor: .top)
                .position(x: hueco.midX, y: hueco.minY + alto / 2 + desplaza)
                .opacity(sobreVisible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .mask(alignment: .top) {
            Rectangle().padding(.top, recorte && !reduceMotion ? isla.corte : 0)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Cápsula negra sobre la Dynamic Island: anclada arriba, se abre hacia abajo y a los lados (no es un zoom).
    /// Mide 128×38 en reposo para tapar siempre la isla de verdad. En muesca y SE no se pinta nada.
    @ViewBuilder private func islaViva(_ isla: IslaGeometria) -> some View {
        if case .isla(let r) = isla {
            let w: CGFloat = islaAbierta ? 184 : 128
            let h: CGFloat = islaAbierta ? 46 : 38
            Capsule().fill(Theme.isla)
                .frame(width: w, height: h)
                .position(x: r.midX, y: r.minY - 0.5 + h / 2)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func fijarHueco(_ g: GeometryProxy) {
        let f = g.frame(in: .named(Self.espacio))
        if abs(f.minY - hueco.minY) > 0.5 || abs(f.midX - hueco.midX) > 0.5 { hueco = f }
    }

    // MARK: Cuenta existente

    /// Hay token en el Llavero: si la cuenta ya tiene carta, se ofrece seguir con un toque. Si falla, bienvenida normal.
    private func buscarCuenta() async {
        guard app.token != nil, !app.sinServidor else { return }
        if app.usuario == nil { app.usuario = await app.intentar(silencioso: true) { try await $0.yo() } }
        if let u = app.usuario, !u.busca.isEmpty {
            withAnimation(.smooth(duration: 0.3)) { cuentaLista = u }
        }
    }

    // MARK: Secuencia de entrada

    private func entrada(isla: IslaGeometria) async {
        guard hueco != .zero, !arrancado else { return }
        arrancado = true
        if reduceMotion {
            escala = 1; desplaza = 0; detalle = 1; recorte = false; inclinacion = -2
            withAnimation(.easeOut(duration: 0.4)) { sobreVisible = true; aparecido = true }
            return
        }
        // Escondido del todo por encima del corte (o de la pantalla, sin isla).
        if case .ninguna = isla {
            escala = 1
            desplaza = -(hueco.minY + alto)
        } else {
            desplaza = isla.corte - alto * 0.45 - hueco.minY
        }
        // 1. La isla se abre.
        guard await esperar(150) else { return }
        withAnimation(Theme.Motion.isla) { islaAbierta = true }
        g1 += 1
        // 2. El sobre se imprime por debajo de ella: el canto queda escondido bajo el negro, sin franja azul.
        guard await esperar(250) else { return }
        sobreVisible = true
        if case .ninguna = isla {
            recorte = false
            withAnimation(Theme.Motion.posar) { desplaza = 0; inclinacion = -2 }
        } else {
            PatronAnillos.shared.imprimir(duracion: 0.75)
            withAnimation(.easeOut(duration: 0.75)) { desplaza = isla.corte - hueco.minY }
        }
        // 3. Se suelta y se posa en el centro con un muelle.
        guard await esperar(800) else { return }
        recorte = false
        withAnimation(Theme.Motion.posar) { desplaza = 0; escala = 1; inclinacion = -2 }
        guard await esperar(150) else { return }
        withAnimation(Theme.Motion.isla) { islaAbierta = false }
        // 4. Aterriza: golpe medio y se revela.
        guard await esperar(400) else { return }
        g2 += 1
        withAnimation(.easeOut(duration: 0.45)) { detalle = 1 }
        guard await esperar(200) else { return }
        aparecido = true
        #if DEBUG
        // Solo para capturas: `-kithAutoDemo 1` pulsa "Escribir mi carta" a los 1,5 s.
        if UserDefaults.standard.string(forKey: "kithAutoDemo") == "1" {
            try? await Task.sleep(for: .milliseconds(1500))
            await abrirYContinuar { app.paso = .alta }
        }
        #endif
    }

    /// Espera y dice si hay que seguir (no se ha saltado la animación ni se ha cancelado).
    private func esperar(_ ms: Int) async -> Bool {
        try? await Task.sleep(for: .milliseconds(ms))
        return !Task.isCancelled && !saltado
    }

    /// Un toque durante la animación la lleva al final.
    private func saltar() {
        saltado = true
        var t = Transaction(animation: nil)
        t.disablesAnimations = true
        withTransaction(t) {
            sobreVisible = true; recorte = false; desplaza = 0; escala = 1; inclinacion = -2
            detalle = 1; islaAbierta = false
        }
        aparecido = true
    }

    /// La carta asoma del sobre, el sobre se va y entra la primera pregunta (~0,7 s).
    private func abrirYContinuar(_ ir: @escaping () -> Void) async {
        guard !salida else { return }
        salida = true
        Haptics.confirmarAhora()
        if reduceMotion { ir(); return }
        withAnimation(.spring(duration: 0.6, bounce: 0.2)) { abre = 1 }
        try? await Task.sleep(for: .milliseconds(420))
        g2 += 1
        withAnimation(.easeIn(duration: 0.25)) { escala = 0.92; sobreVisible = false }
        try? await Task.sleep(for: .milliseconds(260))
        ir()
    }
}

/// "Ya tengo cuenta" sin sesión en este iPhone: se entra con la misma cuenta de Apple.
private struct CuentaExistente: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var trabajando = false

    var body: some View {
        ZStack {
            FondoKith(fondo: .bienvenida)
            VStack(alignment: .leading, spacing: 10) {
                Text("Bienvenido de vuelta.")
                    .font(.kithDisplay(26, .heavy, relativeTo: .title))
                    .foregroundStyle(Color.white)
                    .accessibilityAddTraits(.isHeader)
                Text("Entra con la misma cuenta de Apple.")
                    .font(.kithTexto(17, .semibold, relativeTo: .body))
                    .foregroundStyle(Color.white)
                Spacer(minLength: 16)
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    Task { await entrar(result) }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: Theme.buttonHeight)
                .clipShape(.capsule)
                .disabled(trabajando)
                .opacity(trabajando ? 0.6 : 1)
            }
            .padding(Theme.margin)
            .padding(.top, 12)
        }
        .presentationDetents([.height(300)])
        .presentationBackground(Theme.azul)
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.light)
    }

    private func entrar(_ result: Result<ASAuthorization, any Error>) async {
        switch result {
        case .success(let auth):
            guard let c = auth.credential as? ASAuthorizationAppleIDCredential else { return }
            let user = c.user
            let email = c.email
            let nombre = [c.fullName?.givenName, c.fullName?.familyName].compactMap { $0 }.joined(separator: " ")
            let token = c.identityToken.flatMap { String(data: $0, encoding: .utf8) }
            trabajando = true
            defer { trabajando = false }
            guard let s = await app.intentar({ try await $0.alta(appleUser: user, nombre: nombre, email: email, novaPerfil: nil, identityToken: token) })
            else { return }
            app.guardarSesion(s)
            dismiss()
            app.paso = s.usuario.busca.isEmpty ? .alta : .listo
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code == .canceled { return }
            app.errorMessage = "No hemos podido entrar. Prueba otra vez."
        }
    }
}
