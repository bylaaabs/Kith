import AuthenticationServices
import SwiftUI

/// Entrada al alta: si hay sesión guardada pide la cuenta; si ya está completa entra directa. Nunca se queda cargando.
struct AltaRaiz: View {
    @Environment(AppModel.self) private var app
    @State private var cargado = false

    var body: some View {
        Group {
            if cargado {
                AltaView(tieneSesion: app.token != nil && app.usuario != nil, usuario: app.usuario)
            } else {
                CargandoCuenta()
            }
        }
        .task {
            guard !cargado else { return }
            if app.token != nil, app.usuario == nil {
                app.usuario = await app.intentar(silencioso: true) { try await $0.yo() }
            }
            // Cuenta completa: a las pestañas (salvo que se haya pedido empezar otra carta en la bienvenida).
            if app.token != nil, app.usuario?.busca.isEmpty == false, !InicioAlta.otraCarta {
                app.paso = .listo
            }
            InicioAlta.otraCarta = false
            cargado = true
        }
    }
}

/// El símbolo de la marca respira mientras se abre la cuenta.
private struct CargandoCuenta: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var respira = false

    var body: some View {
        ZStack {
            FondoKith(fondo: .bienvenida)
            VStack(spacing: 18) {
                KithArtwork(mark: .symbol).fill(Color.white)
                    .frame(width: 56, height: 60)
                    .scaleEffect(respira ? 1.06 : 1)
                    .accessibilityHidden(true)
                Text("Abriendo tu cuenta…")
                    .font(.kithTexto(17, .semibold, relativeTo: .body))
                    .foregroundStyle(Color.white)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { respira = true }
        }
    }
}

