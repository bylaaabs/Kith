import SwiftUI

/// Hoja "De qué hablar": tres temas para el café a ciegas, lo que tú le aportas y lo que te gustaría llevarte.
/// Todo en blanco sobre el azul de Kith. Lo que escribes en "Qué te gustaría llevarte" se queda en el iPhone.
struct AntesDelCafeView: View {
    let quedadaId: String

    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reducir
    @AppStorage private var llevate: String
    @State private var estado: Estado = .cargando
    @State private var pagina = 0
    @FocusState private var escribiendo: Bool

    private enum Estado: Equatable { case cargando, lista(Charla), error }
    private static let maxLlevate = 140

    init(quedadaId: String) {
        self.quedadaId = quedadaId
        _llevate = AppStorage(wrappedValue: "", "kith.llevate.\(quedadaId)")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                cabecera
                switch estado {
                case .cargando: CargandoTemas(reducir: reducir)
                case .lista(let c): contenido(c)
                case .error: error
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 28)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(.white)
        .tint(.white)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground { FondoKith(fondo: .match) }
        .task { await cargar() }
    }

    // MARK: - Partes

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("De qué hablar")
                    .font(.kithDisplay(30))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if case .lista(let c) = estado, c.preparadaConClaude { chipClaude }
            }
            Text("Tres cosas de las que te va a gustar hablar. No hace falta memorizarlas.")
                .font(.kithTexto(16))
                .foregroundStyle(.white.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var chipClaude: some View {
        Label("Preparado con Claude", systemImage: "sparkles")
            .font(.kith(.caption, .semibold))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .overlay(Capsule().strokeBorder(.white.opacity(0.7), lineWidth: 1))
            .accessibilityLabel("Temas preparados con Claude")
    }

    @ViewBuilder
    private func contenido(_ c: Charla) -> some View {
        PaginadorTemas(temas: c.temas, pagina: $pagina, reducir: reducir)

        VStack(alignment: .leading, spacing: 8) {
            Text("Lo que tú le aportas")
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(.white.opacity(0.8))
                .accessibilityAddTraits(.isHeader)
            Text(c.tuAporte)
                .font(.kithTexto(18, .medium))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)

        VStack(alignment: .leading, spacing: 8) {
            Text("Qué te gustaría llevarte")
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(.white.opacity(0.8))
                .accessibilityAddTraits(.isHeader)
            TextField("", text: $llevate, prompt: Text(c.llevate).foregroundStyle(.white.opacity(0.6)), axis: .vertical)
                .font(.kithTexto(17))
                .lineLimit(2...4)
                .focused($escribiendo)
                .submitLabel(.done)
                .onChange(of: llevate) { _, nuevo in
                    // Con eje vertical, Intro mete un salto de línea en vez de "Listo": lo quitamos y cerramos el teclado.
                    var limpio = nuevo
                    if limpio.contains("\n") {
                        limpio = limpio.replacingOccurrences(of: "\n", with: "")
                        escribiendo = false
                    }
                    if limpio.count > Self.maxLlevate { limpio = String(limpio.prefix(Self.maxLlevate)) }
                    if limpio != nuevo { llevate = limpio }
                }
                .accessibilityLabel("Qué te gustaría llevarte")
                .accessibilityHint("Solo lo ves tú. No se envía.")
            HStack {
                Text("Solo lo ves tú.")
                Spacer()
                Text("\(llevate.count)/\(Self.maxLlevate)").monospacedDigit()
            }
            .font(.kith(.caption))
            .foregroundStyle(.white.opacity(0.7))
            .accessibilityHidden(true)
        }
        .padding(18)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    private var error: some View {
        VStack(spacing: 14) {
            Image(systemName: "cup.and.saucer")
                .font(.system(size: 34, weight: .semibold))
                .accessibilityHidden(true)
            Text("Ahora no podemos prepararlo. Prueba en un rato.")
                .font(.kithTexto(17, .medium))
                .multilineTextAlignment(.center)
            Button("Reintentar") { Task { await cargar() } }
                .buttonStyle(BotonCapsulaBlanca())
                .frame(maxWidth: 220)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    private func cargar() async {
        estado = .cargando
        let id = quedadaId
        let c = await app.intentar(silencioso: true) { servicio -> Charla in
            guard let api = servicio as? APIClient else { throw KithError.sinRespuesta }
            return try await api.charla(quedada: id)
        }
        withAnimation(reducir ? nil : .spring(duration: 0.45, bounce: 0.2)) {
            estado = c.map { .lista($0) } ?? .error
        }
    }
}

// MARK: - Paginador

/// Las tres tarjetas en un carrusel. Para VoiceOver es un solo elemento ajustable: desliza arriba o abajo para cambiar de tema.
private struct PaginadorTemas: View {
    let temas: [Charla.Tema]
    @Binding var pagina: Int
    let reducir: Bool
    /// Crece con el tamaño de letra: con texto grande la pregunta no se sale de la tarjeta.
    @ScaledMetric(relativeTo: .title) private var alto: CGFloat = 310

    var body: some View {
        TabView(selection: $pagina) {
            ForEach(Array(temas.enumerated()), id: \.offset) { i, t in
                TarjetaTema(tema: t, numero: i + 1, total: temas.count)
                    .padding(.horizontal, 2)
                    .padding(.bottom, 40)
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .never))
        .frame(height: alto)
        .sensoryFeedback(Haptics.elegir, trigger: pagina)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tema \(pagina + 1) de \(temas.count)")
        .accessibilityValue(temas.indices.contains(pagina) ? etiqueta(temas[pagina]) : "")
        .accessibilityHint("Desliza arriba o abajo para cambiar de tema.")
        .accessibilityAdjustableAction { direccion in
            switch direccion {
            case .increment: if pagina < temas.count - 1 { pagina += 1 }
            case .decrement: if pagina > 0 { pagina -= 1 }
            @unknown default: break
            }
        }
    }

    private func etiqueta(_ t: Charla.Tema) -> String { "\(t.titulo). \(t.pregunta). \(t.porQue)" }
}

private struct TarjetaTema: View {
    let tema: Charla.Tema
    let numero: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(tema.titulo)
                    .font(.kith(.headline))
                Spacer()
                Text("\(numero)/\(total)")
                    .font(.kith(.caption, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.7))
            }
            Text(tema.pregunta)
                .font(.kithDisplay(24, .bold))
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(tema.porQue)
                .font(.kith(.footnote))
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(20)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}

// MARK: - Cargando

/// Tres placeholders de cristal con un brillo que pasa; quieto si se pide reducir movimiento.
private struct CargandoTemas: View {
    let reducir: Bool
    @State private var fase: CGFloat = -1

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { i in
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .fill(.white.opacity(0.06))
                    .frame(height: i == 0 ? 150 : 64)
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                    .overlay { if !reducir { brillo } }
                    .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preparando de qué hablar")
        .onAppear {
            guard !reducir else { return }
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { fase = 1 }
        }
    }

    private var brillo: some View {
        GeometryReader { geo in
            LinearGradient(colors: [.white.opacity(0), .white.opacity(0.22), .white.opacity(0)], startPoint: .leading, endPoint: .trailing)
                .frame(width: geo.size.width * 0.6)
                .offset(x: fase * geo.size.width)
        }
        .allowsHitTesting(false)
    }
}

/// Botón blanco con texto noche para la hoja (mismo aire que BotonBlancoKith, en pequeño).
struct BotonCapsulaBlanca: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.subheadline, .semibold))
            .foregroundStyle(Theme.noche)
            .padding(.horizontal, 18)
            .frame(minHeight: Theme.minTouch)
            .background(Color.white, in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}
