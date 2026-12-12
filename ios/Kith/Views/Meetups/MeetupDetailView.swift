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
    /// Ids de quedadas ya celebradas, separados por comas: el pico no se repite al volver a abrirlas.
    @AppStorage("kith.quedadas.selladas") private var selladas = ""

    /// El selector de sitio y hora está a la vista (no una propuesta por responder ni los estados posteriores).
    private var mostrandoSelector: Bool {
        guard let q = quedada, q.estado == .eligiendo || q.estado == .propuesta else { return false }
        let esperaMiRespuesta = q.estado == .propuesta && (q.propuestaPorKith || q.propuestaPorMi != true)
        return !(esperaMiRespuesta && !cambiando)
    }

    /// Esperando a la otra persona: se refresca sola cada 4 s.
    private var esperando: Bool {
        guard let q = quedada, !finding else { return false }
        return (q.estado == .llegado && !q.otroLlegado)
            || (q.estado == .propuesta && (q.yoAcepto == true || q.propuestaPorMi == true))
    }

    var body: some View {
        ScrollView {
            if let q = quedada {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        switch q.estado {
                        case .eligiendo, .propuesta: chooser(q)
                        case .confirmada: confirmed(q)
                        case .llegado: arrived(q)
                        case .conectados: connected(q)
                        case .cancelada: cancelled(q)
                        }
                    }
                    .id(q.estado)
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
        .task { await cargar() }
        .task { if await ZonaKith.shared.actualizar(app) { await cargarSilencioso() } }
        .task(id: esperando) {
            while esperando, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled, !busy else { continue }
                await cargarSilencioso()
            }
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
                onCambiar: { withAnimation(Movimiento.cambio) { cambiando = true } })
            if deKith {
                nota("Elegido con vuestra disponibilidad y a mitad de camino. Si aceptáis los dos, queda cerrado.")
            }
        } else {
            picker(q)
        }
    }

    @ViewBuilder
    private func picker(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if cambiando, q.estado == .propuesta, q.propuestaPorKith || q.propuestaPorMi != true {
                Button {
                    withAnimation(Movimiento.cambio) { cambiando = false }
                } label: {
                    Label(q.propuestaPorKith ? "Volver a lo que propuso Kith" : "Volver a su propuesta", systemImage: "chevron.left")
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

        if q.estado == .propuesta, q.propuestaPorMi == true {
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
        etiqueta("Dónde, a mitad de camino")
        VStack(spacing: 10) {
            ForEach(q.locales) { local in
                Button { withAnimation(Movimiento.cambio) { localId = local.id } } label: { LocalCard(local: local, selected: localId == local.id) }
                    .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(Haptics.elegir, trigger: localId)
        etiqueta("Cuándo")
        let base = Self.horas()
        let horas = hora.map { h in base.contains { $0.iso == h } ? base : [(Formato.hora(h), h)] + base } ?? base
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(horas, id: \.iso) { h in
                Button { withAnimation(Movimiento.cambio) { hora = h.iso } } label: { HoraChip(iso: h.iso, selected: hora == h.iso) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// "Proponer" fijo abajo sobre un velo azul: no se tapa con la barra de pestañas (oculta en esta pantalla).
    private func botonProponer(_ q: Quedada) -> some View {
        Button {
            guard let localId, let hora else { return }
            let optimista = q.locales.first { $0.id == localId }.map { q.proponiendo(local: $0, hora: hora) }
            Task { await act(aterriza: true, optimista: optimista) { try await $0.proponer(quedada: q.id, localId: localId, hora: hora) } }
        } label: {
            if busy { ProgressView().tint(.white) } else { Text(proposeTitle(q)).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 16) }
        }
        .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
        .disabled(localId == nil || hora == nil || busy)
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
            Button("Ver en tus kith") { app.selectedTab = .red }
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
            Button("Ver tu tirada de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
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
        if app.cambiarQuedada {
            app.cambiarQuedada = false
            cambiando = true
        }
        if q.propuestaPor == "yo" { cambiando = false }
        if localId == nil { localId = q.local?.id ?? q.locales.first?.id }
        if hora == nil { hora = q.hora }
        if hora == nil { hora = Self.horas().first?.iso }
        if llegarAlAbrir, !llegadaAlAbrirHecha, q.estado == .confirmada || q.estado == .llegado {
            llegadaAlAbrirHecha = true
            llegar(q)
        }
        #if DEBUG
        if DebugNav.abrir == "cambiar" { cambiando = true }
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

    /// Con `optimista`, la pantalla cambia al instante y el servidor confirma detrás; si falla, vuelve a como estaba.
    private func act(aterriza: Bool = false, optimista: Quedada? = nil,
                     _ op: @escaping @Sendable (any KithService) async throws -> Quedada) async {
        busy = true
        defer { busy = false }
        let antes = quedada
        if let optimista, optimista != antes {
            if aterriza { aterrizajes += 1 }
            aplicar(optimista)
        }
        if let q = await app.intentar(op) {
            if aterriza, optimista == nil { aterrizajes += 1 }
            if q != quedada { aplicar(q) }
            await Recordatorios.shared.sincronizar(q)
        } else if optimista != nil, let antes {
            withAnimation(reduceMotion ? Movimiento.fundido : Movimiento.cambio) { quedada = antes }
        }
    }

    /// Pone la quedada nueva con su transición; si acaba de quedar confirmada, el sello cae 280 ms después.
    private func aplicar(_ nuevo: Quedada) {
        let antes = quedada
        if antes?.otroLlegado == false, nuevo.otroLlegado, nuevo.estado == .llegado { aterrizajes += 1 }
        if nuevo.propuestaPor == "yo" { cambiando = false }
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

    static func horas(now: Date = .now) -> [(label: String, iso: String)] {
        let cal = Calendar.current
        let iso = ISO8601DateFormatter()
        func at(_ dayOffset: Int, _ h: Int, _ m: Int) -> Date? {
            guard let day = cal.date(byAdding: .day, value: dayOffset, to: now) else { return nil }
            return cal.date(bySettingHour: h, minute: m, second: 0, of: day)
        }
        let candidates = [at(0, 18, 30), at(1, 9, 0), at(1, 13, 30), at(2, 9, 0), at(2, 18, 30)]
        return candidates.compactMap { $0 }.filter { $0 > now }.prefix(4).map { d in
            (Formato.hora(iso.string(from: d)), iso.string(from: d))
        }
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
                Text(local.nombre)
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .lineLimit(1).minimumScaleFactor(0.8)
                Text(local.barrio)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
                    .lineLimit(1)
                if let minutos = local.textoMinutos {
                    Text(minutos)
                        .font(.kithDato(15, .semibold, relativeTo: .footnote))
                        .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
                        .lineLimit(1)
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

    var body: some View {
        let fecha = Formato.fecha(iso) ?? .now
        let es = Locale(identifier: "es_ES")
        let cal = Calendar.current
        let dia = cal.isDateInToday(fecha) ? "Hoy" : cal.isDateInTomorrow(fecha) ? "Mañana"
            : fecha.formatted(.dateTime.weekday(.abbreviated).day().locale(es))
        let forma = RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
        VStack(spacing: 2) {
            Text(dia).font(.kithTexto(15, .semibold))
                .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
            Text(fecha.formatted(.dateTime.hour().minute().locale(es))).font(.kithDato(20, .semibold)).monospacedDigit()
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