/// Una pregunta por pantalla, en blanco sobre el azul: un toque elige y la pantalla pasa sola.
struct AltaView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Con VoiceOver no se pasa solo: se usa el botón.
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var modelo: AltaModel
    @State private var enviando = false
    @State private var trabajando = false
    @State private var cartaFase: CartaFase = .reposo
    @State private var adelante = 0
    @State private var atras = 0
    @State private var autoPaso: Task<Void, Never>?
    /// Cuenta atrás visible de busca/ofrece: cada reinicio cambia el id de la línea que se vacía.
    @State private var cuentaAtras = 0
    @State private var contando = false
    /// La carta ya se ha escrito entera (sello posado).
    @State private var cartaLista = false
    @State private var envioAuto: Task<Void, Never>?
    @GestureState(resetTransaction: Transaction(animation: Theme.Motion.paso)) private var arrastre: CGFloat = 0

    enum CartaFase: Equatable { case reposo, saliendo(adelante: Bool), entrando(adelante: Bool) }

    init(tieneSesion: Bool, usuario: Usuario?) {
        _modelo = State(initialValue: AltaModel(tieneSesion: tieneSesion, usuario: usuario))
    }

    var body: some View {
        ZStack {
            FondoKith(fondo: .bienvenida)
            if enviando {
                EnvioView(modelo: modelo) { paso in
                    // Error del servidor en busca u ofrece: se vuelve a ese paso con el mensaje.
                    enviando = false
                    if let i = modelo.pasos.firstIndex(of: paso) { modelo.indice = i }
                }
                .transition(.opacity)
            } else {
                preguntas.transicionPaso()
            }
        }
        .preferredColorScheme(.light)
        .animation(.smooth(duration: 0.35), value: enviando)
        .modifier(VibracionesAlta(modelo: modelo, adelante: adelante, atras: atras))
        .onChange(of: modelo.indice) {
            envioAuto?.cancel()
            contando = false
            cartaLista = false
            if voiceOver {
                AccessibilityNotification.Announcement("Paso \(modelo.segmentosLlenos) de \(AltaModel.segmentos)").post()
            }
        }
        #if DEBUG
        .task { await preparacionDebug() }
        #endif
    }

    #if DEBUG
    /// Solo en DEBUG, para capturas: `-kithAltaIndice N` salta al paso N con respuestas de muestra; con N = 99 va al sobre final (demo).
    private func preparacionDebug() async {
        guard let n = Int(UserDefaults.standard.string(forKey: "kithAltaIndice") ?? ""), n >= 0 else { return }
        modelo.nombre = "Lucía Prado"
        modelo.rol = "Product manager"
        modelo.buscaElegidas = Array(OpcionesAlta.busca.prefix(2))
        modelo.buscaArea = n == 1 ? "" : "producto"
        modelo.ofreceElegidas = Array(OpcionesAlta.ofrece.prefix(1))
        modelo.ofreceDetalle = "apps móviles de consumo"
        modelo.reglaElegidas = [OpcionesAlta.regla[0]]
        if n >= 99 {
            if let sesion = await app.intentar({ try await $0.alta(appleUser: "demo-\(UUID().uuidString)", nombre: modelo.nombre, email: nil, novaPerfil: nil, identityToken: nil) }) {
                app.guardarSesion(sesion)
            }
            enviando = true
        } else if n >= modelo.pasos.count {
            modelo.pedirNombre()
        } else {
            modelo.indice = n
        }
    }
    #endif

    // MARK: Preguntas

    private var preguntas: some View {
        VStack(spacing: 0) {
            cabecera.padding(.horizontal, Theme.margin).padding(.top, 8)
            ScrollViewReader { lector in
                ScrollView {
                    contenidoPaso
                        .id("arriba")
                        .padding(.horizontal, Theme.margin)
                        .padding(.top, 16).padding(.bottom, 16)
                        .modifier(MovimientoCarta(fase: cartaFase, reduceMotion: reduceMotion))
                        .offset(x: max(0, arrastre) * 0.6)
                        .opacity(1 - min(0.25, max(0, arrastre) / 600))
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollBounceBehavior(.basedOnSize)
                .modifier(BordeInferiorSuave())
                // Cada paso empieza arriba del todo: sin esto heredaba el desplazamiento del anterior.
                .onChange(of: modelo.indice) { lector.scrollTo("arriba", anchor: .top) }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { pie }
        .contentShape(.rect)
        // Deslizar desde el borde izquierdo vuelve atrás siguiendo el dedo. Avanzar es tocar.
        .simultaneousGesture(deslizarAtras)
    }

    private var deslizarAtras: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($arrastre) { g, estado, _ in
                guard g.startLocation.x < 32, modelo.indice > 0, !trabajando else { return }
                estado = g.translation.width
            }
            .onEnded { g in
                guard g.startLocation.x < 32, modelo.indice > 0, !trabajando else { return }
                guard g.translation.width > 80 || g.predictedEndTranslation.width > 160 else { return }
                autoPaso?.cancel()
                cerrarTeclado()
                Task { await moverse(adelante: false) }
            }
    }

    /// Un toque elige y la pantalla pasa sola. Otro toque antes de tiempo reinicia la cuenta; escribir la cancela.
    private func pasarSolo(en ms: Int, visible: Bool = false) {
        autoPaso?.cancel()
        contando = false
        guard !voiceOver, !modelo.escribiendoLibre else { return }
        if visible {
            cuentaAtras += 1
            contando = true
        }
        autoPaso = Task {
            try? await Task.sleep(for: .milliseconds(ms))
            guard !Task.isCancelled, modelo.puedeSeguir, !trabajando else { return }
            contando = false
            await seguir()
        }
    }

    private func escribiendo() {
        autoPaso?.cancel()
        withAnimation(.smooth(duration: 0.2)) { contando = false }
    }

    /// Lo que el paso ya tiene elegido antes de pasar: la barra lo suma como un trozo.
    private var parcial: Double {
        switch modelo.paso {
        case .rol: modelo.rolLimpio.isEmpty ? 0 : 1
        case .busca: Self.parcial(modelo.buscaElegidas.count + (modelo.otroLimpio.isEmpty ? 0 : 1))
        case .ofrece: Self.parcial(modelo.ofreceElegidas.count)
        case .area: modelo.areaLimpia.isEmpty ? 0 : 1
        case .regla: modelo.reglaElegidas.isEmpty ? 0 : 1
        case .carta, .nombre: 0
        }
    }

    private static func parcial(_ n: Int) -> Double { n == 0 ? 0 : (n == 1 ? 0.55 : 0.75) }

    private var cabecera: some View {
        HStack(spacing: 14) {
            if modelo.indice > 0 {
                Button {
                    cerrarTeclado()
                    autoPaso?.cancel()
                    Task { await moverse(adelante: false) }
                } label: {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                }
                .buttonStyle(.softPlain)
                .disabled(trabajando)
                .accessibilityLabel("Volver al paso anterior")
                .transition(.opacity.combined(with: .move(edge: .leading)))
            }
            BarraAlta(progreso: modelo.progreso(parcial: parcial), ultimo: modelo.esUltimoPaso, llenos: modelo.segmentosLlenos)
        }
        .frame(minHeight: Theme.minTouch)
        .foregroundStyle(Color.white)
        .animation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.paso, value: modelo.indice > 0)
    }

    @ViewBuilder private var contenidoPaso: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch modelo.paso {
            case .nombre: PasoNombre(modelo: modelo)
            case .carta: PasoCarta(modelo: modelo, tieneSesion: app.token != nil, onLista: cartaEscrita)
            case .rol: PasoRol(modelo: modelo, listo: { pasarSolo(en: Theme.Motion.autoUnico) })
            case .busca: PasoOpciones(modelo: modelo, paso: .busca, tocado: { pasarSolo(en: Theme.Motion.autoMultiple, visible: true) }, escribiendo: escribiendo)
            case .area: PasoArea(modelo: modelo, listo: { pasarSolo(en: Theme.Motion.autoUnico) })
            case .ofrece: PasoOpciones(modelo: modelo, paso: .ofrece, tocado: { pasarSolo(en: Theme.Motion.autoMultiple, visible: true) }, escribiendo: escribiendo)
            case .regla: PasoRegla(modelo: modelo, listo: { pasarSolo(en: Theme.Motion.autoUnico) })
            }
            if (modelo.paso == .busca || modelo.paso == .ofrece) && contando {
                LineaSeguimos(ms: Theme.Motion.autoMultiple)
                    .id(cuentaAtras)
                    .padding(.top, 4)
                    .transition(.opacity)
            }
            if let error = modelo.errorPaso[modelo.paso] {
                Text(error)
                    .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Theme.noche.opacity(0.55), in: .capsule)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Escribir nunca mueve la pantalla.
        .onChange(of: modelo.buscaDetalle) { escribiendo() }
        .onChange(of: modelo.ofreceDetalle) { escribiendo() }
        .onChange(of: modelo.buscaOtro) { escribiendo() }
        .onChange(of: modelo.rol) { if modelo.escribiendoLibre { escribiendo() } }
    }

    /// El botón solo sale cuando hace falta: VoiceOver, el nombre de la demo o algo escrito a mano.
    private var necesitaBoton: Bool {
        if voiceOver { return modelo.paso != .carta || app.token != nil }
        switch modelo.paso {
        case .nombre: return true
        case .rol, .busca, .ofrece, .area: return modelo.escribiendoLibre
        case .regla, .carta: return false
        }
    }

    private var pie: some View {
        VStack(spacing: 8) {
            if modelo.paso == .carta, app.token == nil {
                if cartaLista {
                    VStack(spacing: 10) {
                        firmaApple
                        Button("Entrar con la demo") { Haptics.confirmarAhora(); Task { await moverse(adelante: true, demo: true) } }
                            .font(.kith(.headline))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 18)
                            .frame(minHeight: Theme.minTouch)
                            .background(Theme.veloSobreAzul, in: .capsule)
                            .buttonStyle(.softPlain)
                            .disabled(trabajando)
                    }
                    .transition(.opacity.combined(with: .offset(y: 12)))
                }
            } else if necesitaBoton {
                botonSeguir.transition(.opacity.combined(with: .offset(y: 12)))
            }
        }
        .padding(.horizontal, Theme.margin).padding(.top, 8).padding(.bottom, 8)
        .animation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.paso, value: necesitaBoton)
        .animation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.paso, value: cartaLista)
    }

    private var botonSeguir: some View {
        Button {
            cerrarTeclado()
            autoPaso?.cancel()
            Task { await seguir() }
        } label: {
            if trabajando { ProgressView().tint(.white) } else { Text(textoBoton) }
        }
        .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
        .disabled(!modelo.puedeSeguir || trabajando)
        .animation(.smooth(duration: 0.2), value: modelo.puedeSeguir)
    }

    /// El botón de Apple tal cual (su título y su tipografía los pone el sistema): tocarlo es firmar la carta.
    private var firmaApple: some View {
        SignInWithAppleButton(.continue) { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            Task { await firmarConApple(result) }
        }
        .signInWithAppleButtonStyle(.black)
        .frame(height: Theme.buttonHeight)
        .clipShape(.capsule)
        .disabled(trabajando)
    }

    private var textoBoton: String {
        switch modelo.paso {
        case .rol: "Seguir"
        case .busca: "Esto busco"
        case .area: "Seguir"
        case .ofrece: "Esto aporto"
        case .regla: "Ver mi carta"
        case .carta: "Enviar mi carta"
        case .nombre: "Firmar y enviar"
        }
    }

    // MARK: Movimiento entre pasos

    /// La carta se ha escrito: con sesión sale sola al medio segundo; sin sesión aparecen los botones de firmar.
    private func cartaEscrita() {
        cartaLista = true
        guard app.token != nil, !voiceOver else { return }
        envioAuto?.cancel()
        envioAuto = Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled, modelo.paso == .carta, !enviando else { return }
            Haptics.confirmarAhora()
            enviando = true
        }
    }

    private func seguir() async {
        guard modelo.puedeSeguir, !trabajando else { return }
        Haptics.confirmarAhora()
        switch modelo.paso {
        case .nombre:
            // La demo es una cuenta nueva con el nombre que se ha escrito.
            await firmar(appleUser: "demo-\(UUID().uuidString)", nombre: modelo.nombre.trimmingCharacters(in: .whitespacesAndNewlines), email: nil, identityToken: nil)
        case .carta:
            enviando = true  // la app se reabrió con sesión: solo falta mandar la carta
        default:
            await moverse(adelante: true)
        }
    }

    private func firmarConApple(_ result: Result<ASAuthorization, any Error>) async {
        switch result {
        case .success(let auth):
            guard let c = auth.credential as? ASAuthorizationAppleIDCredential else { return }
            let nombre = [c.fullName?.givenName, c.fullName?.familyName].compactMap { $0 }.joined(separator: " ")
            let identityToken = c.identityToken.flatMap { String(data: $0, encoding: .utf8) }
            await firmar(appleUser: c.user, nombre: nombre, email: c.email, identityToken: identityToken)
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code == .canceled { return }
            app.errorMessage = "No se ha podido firmar con Apple. Prueba con la demo."
        }
    }

    /// Primero la cuenta (`/api/alta`); el envío de la carta (`/api/perfil`) lo hace la pantalla final.
    private func firmar(appleUser: String, nombre: String, email: String?, identityToken: String?) async {
        trabajando = true
        defer { trabajando = false }
        guard let sesion = await app.intentar({ try await $0.alta(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: nombre.isEmpty ? nil : nombre, identityToken: identityToken) })
        else { return }
        app.guardarSesion(sesion)
        enviando = true
    }

    /// La pregunta sale hacia un lado y la siguiente entra desde el otro, con un muelle corto.
    private func moverse(adelante haciaDelante: Bool, demo: Bool = false) async {
        if !haciaDelante, modelo.indice == 0 { return }
        let cambiar = {
            if demo { modelo.pedirNombre() } else if haciaDelante { modelo.avanzar() } else { modelo.retroceder() }
            if haciaDelante { adelante += 1 } else { atras += 1 }
        }
        if reduceMotion { withAnimation(Theme.Motion.fundido) { cambiar() }; return }
        withAnimation(.easeIn(duration: 0.14)) { cartaFase = .saliendo(adelante: haciaDelante) }
        try? await Task.sleep(for: .milliseconds(150))
        withAnimation(Theme.Motion.barra) { cambiar() }
        var sinAnimar = Transaction(); sinAnimar.disablesAnimations = true
        withTransaction(sinAnimar) { cartaFase = .entrando(adelante: haciaDelante) }
        try? await Task.sleep(for: .milliseconds(20))
        withAnimation(Theme.Motion.paso) { cartaFase = .reposo }
    }
}

