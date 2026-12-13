import SwiftUI

/// 04 Match: sitio y hora, y el estado de la quedada hasta el encuentro.
struct MeetupDetailView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let quedadaId: String
    /// Se abrió desde «He llegado» en la lista: marca la llegada en cuanto carga.
    var llegarAlAbrir = false

    @State private var quedada: Quedada?
    @State private var localId: String?
    @State private var hora: String?
    @State private var busy = false
    @State private var finding = false
    /// "Cambiar" sobre una propuesta (de Kith o de la otra persona): se abre el selector de siempre.
    @State private var cambiando = false
    @State private var encounter = Encounter()
    /// No llegó la quedada: "Reintentar" en vez de un esqueleto eterno.
    @State private var fallo = false
    /// El sello de "confirmada" cae sobre el ticket (Tier A, una vez por quedada).
    @State private var sellado = false
    /// Tier B: proponer, la otra persona llega.
    @State private var aterrizajes = 0
    @State private var juntas = false
    @State private var llegadaAlAbrirHecha = false
    /// "No puedo ir": diálogo de confirmación antes de cancelar.
    @State private var preguntarCancelar = false
    /// Sube al cancelar (vibración de confirmación) y al fallar una acción (vibración de error).
    @State private var cancelados = 0
    @State private var errores = 0
    /// Aviso flotante, sin bloquear: "ha cambiado mientras tanto", sin conexión…
    @State private var aviso: String?
    @Environment(\.scenePhase) private var scenePhase
    /// Ids de quedadas ya celebradas, separados por comas: el pico no se repite al volver a abrirlas.
    @AppStorage("kith.quedadas.selladas") private var selladas = ""

    /// El selector de sitio y hora está a la vista (no una propuesta por responder ni los estados posteriores).
    private var mostrandoSelector: Bool {
        guard let q = quedada else { return false }
        if cambiando { return q.sePuedeCambiar }
        guard q.estado == .eligiendo || q.estado == .propuesta else { return false }
        return !(q.estado == .propuesta && (q.propuestaPorKith || q.propuestaPorMi != true))
    }

    /// Esperando a la otra persona: se refresca cada 1,5 s.
    private var esperando: Bool {
        guard let q = quedada, !finding else { return false }
        return (q.estado == .llegado && !q.otroLlegado)
            || (q.estado == .propuesta && (q.yoAcepto == true || q.propuestaPorMi == true))
    }

    /// Cada cuánto se mira el servidor mientras la quedada está a la vista: deprisa si se espera al otro,
    /// cada 5 s mientras siga viva (un cambio o una cancelación del otro se ve sin recargar), nunca si ya terminó.
    private var sondeo: Double? {
        guard let q = quedada, !finding, scenePhase == .active else { return nil }
        if esperando { return 1.5 }
        return [.conectados, .cancelada].contains(q.estado) ? nil : 5
    }

    /// Qué pantalla toca: cambia la transición solo cuando cambia de verdad.
    private func pantalla(_ q: Quedada) -> String {
        if mostrandoSelector { return "selector" }
        if q.noLlegasteis { return "pasada" }
        return q.estado.rawValue
    }

    var body: some View {
        ScrollView {
            if let q = quedada {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        if mostrandoSelector {
                            picker(q)
                        } else if q.noLlegasteis {
                            pasada(q)
                        } else {
                            switch q.estado {
                            case .eligiendo, .propuesta: chooser(q)
                            case .confirmada: confirmed(q)
                            case .llegado: arrived(q)
                            case .conectados: connected(q)
                            case .cancelada: cancelled(q)
                            }
                        }
                    }
                    .id(pantalla(q))
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .scale(scale: 0.96).combined(with: .opacity), removal: .opacity))
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
            } else if fallo {
                FalloQuedadas(texto: "No hemos podido abrir la quedada") { Task { await cargar() } }
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, 40)
            } else {
                TicketFantasma()
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, 20)
            }
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(Theme.textPrimary)
        .tint(.white)
        .kithFondo(.match)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(mostrandoSelector ? .hidden : .automatic, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if mostrandoSelector, let q = quedada { botonProponer(q) }
        }
        .sensoryFeedback(Haptics.pico, trigger: sellado) { _, s in s }
        .sensoryFeedback(Haptics.aterriza, trigger: aterrizajes)
        .sensoryFeedback(Haptics.confirmar, trigger: cancelados)
        .sensoryFeedback(.error, trigger: errores)
        .overlay(alignment: .top) {
            if let aviso {
                AvisoFlotante(texto: aviso)
                    .padding(.top, 8)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    .onTapGesture { withAnimation(Movimiento.cambio) { self.aviso = nil } }
            }
        }
        .task(id: aviso) {
            guard let texto = aviso else { return }
            AccessibilityNotification.Announcement(texto).post()
            try? await Task.sleep(for: .seconds(3.5))
            if aviso == texto { withAnimation(Movimiento.cambio) { aviso = nil } }
        }
        .confirmationDialog("¿Cancelar el café?", isPresented: $preguntarCancelar, titleVisibility: .visible) {
            Button("Cancelar el café", role: .destructive) { cancelar() }
            Button("Seguir con el plan", role: .cancel) {}
        } message: {
            Text("Los dos veréis que esta vez no ha podido ser. Kith no dice quién lo ha cancelado.")
        }
        .task(id: app.recargas) { await cargar() }
        .task { if await ZonaKith.shared.actualizar(app) { await cargarSilencioso() } }
        .task(id: sondeo) {
            guard let cada = sondeo else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(cada))
                guard !Task.isCancelled, !busy else { continue }
                await cargarSilencioso()
            }
        }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { Task { await cargarSilencioso() } }
        }
        .refreshable { await cargar() }
        .fullScreenCover(isPresented: $finding, onDismiss: { Task { await cargar() } }) {
            if let q = quedada {
                EncounterFlowView(mode: .quedada(q), encounter: encounter)
            }
        }
    }

    // MARK: - Títulos

    private func titulo(_ texto: String) -> some View {
        Text(texto)
            .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func subtitulo(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(17, .semibold))
            .foregroundStyle(Theme.textPrimary.opacity(0.88))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func etiqueta(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(15, .bold))
            .foregroundStyle(Theme.textPrimary)
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)
    }

    private func nota(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(15, .semibold))
            .foregroundStyle(Theme.textPrimary.opacity(0.88))
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Elegir sitio y hora

    @ViewBuilder
    private func chooser(_ q: Quedada) -> some View {
        if q.estado == .propuesta, !cambiando, q.propuestaPorKith || q.propuestaPorMi != true {
            let deKith = q.propuestaPorKith
            VStack(alignment: .leading, spacing: 6) {
                titulo(deKith ? "Kith os ha buscado sitio" : "Te propone café")
                subtitulo("Con \(q.conQuien)").lineLimit(1)
            }
            .padding(.top, 6)
            PropuestaKithCard(
                quedada: q, titulo: deKith ? "Kith os propone" : "Te propone", ocupado: busy,
                onAceptar: { Task { await act(optimista: q.aceptando()) { try await $0.confirmar(quedada: q.id) } } },
                onCambiar: { empezarACambiar(q) })
            if deKith {
                nota("Elegido con vuestra disponibilidad, cerca de los dos. Si aceptáis los dos, queda cerrado.")
            }
            enlaceNoPuedo(q)
        } else {
            picker(q)
        }
    }

    // MARK: - Cambiar y cancelar

    /// Abre el selector con lo que hay ahora: "Proponer" no se enciende hasta que cambies algo.
    private func empezarACambiar(_ q: Quedada) {
        localId = q.local?.id ?? q.locales.first?.id
        hora = q.hora.flatMap { h in q.noLlegasteis ? nil : h } ?? q.huecos?.first(where: \.comun)?.hora ?? q.huecos?.first?.hora
        withAnimation(Movimiento.cambio) { cambiando = true }
    }

    /// "No puedo ir": enlace blanco discreto sobre el azul; pregunta antes de cancelar.
    private func enlaceNoPuedo(_ q: Quedada, texto: String = "No puedo ir") -> some View {
        Button(texto) { preguntarCancelar = true }
            .font(.kith(.subheadline, .semibold))
            .foregroundStyle(Theme.textPrimary)
            .underline()
            .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            .contentShape(.rect)
            .buttonStyle(.softPlain)
            .disabled(busy)
            .accessibilityHint("Cancela el café para los dos")
    }

    /// "Cambiar sitio u hora" sobre el azul, en cristal.
    private func enlaceCambiar(_ q: Quedada) -> some View {
        Button { empezarACambiar(q) } label: {
            Label("Cambiar sitio u hora", systemImage: "arrow.triangle.2.circlepath")
                .font(.kith(.subheadline, .bold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .kithGlass(in: Capsule())
        }
        .buttonStyle(.softPlain)
        .disabled(busy)
        .accessibilityHint("Tendrá que confirmarlo de nuevo")
    }

    private func cancelar() {
        guard let q = quedada else { return }
        Task {
            if await act(optimista: q.cancelando(), { [id = q.id] in try await $0.cancelar(quedada: id) }) {
                cancelados += 1
                AccessibilityNotification.Announcement("Café cancelado").post()
            }
        }
    }

    @ViewBuilder
    private func picker(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if cambiando {
                Button {
                    withAnimation(Movimiento.cambio) { cambiando = false }
                } label: {
                    Label(textoVolver(q), systemImage: "chevron.left")
                        .font(.kith(.subheadline, .bold))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(minHeight: Theme.minTouch)
                        .kithGlass(in: Capsule())
                }
                .buttonStyle(.softPlain)
            }
            titulo("¿Dónde os veis?").padding(.top, 6)
            subtitulo("Con \(q.conQuien)").lineLimit(1)
            PasosQuedada(actual: PasoQuedada(q)).padding(.vertical, 4)
        }

        if let aviso = avisoAlCambiar(q) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                Text(aviso).fixedSize(horizontal: false, vertical: true)
            }
            .font(.kithTexto(15, .semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .accessibilityElement(children: .combine)
        }

        if q.estado == .propuesta, q.propuestaPorMi == true, !cambiando {
            HStack(spacing: 10) {
                Image(systemName: "hourglass").symbolEffect(.pulse, isActive: !reduceMotion)
                Text("Has propuesto \(q.local?.nombre ?? "un sitio") · \(Formato.cuando(q.hora) ?? Formato.hora(q.hora)). Te avisamos cuando diga que sí.")
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.kithTexto(16, .semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .accessibilityElement(children: .combine)
        }

        MapaLocales(locales: q.locales, elegido: localId, onElegir: { id in
            withAnimation(Movimiento.cambio) { localId = id }
        })
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
            .strokeBorder(Theme.textPrimary.opacity(0.6), lineWidth: 1))
        .shadow(color: Theme.noche.opacity(0.22), radius: 20, y: 10)
        etiqueta("Dónde, cerca de los dos")
        VStack(spacing: 10) {
            ForEach(q.locales) { local in
                Button { withAnimation(Movimiento.cambio) { localId = local.id } } label: { LocalCard(local: local, selected: localId == local.id) }
                    .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(Haptics.elegir, trigger: localId)
        etiqueta("Cuándo")
        SelectorHora(huecos: huecos(q), hora: $hora)
        enlaceNoPuedo(q, texto: q.noLlegasteis ? "Dejarlo aquí" : "No puedo ir")
            .padding(.top, 4)
    }

    private func textoVolver(_ q: Quedada) -> String {
        if q.noLlegasteis { return "Volver" }
        switch q.estado {
        case .propuesta where q.propuestaPorKith: return "Volver a lo que propuso Kith"
        case .propuesta where q.propuestaPorMi != true: return "Volver a su propuesta"
        case .confirmada: return "Volver a vuestro café"
        default: return "Volver"
        }
    }

    /// Lo que pasa al proponer otra cosa: si ya había dicho que sí, tendrá que confirmarlo de nuevo.
    private func avisoAlCambiar(_ q: Quedada) -> String? {
        guard cambiando, !q.noLlegasteis else { return nil }
        if q.estado == .confirmada { return "Ya teníais café. Si lo cambias, tendrá que confirmarlo de nuevo." }
        if q.propuestaPorKith, q.otroAcepto == true { return "Ya había dicho que sí. Si lo cambias, tendrá que confirmarlo de nuevo." }
        return nil
    }

    /// Las horas del servidor (franjas de los dos); con un servidor antiguo, las franjas de Kith de la próxima semana.
    /// La hora que ya estaba propuesta sale siempre, aunque no esté en la lista.
    private func huecos(_ q: Quedada) -> [HuecoQuedada] {
        var lista = q.huecos ?? Self.horas().map { HuecoQuedada(hora: $0.iso, comun: false) }
        if let h = hora, !lista.contains(where: { $0.hora == h }), Formato.aunNoHaPasado(h) {
            lista.append(HuecoQuedada(hora: h, comun: false))
            lista.sort { (Formato.fecha($0.hora) ?? .distantFuture) < (Formato.fecha($1.hora) ?? .distantFuture) }
        }
        return lista
    }

    /// Proponer lo mismo que ya hay no cambia nada (y borraría el "sí" del otro): hace falta elegir otra cosa.
    private func esLoMismo(_ q: Quedada) -> Bool {
        guard q.estado != .eligiendo, !q.noLlegasteis else { return false }
        return localId == q.local?.id && hora == q.hora
    }

    /// "Proponer" fijo abajo sobre un velo azul: no se tapa con la barra de pestañas (oculta en esta pantalla).
    private func botonProponer(_ q: Quedada) -> some View {
        Button {
            guard let localId, let hora else { return }
            let optimista = q.locales.first { $0.id == localId }.map { q.proponiendo(local: $0, hora: hora) }
            Task {
                if await act(aterriza: true, optimista: optimista, { try await $0.proponer(quedada: q.id, localId: localId, hora: hora) }) {
                    cambiando = false
                }
            }
        } label: {
            if busy { ProgressView().tint(Theme.noche) } else { Text(proposeTitle(q)).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 16) }
        }
        .buttonStyle(BotonBlancoKith())
        .disabled(localId == nil || hora == nil || busy || esLoMismo(q))
        .accessibilityIdentifier("proponer")
        .padding(.horizontal, Theme.margin)
        .padding(.top, 18)
        .padding(.bottom, 8)
        .background {
            LinearGradient(colors: [Theme.accent.opacity(0), Theme.accent.opacity(0.85)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }

    private func proposeTitle(_ q: Quedada) -> String {
        if esLoMismo(q) { return "Elige otro sitio u hora" }
        guard q.locales.contains(where: { $0.id == localId }), let hora else { return "Proponer sitio y hora" }
        return "Proponer · \(Formato.cuando(hora) ?? Formato.hora(hora))"
    }

    // MARK: - Confirmada y en el sitio

    @ViewBuilder
    private func confirmed(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            titulo("Tenéis café")
            if let falta = Formato.cuentaAtras(q.hora) {
                Text("Os veis \(falta)")
                    .font(.kithDato(17, .semibold))
                    .foregroundStyle(Theme.textPrimary.opacity(0.88))
                    .contentTransition(.numericText())
            }
            PasosQuedada(actual: PasoQuedada(q)).padding(.vertical, 4)
        }
        .padding(.top, 6)
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { llegar(q) }, ocupado: busy,
                    permitirLlegar: Formato.esHoy(q.hora) || q.yoLlegado || app.encuentroSimulado || app.atajosDemo)
            .overlay(alignment: .topTrailing) {
                if sellado || yaCelebrada(q.id) {
                    sello
                        .transition(reduceMotion ? .opacity : .scale(scale: 1.6).combined(with: .opacity))
                }
            }
        if Formato.esHoy(q.hora) {
            nota("Cuando estés allí, pulsa «He llegado». Kith os guía el uno al otro.")
        }
        // Tres temas para el café, preparados con Claude (v1.5). Apagado: ver Funciones.deQueHablar.
        if Funciones.deQueHablar { BotonDeQueHablar(quedada: q) }
        TarjetaAvisos(quedada: q)
        if q.sePuedeCambiar { enlaceCambiar(q) }
        enlaceNoPuedo(q)
    }

    /// La hora pasó y no llegasteis a veros: volver a quedar o dejarlo.
    @ViewBuilder
    private func pasada(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            DosTazas(size: 72, juntas: false)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            VStack(alignment: .leading, spacing: 6) {
                titulo("No llegasteis a veros")
                subtitulo("El café era \(Formato.cuando(q.hora)?.lowercased() ?? "hace un rato")\(q.local.map { " en \($0.nombre)" } ?? ""). ¿Lo intentáis otro día?")
            }
            Button { empezarACambiar(q) } label: { Label("Volver a quedar", systemImage: "arrow.triangle.2.circlepath") }
                .buttonStyle(BotonBlancoKith())
                .disabled(busy)
            enlaceNoPuedo(q, texto: "Dejarlo aquí")
        }
        .entradaKith()
    }

    /// El sello de Kith sobre el ticket: la quedada está cerrada.
    private var sello: some View {
        PosoView(size: 64)
            .frame(width: 84, height: 84)
            .background(Color.white, in: Circle())
            .shadow(color: Theme.noche.opacity(0.22), radius: 12, y: 6)
            .rotationEffect(.degrees(-8))
            .offset(x: 10, y: -18)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func llegar(_ q: Quedada) {
        Task {
            encounter.finder.prepare()
            let token = encounter.finder.myTokenBase64
            await act { try await $0.llegado(quedada: q.id, niToken: token) }
            if quedada?.estado == .llegado || quedada?.yoLlegado == true { finding = true }
        }
    }

    @ViewBuilder
    private func arrived(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Group {
                titulo(q.otroLlegado ? "Los dos habéis llegado" : "Ya estás allí")
                subtitulo(q.otroLlegado ? "Pulsa Buscar y Kith os guía."
                    : q.sinSuMovil ? "No usa Kith en el móvil. Cuando os veáis, pulsa Buscar y confirmad que estáis juntos."
                    : "Esperando a que llegue. No hace falta que hagas nada.")
            }
            .id(q.otroLlegado)
            .transition(.opacity)
            PasosQuedada(actual: PasoQuedada(q)).padding(.vertical, 4)
        }
        .padding(.top, 6)
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { finding = true })
        enlaceNoPuedo(q)
    }

    @ViewBuilder
    private func connected(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            DosTazas(size: 72, juntas: juntas || reduceMotion)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            VStack(alignment: .leading, spacing: 6) {
                titulo("Ya sois kith")
                subtitulo("Ya está en tus kith. ¿Se lo presentas a alguien?")
            }
            Button("Ver en tus kith") { Haptics.confirmarAhora(); app.selectedTab = .red }
                .buttonStyle(BotonBlancoKith())
        }
        .entradaKith()
        .onAppear {
            guard !reduceMotion, !juntas else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(250))
                withAnimation(.spring(duration: 0.6, bounce: 0.3)) { juntas = true }
            }
        }
    }

    @ViewBuilder
    private func cancelled(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            DosTazas(size: 72, juntas: false)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            VStack(alignment: .leading, spacing: 6) {
                titulo("Esta vez no ha podido ser")
                subtitulo("No pasa nada. La semana que viene, más cafés.")
            }
            if AccionesQuedada.enCalendario(q) {
                Label("Lo tenías en tu calendario: bórralo desde Calendario.", systemImage: "calendar.badge.minus")
                    .font(.kithTexto(15, .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                    .onDisappear { AccionesQuedada.olvidarCalendario(q) }
            }
            Button("Ver tu tirada de esta semana") { Haptics.confirmarAhora(); app.selectedTab = .propuestas }
                .buttonStyle(BotonBlancoKith())
        }
        .entradaKith()
    }

    // MARK: - Datos

    private func cargar() async {
        guard let q = await app.intentar({ [quedadaId] in try await $0.quedada(id: quedadaId) }) else {
            if quedada == nil { fallo = true }
            return
        }
        fallo = false
        if quedada == nil {
            // Abrir una quedada ya confirmada enseña el sello quieto: el pico es solo en directo.
            if q.estado == .confirmada { marcarCelebrada(q.id) }
            quedada = q
        } else {
            aplicar(q)
        }
        await Recordatorios.shared.sincronizar(q)
        if localId == nil { localId = q.local?.id ?? q.locales.first?.id }
        if hora == nil { hora = q.hora ?? q.huecos?.first(where: \.comun)?.hora ?? q.huecos?.first?.hora }
        if app.cambiarQuedada {
            app.cambiarQuedada = false
            if q.sePuedeCambiar { empezarACambiar(q) }
        }
        if hora == nil { hora = Self.horas().first?.iso }
        if llegarAlAbrir, !llegadaAlAbrirHecha, q.estado == .confirmada || q.estado == .llegado {
            llegadaAlAbrirHecha = true
            llegar(q)
        }
        #if DEBUG
        if DebugNav.abrir == "cambiar" { empezarACambiar(q) }
        if ["buscar", "juntos"].contains(DebugNav.abrir ?? "") {
            var actual = q
            if q.estado == .propuesta, q.propuestaPorKith, let c = await app.intentar({ try await $0.confirmar(quedada: q.id) }) { actual = c; quedada = c }
            if actual.estado == .confirmada || actual.estado == .llegado { llegar(actual) }
        }
        #endif
    }

    /// Refresco mientras se espera a la otra persona: sin alertas ni reintentos.
    private func cargarSilencioso() async {
        guard let q = await app.intentar(reintentos: 0, silencioso: true, { [quedadaId] in try await $0.quedada(id: quedadaId) }),
              q != quedada else { return }
        aplicar(q)
        await Recordatorios.shared.sincronizar(q)
    }

    /// Con `optimista`, la pantalla cambia al instante y el servidor confirma detrás.
    /// Si el servidor dice que no (la otra persona la cambió o la canceló a la vez), se recarga lo de verdad
    /// y sale un aviso que no bloquea; sin conexión, vuelve a como estaba. Devuelve si salió bien.
    @discardableResult
    private func act(aterriza: Bool = false, optimista: Quedada? = nil,
                     _ op: @escaping @Sendable (any KithService) async throws -> Quedada) async -> Bool {
        busy = true
        defer { busy = false }
        let antes = quedada
        if let optimista, optimista != antes {
            if aterriza { aterrizajes += 1 }
            aplicar(optimista)
        }
        do {
            let q = try await op(app.service)
            if app.sinServidor { app.sinServidor = false }
            if aterriza, optimista == nil { aterrizajes += 1 }
            if q != quedada { aplicar(q) }
            await Recordatorios.shared.sincronizar(q)
            return true
        } catch is CancellationError {
            if optimista != nil, let antes { aplicar(antes) }
            return false
        } catch KithError.servidor(let texto) {
            errores += 1
            withAnimation(Movimiento.cambio) { aviso = texto }
            if let q = await app.intentar(reintentos: 0, silencioso: true, { [quedadaId] in try await $0.quedada(id: quedadaId) }) {
                aplicar(q)
                await Recordatorios.shared.sincronizar(q)
            } else if optimista != nil, let antes {
                aplicar(antes)
            }
            return false
        } catch {
            errores += 1
            if optimista != nil, let antes { aplicar(antes) }
            withAnimation(Movimiento.cambio) { aviso = "Sin conexión con Kith. Prueba otra vez." }
            return false
        }
    }

    /// Pone la quedada nueva con su transición; si acaba de quedar confirmada, el sello cae 280 ms después.
    private func aplicar(_ nuevo: Quedada) {
        let antes = quedada
        if antes?.otroLlegado == false, nuevo.otroLlegado, nuevo.estado == .llegado { aterrizajes += 1 }
        // Si la otra persona la cambia o la cancela mientras eliges, se ve lo nuevo (no se pisa a ciegas).
        if cambiando, let antes, !busy,
           antes.estado != nuevo.estado || antes.hora != nuevo.hora || antes.local?.id != nuevo.local?.id {
            cambiando = false
            withAnimation(Movimiento.cambio) { aviso = nuevo.estado == .cancelada ? "Esta vez no ha podido ser" : "Ha cambiado mientras tanto" }
        }
        if !nuevo.sePuedeCambiar { cambiando = false }
        // El evento que guardaste ya no es el café de ahora: se avisa una vez y se deja de marcar "En tu calendario".
        if let antes, nuevo.estado != .cancelada, AccionesQuedada.enCalendario(antes),
           antes.hora != nuevo.hora || antes.local?.id != nuevo.local?.id {
            AccionesQuedada.olvidarCalendario(antes)
            withAnimation(Movimiento.cambio) { aviso = "Ha cambiado: actualiza el evento de tu calendario" }
        }
        withAnimation(reduceMotion ? Movimiento.fundido : Movimiento.llegada) { quedada = nuevo }
        guard antes?.estado != .confirmada, nuevo.estado == .confirmada, !yaCelebrada(nuevo.id) else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            withAnimation(reduceMotion ? Movimiento.fundido : Movimiento.pico) { sellado = true }
            AccessibilityNotification.Announcement("Café confirmado. \(Formato.cuando(nuevo.hora) ?? "")").post()
            marcarCelebrada(nuevo.id)
        }
    }

    private func yaCelebrada(_ id: String) -> Bool {
        selladas.split(separator: ",").contains { $0 == id }
    }

    private func marcarCelebrada(_ id: String) {
        guard !yaCelebrada(id) else { return }
        selladas = selladas.isEmpty ? id : selladas + "," + id
    }

    /// Solo si el servidor no manda `huecos` (versión antigua): las franjas de Kith (10:00, 13:30 y 18:00, hora de Madrid)
    /// de los próximos 7 días, al menos 1 h vista, que el servidor siempre acepta.
    static func horas(now: Date = .now) -> [(label: String, iso: String)] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Madrid") ?? .current
        let iso = ISO8601DateFormatter()
        let hoy = cal.startOfDay(for: now)
        let fechas = (0...7).flatMap { dia -> [Date] in
            guard let d = cal.date(byAdding: .day, value: dia, to: hoy) else { return [] }
            return [(10, 0), (13, 30), (18, 0)].compactMap { cal.date(bySettingHour: $0.0, minute: $0.1, second: 0, of: d) }
        }
        return fechas.filter { $0 > now.addingTimeInterval(3600) }.map { d in (Formato.hora(iso.string(from: d)), iso.string(from: d)) }
    }
}

