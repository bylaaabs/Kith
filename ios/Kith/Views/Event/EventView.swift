import SwiftUI
import UIKit

/// 07 Modo evento: check-in con la ubicación, agitar para descubrir y quién te conviene en la sala.
/// Todo sobre el azul de Kith, en blanco; la barra de navegación es transparente con la flecha blanca.
struct EventView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    /// El evento vive aquí: el número de gente se actualiza con el check-in y con la sala.
    @State private var evento: Evento

    /// Se recuerda por evento: al volver ya estás dentro (y el servidor lo confirma al entrar).
    @AppStorage private var checkedIn: Bool
    @State private var haciendoCheckin = false
    @State private var sala: [Propuesta] = []
    @State private var conectados: [Propuesta] = []
    @State private var carga: CargaSala = .nada
    @State private var reintentos = 0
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
    /// Propuesta de la sala abierta en su carta, la del porqué y la del match a pantalla completa.
    @State private var abierta: Propuesta?
    @State private var porQue: Propuesta?
    @State private var matchCon: Propuesta?
    @State private var respondiendo: String?
    @State private var respuestas = 0
    @State private var ruta = false

    enum CargaSala { case nada, cargando, lista, error }

    init(evento: Evento) {
        _evento = State(initialValue: evento)
        _checkedIn = AppStorage(wrappedValue: false, "kith.checkin.\(evento.id)")
    }

    private var hayPantallaEncima: Bool { quedadaEncuentro != nil || meeting || matchCon != nil || ruta }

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
                        entrada
                            .transition(.opacity)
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
                    if checkedIn {
                        salaView
                        conectadosView
                    }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
                .animation(.smooth, value: checkedIn)
            }
            .scrollContentBackground(.hidden)
            .refreshable { if checkedIn { await cargarSala() } }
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
        .sensoryFeedback(.success, trigger: checkedIn) { _, dentro in dentro }
        .sensoryFeedback(Haptics.confirmar, trigger: respuestas)
        .sensoryFeedback(Haptics.elegir, trigger: reintentos)
        .onAppear {
            shake.onShake = { Task { await agitar() } }
            if checkedIn { shake.start() }
            app.mantenerPantalla(true)
        }
        .onDisappear {
            shake.stop()
            app.mantenerPantalla(false)
            if !hayPantallaEncima { app.ubicacion.parar() }
        }
        .task {
            vigilarUbicacion()
            await sincronizarEvento()
            if checkedIn {
                shake.start()
                await cargarSala()
            } else if app.estaEnEvento(evento) {
                await checkin()
            }
        }
        // Dentro de la geocerca entras solo: no hace falta tocar "Estoy aquí".
        .onChange(of: app.estaEnEvento(evento)) { _, dentro in
            guard dentro, !checkedIn, !haciendoCheckin else { return }
            Task { await checkin() }
        }
        // La sala se refresca sola cada 90 s (el servidor solo llama al motor si ha entrado alguien).
        .task(id: checkedIn) {
            guard checkedIn else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(90))
                guard !Task.isCancelled else { return }
                if !hayPantallaEncima { await cargarSala(silencioso: true) }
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
            guard let qid = match?.propuesta?.quedadaId else { return }
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled,
                  EncuentroVisto.abrirSolo(quedadaId: qid, ocupado: quedadaEncuentro != nil || meeting || abriendo) else { return }
            await abrirEncuentro(quedada: qid)
        }
        // El evento solo se abre desde Home: al ir a otra pestaña (p. ej. "Ver en Tus kith") se cierra.
        .onChange(of: app.selectedTab) { _, tab in
            guard tab != .propuestas else { return }
            dismiss()
        }
        .fullScreenCover(item: $quedadaEncuentro, onDismiss: alVolver) { q in
            EncounterFlowView(mode: .quedada(q), encounter: encounter)
        }
        .fullScreenCover(isPresented: $meeting, onDismiss: alVolver) {
            EncounterFlowView(mode: .encuentro, encounter: encounter)
        }
        .fullScreenCover(item: $matchCon, onDismiss: alVolver) { p in
            MatchView(propuesta: p, onElegir: { matchCon = nil; abrirQuedada(p) },
                      onCambiar: { matchCon = nil; app.cambiarQuedada = true; abrirQuedada(p) }, onCerrar: { matchCon = nil })
        }
        .fullScreenCover(isPresented: $ruta) {
            if let local = localEvento { RutaView(local: local) }
        }
        .sheet(item: $abierta) { p in
            cartaSala(sala.first { $0.id == p.id } ?? p)
        }
    }

    // MARK: - Entrada (sin check-in)

    /// Distancia al evento cuando sabemos dónde estás y aún no has llegado.
    private var distanciaFuera: Double? {
        guard !app.simularEnEvento, !app.estaEnEvento(evento) else { return nil }
        return app.ubicacion.distancia(a: evento)
    }

    private var localEvento: Local? {
        guard let lat = evento.lat, let lon = evento.lon else { return nil }
        return Local(id: evento.id, nombre: evento.lugar, barrio: evento.nombre, minutosA: 0, minutosB: 0,
                     patrocinado: false, oferta: nil, fotoUrl: nil, lat: lat, lon: lon)
    }

    @ViewBuilder
    private var entrada: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let d = distanciaFuera {
                Text("Estás a \(Formato.distancia(km: d / 1000) ?? "un paseo") de \(evento.lugar).")
                    .font(.kithTexto(17, .bold))
                Text("Cuando llegues entras solo y te enseñamos a quién te conviene conocer, a ciegas.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                if localEvento != nil {
                    Button("Cómo llegar", systemImage: "figure.walk") { ruta = true }
                        .buttonStyle(BotonBlancoKith())
                }
            } else if app.ubicacion.denegada && !app.simularEnEvento {
                Text("Activa la ubicación y entrarás solo al llegar al evento.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                Button("Activar la ubicación", systemImage: "location.fill") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(BotonBlancoKith())
                botonEstoyAqui(secundario: true)
            } else {
                Text("Di que estás aquí y te enseñamos a quién te conviene conocer, a ciegas.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                botonEstoyAqui(secundario: false)
            }
        }
    }

    @ViewBuilder
    private func botonEstoyAqui(secundario: Bool) -> some View {
        let boton = Button { Task { await checkin() } } label: {
            if haciendoCheckin {
                ProgressView().tint(secundario ? .white : Theme.noche)
                    .accessibilityLabel("Entrando en el evento")
            } else {
                Label("Estoy aquí", systemImage: "mappin.circle")
            }
        }
        .disabled(haciendoCheckin)
        if secundario {
            boton
                .font(.kith(.headline))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                .overlay(Capsule().strokeBorder(.white, lineWidth: 1.5))
                .contentShape(.capsule)
                .buttonStyle(.softPlain)
        } else {
            boton.buttonStyle(BotonBlancoKith())
        }
    }

    // MARK: - Agitar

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
        .accessibilityHint("También puedes tocar para buscar a quien agite a la vez")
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
                Task {
                    if let qid = match.propuesta?.quedadaId { await abrirEncuentro(quedada: qid) } else { meeting = true }
                }
            } label: {
                if abriendo {
                    ProgressView().tint(Theme.noche)
                        .accessibilityLabel("Abriendo el encuentro")
                } else {
                    Label("Juntad los iPhone", systemImage: "iphone.radiowaves.left.and.right")
                }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(abriendo)
        }
        .padding(20)
        .kithGlass(in: forma)
        .overlay(forma.strokeBorder(.white, lineWidth: 1.5))
    }

    // MARK: - Sala

    @ViewBuilder
    private var salaView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Te conviene aquí")
                .font(.kithTexto(15, .bold))
                .foregroundStyle(Color.white.opacity(0.9))
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
            if !sala.isEmpty {
                ForEach(Array(sala.enumerated()), id: \.element.id) { i, p in
                    if i > 0 { Rectangle().fill(Color.white.opacity(0.28)).frame(height: 1) }
                    Button { abierta = p } label: {
                        FilaSala(propuesta: p)
                    }
                    .buttonStyle(.softPlain)
                    .accessibilityHint("Abre la propuesta para ver el porqué y aceptar el café")
                }
            } else {
                switch carga {
                case .nada, .cargando:
                    HStack(spacing: 12) {
                        ProgressView().tint(.white)
                        Text("Mirando quién hay en la sala…")
                            .font(.kithTexto(16, .semibold))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                    .accessibilityElement(children: .combine)
                case .error:
                    VStack(alignment: .leading, spacing: 12) {
                        Text("No hemos podido cargar la sala.")
                            .font(.kithTexto(16, .semibold))
                        Button("Reintentar", systemImage: "arrow.clockwise") {
                            reintentos += 1
                            Task { await cargarSala() }
                        }
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .frame(minHeight: Theme.minTouch)
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 1.5))
                        .contentShape(.capsule)
                        .buttonStyle(.softPlain)
                    }
                case .lista:
                    Text("Aún no hay nadie que te encaje aquí. Agita cuando tengas a alguien cerca.")
                        .font(.kithTexto(16, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                }
            }
        }
        .animation(.smooth, value: sala.map(\.id))
        .animation(.smooth, value: carga)
    }

    @ViewBuilder
    private var conectadosView: some View {
        if !conectados.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("Ya conectados aquí")
                    .font(.kithTexto(15, .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .padding(.bottom, 8)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(conectados.enumerated()), id: \.element.id) { i, p in
                    if i > 0 { Rectangle().fill(Color.white.opacity(0.28)).frame(height: 1) }
                    Button {
                        if let qid = p.quedadaId { Task { await abrirEncuentro(quedada: qid) } }
                    } label: {
                        HStack(spacing: 8) {
                            BlindRow(ficha: p.otro, detail: "Habéis agitado a la vez")
                            Image(systemName: "chevron.right")
                                .font(.kithTexto(13, .bold))
                                .foregroundStyle(Color.white.opacity(0.9))
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 12)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.softPlain)
                    .disabled(p.quedadaId == nil || abriendo)
                    .accessibilityHint("Abre el encuentro para juntar los iPhone")
                }
            }
            .transition(.opacity)
        }
    }

    /// La carta de una propuesta de la sala: la misma que en Hoy (porqué, aceptar o pasar), sobre el azul.
    private func cartaSala(_ p: Propuesta) -> some View {
        VStack(spacing: 0) {
            ProposalCard(
                propuesta: p,
                busy: respondiendo == p.id,
                onPorQue: { porQue = p },
                onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
            if p.estado == .match {
                Button("Ver la quedada", systemImage: "cup.and.saucer.fill") {
                    abierta = nil
                    matchCon = p
                }
                .buttonStyle(BotonBlancoKith())
                .padding(.top, 12)
            }
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 24)
        .padding(.bottom, 12)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground { FondoKith(fondo: .faro) }
        .sheet(item: $porQue) { PorQueSheet(propuesta: $0, demo: app.usuario?.demo == true) }
    }

    // MARK: - Acciones

    private func vigilarUbicacion() {
        guard evento.lat != nil, !app.simularEnEvento else { return }
        app.ubicacion.vigilar()
    }

    /// El servidor manda: si ya te tiene dentro (otro iPhone, otra sesión) entras; si no te tiene, vuelves a la puerta.
    private func sincronizarEvento() async {
        guard let actual = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventoActual() }),
              let e = actual, e.id == evento.id else { return }
        evento = e
        if let dentro = e.dentro, dentro != checkedIn {
            withAnimation(.smooth) { checkedIn = dentro }
        }
    }

    private func checkin() async {
        guard !haciendoCheckin, !checkedIn else { return }
        haciendoCheckin = true
        defer { haciendoCheckin = false }
        let id = evento.id
        let posicion = app.ubicacion.posicion
        guard let n = await app.intentar({ try await $0.checkin(evento: id, posicion: posicion) }) else { return }
        if let n { evento.asistentes = n }
        withAnimation(.smooth) { checkedIn = true }
        shake.start()
        await cargarSala()
    }

    private func cargarSala(silencioso: Bool = false) async {
        if sala.isEmpty && !silencioso { carga = .cargando }
        let id = evento.id
        guard let s = await app.intentar(reintentos: 1, silencioso: true, { try await $0.sala(evento: id) }) else {
            if sala.isEmpty { carga = .error }
            return
        }
        withAnimation(.smooth) {
            sala = s.propuestas
            conectados = s.conectados ?? []
            if let n = s.asistentes { evento.asistentes = n }
            carga = .lista
        }
    }

    private func agitar() async {
        guard !shaking else { return }
        shaking = true
        shakeCount += 1
        defer { shaking = false }
        let id = evento.id
        let now = Date.now
        let posicion = app.ubicacion.posicion
        guard let r = await app.intentar({ try await $0.agitar(evento: id, en: now, posicion: posicion) }) else { return }
        withAnimation(reduceMotion ? .easeOut(duration: 0.25) : .spring(duration: 0.45, bounce: 0.25)) {
            match = r.otro == nil ? nil : r
            noMatch = r.otro == nil
        }
        if r.otro == nil { sinPareja += 1 }
    }

    /// Aceptar o pasar desde la carta de la sala. Si la otra persona ya había aceptado hay match al momento;
    /// si no, se espera a que conteste (las del kit tardan un par de segundos) y sale el match a pantalla completa.
    private func responder(_ p: Propuesta, acepta: Bool) async {
        guard respondiendo == nil else { return }
        respondiendo = p.id
        defer { respondiendo = nil }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: acepta) }) else { return }
        respuestas += 1
        withAnimation(.smooth) {
            if let i = sala.firstIndex(where: { $0.id == p.id }) {
                if nueva.estado == .pasada { sala.remove(at: i) } else { sala[i] = nueva }
            }
        }
        switch nueva.estado {
        case .match:
            abierta = nil
            try? await Task.sleep(for: .milliseconds(350))
            matchCon = nueva
        case .aceptada:
            Task { await esperarMatch(nueva) }
        default:
            abierta = nil
        }
    }

    /// Las propuestas de evento no salen en /api/propuestas: el match se ve en cuanto aparece su quedada.
    private func esperarMatch(_ p: Propuesta) async {
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(1500))
            guard let qs = await app.intentar(reintentos: 0, silencioso: true, { try await $0.quedadas() }) else { continue }
            guard let q = qs.first(where: { $0.propuestaId == p.id }) else { continue }
            var m = sala.first { $0.id == p.id } ?? p
            m.estado = .match
            m.quedadaId = q.id
            withAnimation(.smooth) {
                if let i = sala.firstIndex(where: { $0.id == p.id }) { sala[i] = m }
            }
            if abierta?.id == p.id { abierta = nil }
            try? await Task.sleep(for: .milliseconds(350))
            if !hayPantallaEncima { matchCon = m }
            return
        }
    }

    private func abrirQuedada(_ p: Propuesta) {
        guard let q = p.quedadaId else { return }
        app.quedadaAbierta = q
        app.selectedTab = .quedadas
    }

    private func alVolver() {
        if checkedIn { shake.start() }
        Task { await cargarSala(silencioso: true) }
    }
}

