import SwiftUI

/// Entrada al alta: espera al usuario si hay sesión guardada (la app se reabrió a medias) y arranca el flujo.
struct AltaRaiz: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if app.token != nil, app.usuario == nil {
            ZStack {
                Theme.azul.ignoresSafeArea()
                ProgressView().tint(Theme.noche)
            }
            .task { app.usuario = await app.intentar { try await $0.yo() } }
        } else {
            AltaView(tieneSesion: app.token != nil, usuario: app.usuario)
        }
    }
}

/// Una pregunta por pantalla, sobre azul: la carta blanca se desliza de un paso al siguiente.
struct AltaView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var modelo: AltaModel
    @State private var enviando = false
    @State private var trabajando = false
    @State private var cartaFase: CartaFase = .reposo
    @State private var toques = 0

    enum CartaFase: Equatable { case reposo, saliendo(adelante: Bool), entrando(adelante: Bool) }

    init(tieneSesion: Bool, usuario: Usuario?) {
        _modelo = State(initialValue: AltaModel(tieneSesion: tieneSesion, usuario: usuario))
    }

    var body: some View {
        ZStack {
            Theme.azul.ignoresSafeArea()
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
        .sensoryFeedback(Haptics.elegir, trigger: modelo.buscaElegidas) { $0 != $1 }
        .sensoryFeedback(Haptics.elegir, trigger: modelo.ofreceElegidas) { $0 != $1 }
        .sensoryFeedback(Haptics.elegir, trigger: modelo.reglaElegidas) { $0 != $1 }
        .sensoryFeedback(Haptics.golpeSuave, trigger: toques)
        #if DEBUG
        .task { await preparacionDebug() }
        #endif
    }

    #if DEBUG
    /// Solo en DEBUG, para capturas: `-kithAltaIndice N` salta al paso N (con respuestas de muestra) y con N = nº de pasos va al sobre final.
    private func preparacionDebug() async {
        guard let n = Int(UserDefaults.standard.string(forKey: "kithAltaIndice") ?? ""), n > 0 else { return }
        modelo.nombre = "Lucía Prado"
        modelo.rol = "Product manager"
        modelo.buscaElegidas = Array(OpcionesAlta.busca.prefix(2))
        modelo.ofreceElegidas = Array(OpcionesAlta.ofrece.prefix(1))
        modelo.ofreceDetalle = "apps móviles de consumo"
        modelo.reglaElegidas = [OpcionesAlta.regla[0]]
        if modelo.pasos.first == .nombre {
            if let sesion = await app.intentar({ try await $0.alta(appleUser: "demo-\(UUID().uuidString)", nombre: modelo.nombre, email: nil, novaPerfil: nil) }) {
                app.guardarSesion(sesion)
            }
        }
        if n >= modelo.pasos.count { enviando = true } else { modelo.indice = n }
    }
    #endif

    // MARK: Preguntas

    private var preguntas: some View {
        VStack(spacing: 0) {
            cabecera.padding(.horizontal, Theme.margin).padding(.top, 8)
            ScrollView {
                carta
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, 20).padding(.bottom, 24)
                    .modifier(MovimientoCarta(fase: cartaFase, reduceMotion: reduceMotion))
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { pie }
    }

    private var cabecera: some View {
        HStack(spacing: 14) {
            Button {
                cerrarTeclado()
                Task { await moverse(adelante: false) }
            } label: {
                Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
            }
            .buttonStyle(.softPlain)
            .opacity(modelo.indice > 0 ? 1 : 0)
            .disabled(modelo.indice == 0 || trabajando)
            .accessibilityLabel("Volver al paso anterior")
            ProgresoFino(valor: modelo.progreso)
            Text("\(modelo.indice + 1)/\(modelo.pasos.count)")
                .font(.kithDato(13, .medium, relativeTo: .footnote))
                .contentTransition(.numericText())
                .animation(.smooth, value: modelo.indice)
        }
        .foregroundStyle(Theme.noche)
    }

    @ViewBuilder private var carta: some View {
        VStack(alignment: .leading, spacing: 18) {
            switch modelo.paso {
            case .nombre: PasoNombre(modelo: modelo)
            case .perfil: PasoPerfilNova(modelo: modelo)
            case .rol: PasoRol(modelo: modelo)
            case .busca: PasoOpciones(modelo: modelo, paso: .busca)
            case .ofrece: PasoOpciones(modelo: modelo, paso: .ofrece)
            case .regla: PasoRegla(modelo: modelo)
            }
            if let error = modelo.errorPaso[modelo.paso] {
                Text(error)
                    .font(.kithTexto(15, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Color(hex: 0xB4231B))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Color.white, in: .rect(cornerRadius: 32))
    }

    private var pie: some View {
        VStack(spacing: 6) {
            Button {
                cerrarTeclado()
                Task { await seguir() }
            } label: {
                if trabajando { ProgressView().tint(.white) } else { Text(textoBoton) }
            }
            .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            .disabled(!modelo.puedeSeguir || trabajando)
            .animation(.smooth(duration: 0.2), value: modelo.puedeSeguir)

            if modelo.paso == .perfil {
                Button("Cambiar algo") { modelo.corregirPerfil(); Task { await moverse(adelante: true) } }
                    .font(.kith(.subheadline, .semibold))
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    .foregroundStyle(Theme.noche)
            } else if modelo.paso == .regla {
                Button("Prefiero no decirlo") { modelo.reglaElegidas = []; Task { await seguir() } }
                    .font(.kith(.subheadline, .semibold))
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    .foregroundStyle(Theme.noche)
            }
        }
        .padding(.horizontal, Theme.margin).padding(.top, 8).padding(.bottom, 8)
    }

    private var textoBoton: String {
        switch modelo.paso {
        case .nombre: "Empezar"
        case .perfil: "Es correcto"
        case .rol: "Esto soy"
        case .busca: "Esto busco"
        case .ofrece: "Esto aporto"
        case .regla: "Enviar mi carta"
        }
    }

    // MARK: Movimiento entre cartas

    private func seguir() async {
        guard modelo.puedeSeguir, !trabajando else { return }
        Haptics.confirmarAhora()
        if modelo.paso == .nombre {
            trabajando = true
            defer { trabajando = false }
            let nombre = modelo.nombre.trimmingCharacters(in: .whitespacesAndNewlines)
            // La demo es una cuenta nueva: hace el alta entera como cualquiera.
            guard let sesion = await app.intentar({ try await $0.alta(appleUser: "demo-\(UUID().uuidString)", nombre: nombre, email: nil, novaPerfil: nil) })
            else { return }
            app.guardarSesion(sesion)
        }
        if modelo.esUltimo {
            enviando = true
        } else {
            await moverse(adelante: true)
        }
    }

    /// La carta sale girando, se cambia el contenido y la siguiente entra desde el otro lado.
    private func moverse(adelante: Bool) async {
        if !adelante, modelo.indice == 0 { return }
        if reduceMotion {
            adelante ? modelo.avanzar() : modelo.retroceder()
            return
        }
        withAnimation(.easeIn(duration: 0.16)) { cartaFase = .saliendo(adelante: adelante) }
        try? await Task.sleep(for: .milliseconds(170))
        adelante ? modelo.avanzar() : modelo.retroceder()
        toques += 1
        var sinAnimar = Transaction(); sinAnimar.disablesAnimations = true
        withTransaction(sinAnimar) { cartaFase = .entrando(adelante: adelante) }
        try? await Task.sleep(for: .milliseconds(20))
        withAnimation(.spring(duration: 0.5, bounce: 0.2)) { cartaFase = .reposo }
    }
}

/// La carta se desliza y gira un poco sobre su eje: solo transform y opacidad.
private struct MovimientoCarta: ViewModifier {
    let fase: AltaView.CartaFase
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let (x, giro, opacidad): (CGFloat, Double, Double) = switch fase {
        case .reposo: (0, 0, 1)
        case .saliendo(let adelante): (adelante ? -70 : 70, adelante ? 14 : -14, 0)
        case .entrando(let adelante): (adelante ? 70 : -70, adelante ? -14 : 14, 0)
        }
        content
            .offset(x: reduceMotion ? 0 : x)
            .rotation3DEffect(.degrees(reduceMotion ? 0 : giro), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            .opacity(opacidad)
    }
}

/// Barra de progreso fina: noche sobre azul.
struct ProgresoFino: View {
    let valor: Double

    var body: some View {
        Capsule().fill(Theme.noche.opacity(0.18))
            .frame(height: 4)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(Theme.noche)
                        .frame(width: geo.size.width * valor)
                        .animation(.spring(duration: 0.5, bounce: 0.15), value: valor)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Progreso")
            .accessibilityValue("\(Int(valor * 100)) por ciento")
    }
}

@MainActor func cerrarTeclado() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