/// La pregunta se desliza 40 pt, se encoge un poco y se funde: solo transform y opacidad.
private struct MovimientoCarta: ViewModifier {
    let fase: AltaView.CartaFase
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let (x, opacidad): (CGFloat, Double) = switch fase {
        case .reposo: (0, 1)
        case .saliendo(let adelante): (adelante ? -40 : 40, 0)
        case .entrando(let adelante): (adelante ? 40 : -40, 0)
        }
        content
            .offset(x: reduceMotion ? 0 : x)
            .scaleEffect(reduceMotion || fase == .reposo ? 1 : 0.97)
            .opacity(opacidad)
    }
}

/// Las burbujas se ven hasta el borde de abajo: el contenido se difumina al llegar al pie en vez de una banda azul.
private struct BordeInferiorSuave: ViewModifier {
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.soft, for: .bottom)
        } else {
            content.mask(LinearGradient(stops: [.init(color: .black, location: 0.88), .init(color: .clear, location: 1)],
                                        startPoint: .top, endPoint: .bottom))
        }
    }
}

/// Línea blanca que se vacía mientras Kith espera otro toque en busca y ofrece: así se ve que seguimos solos.
private struct LineaSeguimos: View {
    let ms: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lleno = 1.0

    var body: some View {
        HStack(spacing: 10) {
            if !reduceMotion {
                GeometryReader { g in
                    Capsule().fill(Color.white.opacity(0.9))
                        .frame(width: g.size.width * lleno, height: 3)
                        .frame(maxHeight: .infinity)
                }
                .frame(height: 3)
            }
            Text("Seguimos…")
                .font(.kithDato(13, .bold, relativeTo: .footnote))
                .foregroundStyle(Color.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: Double(ms) / 1000)) { lleno = 0 }
        }
        .accessibilityHidden(true)
    }
}

