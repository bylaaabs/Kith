import SwiftUI

/// 07 Modo evento: check-in automático, agitar para descubrir y quién te conviene en la sala.
/// Todo sobre el azul de Kith, en blanco; la barra de navegación es transparente con la flecha blanca.
struct EventView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let evento: Evento

    /// Se recuerda por evento: al volver ya estás dentro.
    @AppStorage private var checkedIn: Bool
    @State private var sala: [Propuesta] = []
    @State private var salaCargada = false
    @State private var shake = ShakeMonitor()
    @State private var shaking = false
    @State private var shakeCount = 0
    @State private var match: RespuestaAgitar?
    @State private var noMatch = false
    /// Sube cada vez que nadie agita a la vez: una vibración de selección, sin aviso.
    @State private var sinPareja = 0
    @State private var meeting = false
    @State private var quedadaEncuentro: Quedada?
    @State private var abriendo = false
    @State private var encounter = Encounter()

    init(evento: Evento) {
        self.evento = evento
        _checkedIn = AppStorage(wrappedValue: false, "kith.checkin.\(evento.id)")
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    CabeceraEvento(evento: evento)
                    Text("Agita para descubrir")
                        .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                        .accessibilityAddTraits(.isHeader)
                    if checkedIn {
                        shakeCard
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Di que estás aquí y te enseñamos a quién te conviene conocer, a ciegas.")
                                .font(.kithTexto(16, .semibold))
                                .foregroundStyle(Color.white.opacity(0.9))
                            Button("Estoy aquí", systemImage: "mappin.circle") { Task { await checkin() } }
                                .buttonStyle(.kithPrimarySobreClaro)
                        }
                    }
                    if let match, let ficha = match.otro {
                        tarjetaMatch(match, ficha: ficha)
                            .id("match")
                            .transition(.scale(scale: 0.92).combined(with: .opacity))
                    } else if noMatch {
                        Text("Nadie ha agitado a la vez. Prueba con alguien cerca.")
                            .font(.kithTexto(16, .semibold))
                            .foregroundStyle(Color.white.opacity(0.9))
                            .transition(.opacity)
                    }
                    salaView
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
            }
            .scrollContentBackground(.hidden)
            .onChange(of: match?.propuesta?.id) { _, nuevo in
                guard nuevo != nil else { return }
                withAnimation(.smooth) { proxy.scrollTo("match", anchor: .top) }
            }
        }
        .background { FondoKith(fondo: .faro) }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(.white)
        .sensoryFeedback(.impact(weight: .medium), trigger: shakeCount)
        .sensoryFeedback(.success, trigger: match?.propuesta?.id) { _, nuevo in nuevo != nil }
        .sensoryFeedback(.selection, trigger: sinPareja)
        .onAppear {
            shake.onShake = { Task { await agitar() } }
            if checkedIn { shake.start() }
            app.mantenerPantalla(true)
        }
        .onDisappear {
            shake.stop()
            app.mantenerPantalla(false)
        }
        .task {
            if checkedIn {
                shake.start()
                await cargarSala()
            } else if app.estaEnEvento(evento) {
                await checkin()
            }
        }
        .task(id: noMatch) {
            guard noMatch else { return }
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth) { noMatch = false }
        }
        // Con quedada creada por el agitar, el encuentro se abre solo a los 1,2 s: un toque menos.
        .task(id: match?.propuesta?.id) {
            guard let match, match.propuesta?.quedadaId != nil else { return }
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled, quedadaEncuentro == nil, !meeting, !abriendo else { return }
            await abrirEncuentro(match)
        }
        .fullScreenCover(item: $quedadaEncuentro, onDismiss: { if checkedIn { shake.start() } }) { q in
            EncounterFlowView(mode: .quedada(q), encounter: encounter)
        }
        .fullScreenCover(isPresented: $meeting, onDismiss: { if checkedIn { shake.start() } }) {
            EncounterFlowView(mode: .encuentro, encounter: encounter)
        }
    }

    private var shakeCard: some View {
        Button {
            Task { await agitar() }
        } label: {
            VStack(spacing: 16) {
                icono
                Text(shaking ? "Buscando a quien agitó contigo…" : "Agita el móvil a la vez que alguien cerca")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .animation(.smooth(duration: 0.25), value: shaking)
#if DEBUG
                if !shake.isAvailable {
                    Text("Sin acelerómetro: toca aquí para simular")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                }
#endif
            }
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 200)
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        }
        .buttonStyle(.softPlain)
        .disabled(shaking)
        .accessibilityLabel("Agitar para descubrir")
        .accessibilityHint("También puedes tocar para simular el gesto")
    }

    @ViewBuilder
    private var icono: some View {
        let imagen = Image(systemName: "iphone.gen3.radiowaves.left.and.right")
            .font(.system(size: 56))
            .foregroundStyle(.white)
            .accessibilityHidden(true)
        if reduceMotion {
            imagen
        } else if #available(iOS 18.0, *) {
            imagen.symbolEffect(.wiggle, options: .repeating, isActive: !shaking)
        } else {
            imagen.symbolEffect(.bounce, value: shakeCount)
        }
    }

    private func tarjetaMatch(_ match: RespuestaAgitar, ficha: Ficha) -> some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 14) {
            Text("¡Habéis agitado a la vez!")
                .font(.kithDisplay(22, .bold, relativeTo: .title3))
            BlindRow(ficha: ficha, detail: match.propuesta?.porqueParaTi)
            if let p = match.propuesta {
                Text("«\(p.pregunta)»")
                    .font(.kithTexto(17, .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                Task { await abrirEncuentro(match) }
            } label: {
                if abriendo {
                    ProgressView().tint(.white)
                } else {
                    Label("Juntad los iPhone", systemImage: "iphone.radiowaves.left.and.right")
                }
            }
            .buttonStyle(.kithPrimarySobreClaro)
            .disabled(abriendo)
        }
        .padding(20)
        .kithGlass(in: forma)
        .overlay(forma.strokeBorder(.white, lineWidth: 1.5))
    }

    @ViewBuilder
    private var salaView: some View {
        if !sala.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("Te conviene aquí")
                    .font(.kithTexto(15, .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .padding(.bottom, 8)
                ForEach(Array(sala.prefix(3).enumerated()), id: \.element.id) { i, p in
                    if i > 0 { Rectangle().fill(Color.white.opacity(0.28)).frame(height: 1) }
                    BlindRow(ficha: p.otro, detail: p.porqueParaTi)
                        .padding(.vertical, 12)
                }
            }
            .transition(.opacity)
        } else if checkedIn && salaCargada {
            Text("Aún no hay nadie que te encaje aquí. Agita cuando tengas a alguien cerca.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
        }
    }

    private func checkin() async {
        let id = evento.id
        guard await app.intentar({ try await $0.checkin(evento: id) }) != nil else { return }
        withAnimation(.smooth) { checkedIn = true }
        shake.start()
        await cargarSala()
    }

    private func cargarSala() async {
        let id = evento.id
        if let s = await app.intentar(reintentos: 0, silencioso: true, { try await $0.sala(evento: id) }) {
            withAnimation(.smooth) { sala = s.propuestas }
        }
        salaCargada = true
    }

    private func agitar() async {
        guard !shaking else { return }
        shaking = true
        shakeCount += 1
        defer { shaking = false }
        let id = evento.id
        let now = Date.now
        guard let r = await app.intentar({ try await $0.agitar(evento: id, en: now) }) else { return }
        withAnimation(reduceMotion ? .easeOut(duration: 0.25) : .spring(duration: 0.45, bounce: 0.25)) {
            match = r.otro == nil ? nil : r
            noMatch = r.otro == nil
        }
        if r.otro == nil { sinPareja += 1 }
    }
}

extension EventView {
    /// El agitar ya crea una quedada (`propuesta.quedada_id`): el encuentro va en modo quedada, así el tap
    /// usa su id y Multipeer solo conecta con el iPhone de esa quedada.
    fileprivate func abrirEncuentro(_ match: RespuestaAgitar) async {
        guard !abriendo else { return }
        guard let qid = match.propuesta?.quedadaId else {
            meeting = true
            return
        }
        abriendo = true
        defer { abriendo = false }
        if let q = await app.intentar({ try await $0.quedada(id: qid) }) {
            shake.stop()
            quedadaEncuentro = q
        }
    }
}

/// Cabecera del evento sobre el azul: una cápsula de cristal con el sitio y la gente, y el nombre debajo.
private struct CabeceraEvento: View {
    let evento: Evento

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle().fill(.white).frame(width: 8, height: 8)
                Text("\(evento.lugar) · \(evento.asistentes) aquí")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: Theme.minTouch)
            .kithGlass(in: Capsule())
            Text(evento.nombre)
                .font(.kithTexto(17, .bold))
                .foregroundStyle(Color.white.opacity(0.9))
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
    }
}

private struct BlindRow: View {
    let ficha: Ficha
    let detail: String?

    var body: some View {
        HStack(spacing: 12) {
            BlindAvatar()
            VStack(alignment: .leading, spacing: 2) {
                Text(ficha.rol)
                    .font(.kithTexto(17, .bold))
                    .foregroundStyle(.white)
                if let detail {
                    Text(detail)
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
            if let d = Formato.distancia(km: ficha.distanciaKm) {
                Text(d)
                    .font(.kithDato(13, .semibold))
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(.white, in: .capsule)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
