import SwiftUI

/// 06 Tap y revelado: el pico del producto. Todo sobre el azul, en blanco.
/// Dos tazas se acercan y brindan, se funden con un destello a pantalla completa (debajo, el padre cambia el
/// fondo a `.match`), sale un aro y 12 gotas, aparece la cara y el nombre llega con el golpe háptico fuerte.
/// Tiempos en `TiempoRevelado`; el patrón háptico se programa entero de una vez. Tocar salta al final.
/// Con «Reducir movimiento» solo hay fundidos y un pulso. VoiceOver no lee a la persona hasta que aparece.
struct RevealView: View {
    let conexion: Conexion
    var hapticos: HapticsEncuentro?
    /// Justo en el destello: el padre cambia el fondo debajo.
    var onFundido: () -> Void = {}
    let onListo: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var fase = Fase.lejos
    @State private var destello = false
    @State private var estallido = 0
    @State private var ceremoniaTask: Task<Void, Never>?

    private enum Fase: Int, Comparable {
        case lejos, juntos, fundidos, persona
        static func < (a: Fase, b: Fase) -> Bool { a.rawValue < b.rawValue }
    }

    private static let tamano: CGFloat = 104
    private var visible: Bool { fase == .persona }
    private var sinMovimiento: Bool { reduceMotion || voiceOver }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer(minLength: 24)
                fusion
                    .padding(.bottom, 28)
                VStack(spacing: 10) {
                    Text("Ya sois kith")
                        .font(.kithTexto(17, .bold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .aparece(visible, orden: 0, reduceMotion: sinMovimiento)
                    Text(conexion.otra.nombre)
                        .font(.kithDisplay(44, .heavy, relativeTo: .largeTitle))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .scaleEffect(visible || sinMovimiento ? 1 : 1.12)
                        .aparece(visible, orden: 1, reduceMotion: sinMovimiento, muelle: true)
                        .accessibilityAddTraits(.isHeader)
                    if !papel.isEmpty {
                        Text(papel)
                            .font(.kithTexto(17, .semibold))
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .aparece(visible, orden: 2, reduceMotion: sinMovimiento)
                    }
                }
                if let pregunta = conexion.pregunta {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Empieza por aquí")
                            .font(.kithTexto(15, .bold))
                            .foregroundStyle(Color.white.opacity(0.9))
                        Text("«\(pregunta)»")
                            .font(.kithDisplay(20, .bold, relativeTo: .headline))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                    .accessibilityElement(children: .combine)
                    .padding(.top, 24)
                    .aparece(visible, orden: 3, reduceMotion: sinMovimiento)
                }
                Label("\(conexion.donde) · \(Formato.dia(conexion.cuando))", systemImage: "cup.and.saucer.fill")
                    .font(.kithDato(15, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)
                    .aparece(visible, orden: 4, reduceMotion: sinMovimiento)
                Spacer()
                VStack(spacing: 4) {
                    Button("Ver en Tus kith", action: onListo)
                        .buttonStyle(BotonBlancoKith())
                        .accessibilityHint("Cierra el revelado y abre Tus kith")
                    Text("Ya está en tu red. La valoración, después del café.")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .frame(minHeight: Theme.minTouch)
                }
                .aparece(visible, orden: 6, reduceMotion: sinMovimiento)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 8)

            // Destello a pantalla completa: tapa el cambio de fondo del padre.
            Color.white
                .opacity(destello ? 0.55 : 0)
                .blendMode(.plusLighter)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .foregroundStyle(.white)
        .contentShape(.rect)
        .onTapGesture { saltar() }
        .onAppear {
            guard ceremoniaTask == nil else { return }
            ceremoniaTask = Task { await ceremonia() }
        }
        .onDisappear { ceremoniaTask?.cancel() }
        .accessibilityElement(children: .contain)
    }

    private var papel: String {
        [conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// El hueco donde las tazas se funden y aparece la cara, en el mismo sitio.
    private var fusion: some View {
        ZStack {
            OndaExpansiva(trigger: estallido)
            tazas
            avatar
            EstalloGotas(trigger: estallido)
        }
        .frame(height: 150)
        .frame(maxWidth: .infinity)
    }

    private var avatar: some View {
        PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 112)
            .overlay(Circle().strokeBorder(.white, lineWidth: 4))
            .shadow(color: Theme.noche.opacity(0.18), radius: 24, y: 12)
            .scaleEffect(visible || sinMovimiento ? 1 : 0.2)
            .blur(radius: visible || sinMovimiento ? 0 : 12)
            .opacity(visible ? 1 : 0)
            .animation(sinMovimiento ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.3), value: visible)
            .accessibilityHidden(true)
    }

    /// Las dos tazas de Poso: lejos, brindan, se funden con el destello y se apagan bajo la cara.
    private var tazas: some View {
        let separacion: CGFloat = switch fase {
        case .lejos: 110
        case .juntos: 46
        case .fundidos, .persona: 0
        }
        return ZStack {
            PosoView(size: Self.tamano)
                .rotationEffect(.degrees(fase == .juntos ? -5 : 0))
                .offset(x: -separacion)
            PosoView(size: Self.tamano)
                .rotationEffect(.degrees(fase == .juntos ? 5 : 0))
                .offset(x: separacion)
        }
        .frame(height: Self.tamano)
        .opacity(fase == .persona || sinMovimiento ? 0 : 1)
        .scaleEffect(fase == .persona ? 1.08 : 1)
        .accessibilityHidden(true)
    }

    /// Mueve las fases con los mismos tiempos que el patrón háptico, que ya está programado entero.
    private func ceremonia() async {
        guard fase == .lejos else { return }
        hapticos?.revelado(reducirMovimiento: sinMovimiento)
        if sinMovimiento {
            onFundido()
            withAnimation(.easeOut(duration: 0.35)) { fase = .persona }
            anunciar()
            return
        }
        withAnimation(.spring(duration: 0.55, bounce: 0)) { fase = .juntos }
        try? await Task.sleep(for: .seconds(TiempoRevelado.fundido))
        guard !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.4, bounce: 0)) { fase = .fundidos }
        withAnimation(.easeOut(duration: 0.12)) { destello = true }
        estallido += 1
        onFundido()
        try? await Task.sleep(for: .milliseconds(120))
        withAnimation(.easeOut(duration: 0.35)) { destello = false }
        try? await Task.sleep(for: .seconds(TiempoRevelado.persona - TiempoRevelado.fundido - 0.12))
        guard !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.5, bounce: 0.3)) { fase = .persona }
        anunciar()
    }

    /// Tocar durante la ceremonia salta al final. El patrón háptico ya programado puede acabar solo.
    private func saltar() {
        guard fase < .persona else { return }
        ceremoniaTask?.cancel()
        onFundido()
        withTransaction(Transaction(animation: nil)) {
            destello = false
            fase = .persona
        }
        anunciar()
    }

    private func anunciar() {
        AccessibilityNotification.Announcement(
            "Ya sois kith. \(conexion.otra.nombre)\(papel.isEmpty ? "" : ", \(papel)")"
        ).post()
    }
}