/// Sitio: nombre, barrio y minutos para los dos. El elegido es blanco con tinta noche; el resto, cristal.
struct LocalCard: View {
    let local: Local
    let selected: Bool

    var body: some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if local.patrocinado { MarcaPatrocinado(sobreBlanco: selected) }
                Text(local.nombre)
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .lineLimit(1).minimumScaleFactor(0.8)
                Text(local.barrio)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
                    .lineLimit(1)
                if let minutos = local.minutosDeLosDos {
                    Label(minutos, systemImage: "figure.walk")
                        .font(.kithDato(15, .semibold, relativeTo: .footnote))
                        .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
                if let oferta = local.oferta, !oferta.isEmpty {
                    ChipVentaja(oferta: oferta, sobreBlanco: selected).padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.kith(.title2))
                .foregroundStyle(selected ? Theme.accent : Theme.textPrimary.opacity(0.7))
                .symbolEffect(.bounce, value: selected)
        }
        .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
        .padding(16)
        .background { if selected { forma.fill(Color.white) } }
        .modifier(CristalSiNo(activo: !selected, forma: forma))
        .shadow(color: selected ? Theme.noche.opacity(0.22) : .clear, radius: 16, y: 8)
        .scaleEffect(selected ? 1.02 : 1)
        .animation(Movimiento.cambio, value: selected)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Hora en dos líneas: el día arriba, la hora en Allo con cifras tabulares abajo.
struct HoraChip: View {
    let iso: String
    let selected: Bool
    /// Les va bien a los dos: un punto bajo la hora.
    var comun = false
    /// Con la tira de días encima, el día sobra.
    var conDia = true