/// Vibraciones del alta: elegir un chip (selección), pasar adelante (golpe suave) y volver (selección).
private struct VibracionesAlta: ViewModifier {
    let modelo: AltaModel
    let adelante: Int
    let atras: Int

    func body(content: Content) -> some View {
        let a = content.sensoryFeedback(Haptics.elegir, trigger: modelo.buscaElegidas) { (x: [OpcionAlta], y: [OpcionAlta]) in x != y }
        let b = a.sensoryFeedback(Haptics.elegir, trigger: modelo.ofreceElegidas) { (x: [OpcionAlta], y: [OpcionAlta]) in x != y }
        let c = b.sensoryFeedback(Haptics.elegir, trigger: modelo.reglaElegidas) { (x: [String], y: [String]) in x != y }
        let d = c.sensoryFeedback(Haptics.elegir, trigger: atras)
        return d.sensoryFeedback(Haptics.golpeSuave, trigger: adelante)
    }
}

/// Barra continua del alta: pista en velo noche, relleno blanco con punta brillante. Brilla un momento al completar un paso.
/// En la carta dice "Último paso" y se queda en el 90 %: el 100 % es el envío.
struct BarraAlta: View {
    let progreso: Double
    let ultimo: Bool
    /// Pasos completos (para el brillo y VoiceOver).
    var llenos: Int = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var brillo: CGFloat = 0

    var body: some View {
        HStack(spacing: 12) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.veloSobreAzul)
                    Capsule().fill(Color.white)
                        .frame(width: max(6, g.size.width * min(max(progreso, 0), 1)))
                        .shadow(color: .white.opacity(0.7), radius: 6 + brillo)
                }
            }
            .frame(height: 6)
            .animation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.barra, value: progreso)
            if ultimo {
                Text("Último paso")
                    .font(.kithDato(13, .bold, relativeTo: .footnote))
                    .foregroundStyle(Color.white)
                    .fixedSize()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .animation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.paso, value: ultimo)
        .onChange(of: llenos) { antes, ahora in
            guard ahora > antes, !reduceMotion else { return }
            Task {
                withAnimation(.easeOut(duration: 0.25)) { brillo = 8 }
                try? await Task.sleep(for: .milliseconds(250))
                withAnimation(.easeOut(duration: 0.35)) { brillo = 0 }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Progreso")
        .accessibilityValue("Paso \(llenos) de \(AltaModel.segmentos)")
    }
}

@MainActor func cerrarTeclado() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