extension EventView {
    /// El agitar ya crea una quedada (`propuesta.quedada_id`): el encuentro va en modo quedada, así el tap
    /// usa su id y Multipeer solo conecta con el iPhone de esa quedada.
    fileprivate func abrirEncuentro(quedada qid: String) async {
        guard !abriendo else { return }
        abriendo = true
        defer { abriendo = false }
        if let q = await app.intentar({ try await $0.quedada(id: qid) }) {
            shake.stop()
            EncuentroVisto.marcar(qid)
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
                LiveDot()
                Text("\(evento.lugar) · \(evento.asistentes) aquí")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .animation(.smooth, value: evento.asistentes)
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

/// Una fila de "Te conviene aquí": la persona a ciegas, su estado y la flecha de que se abre.
private struct FilaSala: View {
    let propuesta: Propuesta

    private var estado: String? {
        switch propuesta.estado {
        case .aceptada: "Esperando"
        case .match: "Café"
        default: nil
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            BlindRow(ficha: propuesta.otro, detail: propuesta.porqueParaTi)
            if let estado {
                Text(estado)
                    .font(.kithDato(13, .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
            }
            Image(systemName: "chevron.right")
                .font(.kithTexto(13, .bold))
                .foregroundStyle(Color.white.opacity(0.9))
                .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .contentShape(.rect)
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
                    .multilineTextAlignment(.leading)
                if let detail {
                    Text(detail)
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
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
