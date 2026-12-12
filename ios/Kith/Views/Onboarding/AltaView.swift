import AuthenticationServices
import SwiftUI

/// Entrada al alta: espera al usuario si hay sesión guardada (la app se reabrió a medias) y arranca el flujo.
/// Si el perfil ya está enviado (se cerró la app esperando propuestas) va directo a la app.
struct AltaRaiz: View {
    @Environment(AppModel.self) private var app
    @State private var fallo = false

    var body: some View {
        if app.token != nil, app.usuario == nil {
            ZStack {
                FondoKith(fondo: .bienvenida)
                if fallo { reintentar } else { ProgressView().tint(Color.white).controlSize(.large) }
            }
            .preferredColorScheme(.light)
            // Vuelve a probar al pulsar Reintentar y cuando el servidor vuelve tras un corte.
            .task(id: app.recargas) { await cargar() }
        } else {
            AltaView(tieneSesion: app.token != nil, usuario: app.usuario)
                .task { if FirmaApple.perfilCompleto(app.usuario) { app.paso = .listo } }
        }
    }

    private var reintentar: some View {
        VStack(spacing: 14) {
            Text("No hemos podido abrir tu cuenta.")
                .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.center)
            Text("Tus respuestas siguen guardadas en este iPhone.")
                .font(.kithTexto(16, .medium, relativeTo: .callout))
                .foregroundStyle(Color.white.opacity(0.85))
                .multilineTextAlignment(.center)
            Button("Reintentar") { Task { await cargar() } }
                .buttonStyle(BotonBlancoKith())
                .padding(.top, 10)
            Button("Volver al inicio") { Haptics.confirmarAhora(); app.cerrarSesion() }
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .buttonStyle(.softPlain)
        }
        .padding(.horizontal, Theme.margin)
        .transition(.opacity)
    }

    private func cargar() async {
        withAnimation(.smooth(duration: 0.2)) { fallo = false }
        let u = await app.intentar(silencioso: true) { try await $0.yo() }
        guard app.token != nil else { return }  // sesión caducada: ya ha vuelto al inicio con aviso
        if let u {
            app.usuario = u
            if FirmaApple.perfilCompleto(u) { app.paso = .listo }
        } else {
            withAnimation(.smooth(duration: 0.25)) { fallo = true }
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
    @State private var autoPaso: Task<Void, Never>?
    /// Con VoiceOver no se pasa solo: se usa el botón.
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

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
        .modifier(VibracionesAlta(modelo: modelo, toques: toques))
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
                    carta
                        .id("arriba")
                        .padding(.horizontal, Theme.margin)
                        .padding(.top, 16).padding(.bottom, 16)
                        .modifier(MovimientoCarta(fase: cartaFase, reduceMotion: reduceMotion))
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollBounceBehavior(.basedOnSize)
                // Cada paso empieza arriba del todo: sin esto heredaba el desplazamiento del anterior.
                .onChange(of: modelo.indice) { lector.scrollTo("arriba", anchor: .top) }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { pie }
        .contentShape(.rect)
        // Deslizar a la derecha vuelve; a la izquierda sigue si ya se puede.
        .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { g in
            guard abs(g.translation.width) > 70, abs(g.translation.height) < 60, !trabajando else { return }
            autoPaso?.cancel()
            cerrarTeclado()
            if g.translation.width > 0 { Task { await moverse(adelante: false) } }
            else if modelo.paso != .carta, modelo.paso != .nombre { Task { await seguir() } }
        })
    }

    /// Un toque elige y la carta pasa sola. Otro toque antes de tiempo reinicia la cuenta.
    private func pasarSolo(en ms: Int) {
        autoPaso?.cancel()
        guard !voiceOver else { return }
        autoPaso = Task {
            try? await Task.sleep(for: .milliseconds(ms))
            guard !Task.isCancelled, modelo.puedeSeguir, !trabajando else { return }
            await seguir()
        }
    }

    /// La barra va centrada en la pantalla aunque no haya botón de volver: el botón flota a la izquierda.
    private var cabecera: some View {
        ZStack(alignment: .leading) {
            ProgresoFino(llenos: modelo.segmentosLlenos, total: AltaModel.segmentos)
                .padding(.horizontal, Theme.minTouch + 6)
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
        }
        .frame(height: Theme.minTouch)
        .foregroundStyle(Color.white)
    }

    /// Las preguntas van en una tarjeta blanca; la carta final va suelta sobre el azul, con su sobre.
    @ViewBuilder private var carta: some View {
        let suelta = modelo.paso == .carta
        VStack(alignment: .leading, spacing: 14) {
            switch modelo.paso {
            case .nombre: PasoNombre(modelo: modelo)
            case .carta: PasoCarta(modelo: modelo)
            case .rol: PasoRol(modelo: modelo, listo: { pasarSolo(en: 380) })
            case .busca: PasoOpciones(modelo: modelo, paso: .busca)
            case .area: PasoArea(modelo: modelo, listo: { pasarSolo(en: 380) })
            case .ofrece: PasoOpciones(modelo: modelo, paso: .ofrece)
            case .regla: PasoRegla(modelo: modelo, listo: { pasarSolo(en: 380) })
            }
            if let error = modelo.errorPaso[modelo.paso] {
                // Aviso del servidor: cápsula blanca con texto noche, como el resto de lo que destaca sobre el azul.
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Color.white, in: .rect(cornerRadius: 18))
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            // Varias opciones: no pasa sola. El botón va pegado a los chips, donde ya está el dedo.
            if esMultiple {
                botonSeguir.padding(.top, 10)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, suelta ? 0 : 4)
    }

    private var pie: some View {
        VStack(spacing: 6) {
            if modelo.paso == .carta, app.token == nil {
                VStack(spacing: 6) {
                    firmaApple
                    Button("Entrar con la demo") { Haptics.confirmarAhora(); Task { await moverse(adelante: true, demo: true) } }
                        .font(.kith(.subheadline, .semibold))
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                        .foregroundStyle(Color.white)
                        .buttonStyle(.softPlain)
                        .disabled(trabajando)
                }
                .modifier(TrasAbrirCarta(lista: modelo.cartaAbierta))
            } else if modelo.paso == .carta {
                botonSeguir.modifier(TrasAbrirCarta(lista: modelo.cartaAbierta))
            } else {
                if necesitaBotonAbajo { botonSeguir }
                if modelo.paso == .regla {
                    Button("Prefiero no decirlo") { modelo.reglaElegidas = []; Task { await seguir() } }
                        .font(.kith(.subheadline, .semibold))
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                        .foregroundStyle(Color.white)
                }
            }
        }
        .padding(.horizontal, Theme.margin).padding(.top, 8).padding(.bottom, 8)

    }

    /// Busca y ofrece admiten hasta 3: son los únicos pasos con botón y no pasan solos.
    private var esMultiple: Bool { modelo.paso == .busca || modelo.paso == .ofrece }

    /// En los pasos de una sola opción el toque ya pasa: el botón solo sale si se escribe a mano ("Otro") o con VoiceOver.
    private var necesitaBotonAbajo: Bool {
        switch modelo.paso {
        case .busca, .ofrece: false
        case .rol: voiceOver || escritoAMano(modelo.rolLimpio, OpcionesAlta.roles) || escritoAMano(modelo.ciudadLimpia, OpcionesAlta.ciudades)
        case .area: voiceOver || escritoAMano(modelo.areaLimpia, OpcionesAlta.areas.map(\.frase))
        case .regla: voiceOver
        case .carta, .nombre: true
        }
    }

    private func escritoAMano(_ texto: String, _ opciones: [String]) -> Bool { !texto.isEmpty && !opciones.contains(texto) }

    private var botonSeguir: some View {
        Button {
            cerrarTeclado()
            Task { await seguir() }
        } label: {
            if trabajando { ProgressView().tint(Theme.noche) } else { Text(textoBoton) }
        }
        .buttonStyle(BotonBlancoKith())
        .disabled(!modelo.puedeSeguir || trabajando)
        .animation(.smooth(duration: 0.2), value: modelo.puedeSeguir)
    }

    /// El botón de sistema de Apple, blanco como el resto de botones sobre el azul. Mientras firma, el indicador.
    private var firmaApple: some View {
        ZStack {
            BotonApple(etiqueta: .continue) { result in
                Task { await firmarConApple(result) }
            }
            .opacity(trabajando ? 0 : 1)
            if trabajando {
                ProgressView().tint(Theme.noche)
                    .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                    .background(Color.white, in: .capsule)
            }
        }
        .disabled(trabajando)
        .accessibilityHint("Firma tu carta con tu cuenta de Apple")
    }

    private var textoBoton: String {
        switch modelo.paso {
        case .rol: "Esto soy"
        case .busca: "Esto busco"
        case .area: "Esta es mi área"
        case .ofrece: "Esto aporto"
        case .regla: "Ver mi carta"
        case .carta: "Enviar mi carta"
        case .nombre: "Firmar y enviar"
        }
    }

    // MARK: Movimiento entre cartas

    private func seguir() async {
        guard modelo.puedeSeguir, !trabajando else { return }
        Haptics.confirmarAhora()
        switch modelo.paso {
        case .nombre:
            let nombre = modelo.nombre.trimmingCharacters(in: .whitespacesAndNewlines)
            if var apple = modelo.applePendiente {
                // Apple no dio el nombre: la misma firma con el nombre escrito.
                apple.nombre = nombre
                await firmarApple(apple)
            } else {
                // La demo es una cuenta nueva con el nombre que se ha escrito.
                await firmar(appleUser: "demo-\(UUID().uuidString)", nombre: nombre, email: nil, identityToken: nil)
            }
        case .carta:
            enviando = true  // la app se reabrió con sesión: solo falta mandar la carta
        default:
            await moverse(adelante: true)
        }
    }

    private func firmarConApple(_ result: Result<ASAuthorization, any Error>) async {
        guard let c = FirmaApple.credencial(result, app: app) else { return }
        await firmarApple(c)
    }

    /// Cuenta de Apple: si ya existía vuelve a ella; si es nueva y Apple no dio el nombre, se pide antes de seguir.
    private func firmarApple(_ c: CredencialApple) async {
        trabajando = true
        defer { trabajando = false }
        switch await FirmaApple.alta(c, app: app) {
        case .sesion(let sesion):
            modelo.applePendiente = nil
            app.guardarSesion(sesion)
            enviando = true
        case .faltaNombre(let c):
            trabajando = false
            await moverse(adelante: true) { modelo.pedirNombre(apple: c) }
        case .nada:
            break
        }
    }

    /// La demo: primero la cuenta (`/api/alta`); el envío de la carta (`/api/perfil`) lo hace la pantalla final.
    private func firmar(appleUser: String, nombre: String, email: String?, identityToken: String?) async {
        trabajando = true
        defer { trabajando = false }
        guard let sesion = await app.intentar({ try await $0.alta(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: nil, identityToken: identityToken) })
        else { return }
        app.guardarSesion(sesion)
        enviando = true
    }

    /// La carta sale girando, se cambia el contenido y la siguiente entra desde el otro lado.
    private func moverse(adelante: Bool, demo: Bool = false, cambio: (() -> Void)? = nil) async {
        if !adelante, modelo.indice == 0 { return }
        let cambiar = cambio ?? { demo ? modelo.pedirNombre() : (adelante ? modelo.avanzar() : modelo.retroceder()) }
        if reduceMotion { cambiar(); toques += 1; return }
        withAnimation(.easeIn(duration: 0.16)) { cartaFase = .saliendo(adelante: adelante) }
        try? await Task.sleep(for: .milliseconds(170))
        cambiar()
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

/// Una vibración ligera por cada cosa que cambia en pantalla: chips y carta que pasa.
private struct VibracionesAlta: ViewModifier {
    let modelo: AltaModel
    let toques: Int

    func body(content: Content) -> some View {
        let a = content.sensoryFeedback(Haptics.elegir, trigger: modelo.buscaElegidas) { (x: [OpcionAlta], y: [OpcionAlta]) in x != y }
        let b = a.sensoryFeedback(Haptics.elegir, trigger: modelo.ofreceElegidas) { (x: [OpcionAlta], y: [OpcionAlta]) in x != y }
        let c = b.sensoryFeedback(Haptics.elegir, trigger: modelo.reglaElegidas) { (x: [String], y: [String]) in x != y }
        return c.sensoryFeedback(Haptics.golpeSuave, trigger: toques)
    }
}

/// Los botones de firmar esperan a que se abra la carta: guardan su sitio (el sobre no salta) y suben al aparecer.
private struct TrasAbrirCarta: ViewModifier {
    let lista: Bool

    func body(content: Content) -> some View {
        content
            .opacity(lista ? 1 : 0)
            .offset(y: lista ? 0 : 12)
            .allowsHitTesting(lista)
            .accessibilityHidden(!lista)
    }
}

/// Barra de 5 segmentos finos: noche sobre azul. Llega con el primero ya lleno y los llenos suben con un muelle.
struct ProgresoFino: View {
    let llenos: Int
    let total: Int

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { i in
                Capsule().fill(Color.white.opacity(0.25))
                    .overlay(alignment: .leading) {
                        Capsule().fill(Color.white)
                            .shadow(color: .white.opacity(i == llenos - 1 ? 0.8 : 0), radius: 6)
                            .scaleEffect(x: i < llenos ? 1 : 0, anchor: .leading)
                            .animation(.spring(duration: 0.45, bounce: 0.2), value: llenos)
                    }
                    .frame(height: 6)
                    .scaleEffect(y: i == llenos - 1 ? 1.25 : 1)
                    .animation(.spring(duration: 0.4, bounce: 0.5), value: llenos)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Progreso")
        .accessibilityValue("\(llenos) de \(total)")
    }
}

@MainActor func cerrarTeclado() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