private extension View {
    /// Escalón del revelado: cada pieza entra `orden × 80 ms` después de la cara. Oculta (también para
    /// VoiceOver y para tocar) hasta que le toca. Con «Reducir movimiento», fundido sin desplazamiento.
    func aparece(_ visible: Bool, orden: Int, reduceMotion: Bool, muelle: Bool = false) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 10)
            .animation(
                reduceMotion
                    ? .easeOut(duration: 0.35)
                    : .spring(duration: 0.5, bounce: muelle ? 0.3 : 0.12).delay(Double(orden) * RevealView.paso),
                value: visible)
            .allowsHitTesting(visible)
            .accessibilityHidden(!visible)
    }
}

extension RevealView {
    /// Escalón entre piezas del revelado (70-90 ms se lee como una sola entrada encadenada).
    fileprivate static let paso: TimeInterval = 0.08
}

/// Valoración privada de 2 toques: alimenta el emparejamiento, el otro no la ve. Va después del café, desde Tus kith.
/// Solo da las gracias y se cierra cuando el servidor la ha guardado; si falla, lo dice y deja volver a probar.
/// Si te sirvió, ofrece dar las gracias con un rasgo (`GraciasComposer`).
struct RatingView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let conexion: Conexion
    let onDone: () -> Void
    /// Lo que se ha tocado: mientras se guarda, el botón elegido enseña que está en marcha.
    @State private var enviando: Bool?
    /// Confirmado por el servidor.
    @State private var guardado: Bool?
    @State private var fallo = false
    @State private var fallos = 0
    /// Te sirvió: se ofrece dar las gracias (curso.md, momento 9).
    @State private var verGracias = false

    private var nombre: String {
        conexion.otra.nombre.split(separator: " ").first.map(String.init) ?? "la otra persona"
    }

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 12)
            PosoView(size: 64)
                .scaleEffect(guardado == true && !reduceMotion ? 1.1 : 1)
                .animation(.spring(duration: 0.28, bounce: 0.4), value: guardado)
                .accessibilityHidden(true)
            Text("¿Qué tal el café con \(nombre)?")
                .font(.kithDisplay(30, .heavy, relativeTo: .largeTitle))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if guardado != true {
                Text("Es privado: \(nombre) no lo verá. Sirve para afinar tus próximos cafés.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            Group {
                if guardado == nil {
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            Button { Task { await valorar(false) } } label: { etiqueta("No tanto", valor: false) }
                                .buttonStyle(.kithSecundarioClaro)
                            Button { Task { await valorar(true) } } label: { etiqueta("Sí, mucho", valor: true) }
                                .buttonStyle(BotonBlancoKith())
                        }
                        .disabled(enviando != nil)
                        if fallo {
                            Label("No se ha podido guardar. Prueba otra vez.", systemImage: "wifi.exclamationmark")
                                .font(.kithTexto(15, .semibold))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .transition(.opacity)
                        }
                    }
                    .transition(.opacity)
                } else if guardado == true && Funciones.gracias {
                    VStack(spacing: 6) {
                        Text("¿Le das las gracias?")
                            .font(.kithDisplay(20, .bold, relativeTo: .title3))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        Button("Dar las gracias") { verGracias = true }
                            .buttonStyle(BotonBlancoKith())
                        Button("Ahora no", action: onDone)
                            .font(.kithTexto(17, .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    }
                    .transition(.opacity)
                } else {
                    Label("Gracias. Lo usamos para afinar tu próximo café.", systemImage: "checkmark.circle.fill")
                        .font(.kithTexto(17, .semibold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: Theme.buttonHeight)
                        .transition(.opacity)
                }
            }
            .animation(.smooth(duration: 0.25), value: guardado)
            .animation(.smooth(duration: 0.25), value: fallo)
            .sensoryFeedback(.success, trigger: guardado) { _, nuevo in nuevo != nil }
            .sensoryFeedback(.warning, trigger: fallos)
            Spacer(minLength: 8)
            if guardado == nil {
                Button("Más tarde", action: onDone)
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(.white)
                    .frame(minHeight: Theme.minTouch)
                    .buttonStyle(.softPlain)
                    .disabled(enviando != nil)
            } else {
                Color.clear.frame(height: Theme.minTouch).accessibilityHidden(true)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .interactiveDismissDisabled(enviando != nil)
        // Al cerrarse la hoja de gracias (enviadas o «Ahora no») se cierra también la valoración,
        // después y no a la vez: así no se cierran dos hojas apiladas en el mismo instante.
        .sheet(isPresented: $verGracias, onDismiss: onDone) {
            GraciasComposer(conexion: conexion) { }
        }
    }

    @ViewBuilder
    private func etiqueta(_ texto: String, valor: Bool) -> some View {
        if enviando == valor {
            ProgressView()
                .tint(Theme.noche)
                .accessibilityLabel("Guardando")
        } else {
            Text(texto)
        }
    }

    /// Solo da las gracias cuando el servidor lo ha guardado; si falla, lo dice y deja volver a probar.
    private func valorar(_ servido: Bool) async {
        guard enviando == nil, guardado == nil else { return }
        enviando = servido
        fallo = false
        let id = conexion.id
        let r = await app.intentar(reintentos: 1, silencioso: true) { try await $0.valorar(conexion: id, servido: servido) }
        enviando = nil
        guard r != nil else {
            fallo = true
            fallos += 1
            AccessibilityNotification.Announcement("No se ha podido guardar. Prueba otra vez.").post()
            return
        }
        guardado = servido
        app.valoracionGuardada(id)
        AccessibilityNotification.Announcement("Gracias. Guardado.").post()
        // Te sirvió: se queda abierta con «¿Le das las gracias?» hasta que elijas.
        if servido { return }
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 900 : 700))
        onDone()
    }
}

/// Respuesta secundaria sobre el azul: cápsula de cristal con texto blanco (la principal es `BotonBlancoKith`).
private struct RespuestaCristal: ButtonStyle {
    @Environment(\.isEnabled) private var activo
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(.white)
            .background(Color.white.opacity(0.16), in: .capsule)
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.5), lineWidth: 1))
            .opacity(activo ? 1 : 0.6)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}