    var body: some View {
        let fecha = Formato.fecha(iso) ?? .now
        let es = Locale(identifier: "es_ES")
        let cal = Calendar.current
        let dia = cal.isDateInToday(fecha) ? "Hoy" : cal.isDateInTomorrow(fecha) ? "Mañana"
            : fecha.formatted(.dateTime.weekday(.abbreviated).day().locale(es))
        let forma = RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
        VStack(spacing: 2) {
            if conDia {
                Text(dia).font(.kithTexto(15, .semibold))
                    .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
            }
            Text(fecha.formatted(.dateTime.hour().minute().locale(es))).font(.kithDato(20, .semibold)).monospacedDigit()
            if !conDia {
                Circle()
                    .fill(comun ? (selected ? Theme.accent : Theme.textPrimary) : .clear)
                    .frame(width: 5, height: 5)
            }
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: 60)
        .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
        .background { if selected { forma.fill(Color.white) } }
        .modifier(CristalSiNo(activo: !selected, forma: forma))
        .shadow(color: selected ? Theme.noche.opacity(0.22) : .clear, radius: 16, y: 8)
        .scaleEffect(selected ? 1.02 : 1)
        .animation(Movimiento.cambio, value: selected)
        .sensoryFeedback(Haptics.elegir, trigger: selected) { _, ahora in ahora }
        .accessibilityElement(children: .combine)
        .accessibilityValue(comun ? "Os va bien a los dos" : "")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Cristal solo en lo no elegido (lo elegido va en blanco).
private struct CristalSiNo<S: Shape>: ViewModifier {
    let activo: Bool
    let forma: S

    @ViewBuilder func body(content: Content) -> some View {
        if activo { content.kithGlass(in: forma) } else { content }
    }
}
