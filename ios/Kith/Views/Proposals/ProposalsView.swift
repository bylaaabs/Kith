import SwiftUI

/// 03 La tirada de la semana: tres propuestas a ciegas, una por pantalla, y se acaba.
/// Si estás en el sitio de un evento, el evento va primero (misma pantalla, misma barra de pestañas).
struct ProposalsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.scenePhase) private var scenePhase
    @State private var semana: PropuestasSemana?
    @State private var error: String?
    @State private var cargando = false
    @State private var eventoServidor: Evento?
    @State private var busy: String?
    @State private var sobres = SobresControl()
    @State private var salida: (id: String, arriba: Bool)?
    @State private var arrastre: CGFloat = 0
    @State private var altoTarjeta: CGFloat = 0
    @State private var porQue: Propuesta?
    @State private var matchCon: Propuesta?
    @State private var pasadaReciente: Propuesta?
    @State private var avisoEvento = false
    @State private var abrirEvento = false
    /// Sube al cerrar o restaurar la tarjeta: el valor real vive en UserDefaults (EventoCerrado).
    @State private var cierres = 0
    @State private var avisoCierre = false
    @State private var aceptadas = 0
    @State private var pasadas = 0
    @State private var fallos = 0
    @State private var deshechas = 0
    @State private var huboMatch = false

    private var baraja: [Propuesta] {
        (semana?.propuestas ?? []).filter { $0.estado == .pendiente || $0.estado == .aceptada }
    }
    /// Las que has aceptado y esperan el sí de la otra persona: se vigilan mientras miras la pestaña.
    private var esperando: [String] { baraja.filter { $0.estado == .aceptada }.map(\.id) }

    /// El evento viene siempre del servidor ("Estoy en el evento" solo simula la ubicación).
    private var evento: Evento? { eventoServidor }
    private var enEvento: Bool { evento.map(app.estaEnEvento) ?? false }
    private var tarjetaCerrada: Bool { _ = cierres; return evento.map { EventoCerrado.estaCerrado($0.id) } ?? false }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                cabecera.padding(.horizontal, Theme.margin)
                if let evento, !tarjetaCerrada {
                    if enEvento {
                        EventHeroCard(evento: evento, onEntrar: { abrirEvento = true }, onCerrar: { cerrarTarjeta(evento) })
                            .padding(.horizontal, Theme.margin)
                            .transition(salidaTarjeta)
                    } else {
                        EventChip(evento: evento, distancia: app.ubicacion.distancia(a: evento),
                                  onAbrir: { abrirEvento = true }, onCerrar: { cerrarTarjeta(evento) })
                            .padding(.horizontal, Theme.margin)
                        .transition(salidaTarjeta)
                    }
                }
                // La elección de los 6 sobres no se funde con la pantalla: sus sobres entran con escala.
                contenido
                    .entradaKith(0.12, sinFundido: semana?.requiereEleccion == true)
            }
            .padding(.top, 8)
            .padding(.bottom, 12)
            .foregroundStyle(.white)
            .overlay(alignment: .bottom) { avisoDeshacer }
            .overlay(alignment: .top) { toastCierre }
            .kithFondo(.propuestas)
            .animation(.smooth, value: enEvento)
            .animation(reduceMotion ? .easeOut(duration: 0.2) : .smooth(duration: 0.45), value: tarjetaCerrada)
            .animation(.smooth, value: avisoCierre)
            .task(id: avisoCierre) {
                guard avisoCierre else { return }
                try? await Task.sleep(for: .seconds(voiceOver ? 6 : 2.5))
                if !Task.isCancelled { avisoCierre = false }
            }
            .sensoryFeedback(Haptics.pulsar, trigger: cierres)
            .animation(.smooth, value: pasadaReciente?.id)
            .barraKith()
            .onChange(of: abrirEvento) { _, abierto in
                guard !abierto else { return }
                vigilarUbicacion() // EventView la para al salir: Hoy sigue mirando la geocerca.
                Task { if let e = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventoActual() }) { eventoServidor = e } }
            }
            .navigationDestination(isPresented: $abrirEvento) {
                if let evento { EventView(evento: evento) }
            }
            .sheet(item: $porQue) { PorQueSheet(propuesta: $0, demo: app.usuario?.demo == true) }
            .fullScreenCover(item: $matchCon) { p in
                MatchView(propuesta: p, onElegir: { matchCon = nil; abrir(p) },
                          onCambiar: { matchCon = nil; app.cambiarQuedada = true; abrir(p) }, onCerrar: { matchCon = nil })
            }
            .background {
                Color.clear.sheet(isPresented: $avisoEvento) {
                    if let evento, !tarjetaCerrada {
                        EventoAvisoSheet(evento: evento) { avisoEvento = false; abrirEvento = true }
                    }
                }
            }
            .task(id: app.recargas) { await cargar() }
            .task(id: esperando) { await vigilarAceptadas() }
            .task(id: pasadaReciente?.id) { await caducarDeshacer() }
            .task { await vigilarCartasNuevas() }
            .task(id: evento?.id) { vigilarUbicacion() }
            .onChange(of: enEvento) { _, dentro in if dentro { avisarEvento() } }
            .onChange(of: app.selectedTab) { _, t in if t != .propuestas { abrirEvento = false } }
            .onChange(of: scenePhase) { _, fase in if fase == .active { Task { await cargar() } } }
            // Al entrar en el evento la ubicación sigue: EventView hace el check-in solo al cruzar la geocerca.
            .onDisappear { if !abrirEvento { app.ubicacion.parar() } }
            .sensoryFeedback(.impact(weight: .medium), trigger: aceptadas)
            .sensoryFeedback(.impact(weight: .light), trigger: pasadas)
            .sensoryFeedback(Haptics.aviso, trigger: fallos)
            .sensoryFeedback(Haptics.aterriza, trigger: deshechas)
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Esta semana")
                .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(Tirada.textoCuentaAtras())
                .font(.kithTexto(15, .medium))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        // Solo demo: pulsación larga en la cabecera restaura la tarjeta del evento para ensayar.
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: 0.8) {
            guard app.usuario?.demo == true, let evento else { return }
            EventoCerrado.restaurar(evento.id)
            cierres += 1
        }
    }

    private var salidaTarjeta: AnyTransition {
        reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity)
    }

    private func cerrarTarjeta(_ evento: Evento) {
        EventoCerrado.cerrar(evento.id)
        cierres += 1
        avisoCierre = true
    }

    private var toastCierre: some View {
        Group {
            if avisoCierre {
                Text("Lo tienes en Quedadas › Eventos")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .frame(minHeight: Theme.minTouch)
                    .kithGlass(in: Capsule())
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if semana == nil, let error {
            deslizable { fallo(error) }
        } else if semana == nil {
            CargandoSobre(tinta: .white).frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if baraja.isEmpty, semana?.requiereEleccion != true {
            deslizable { final }
        } else {
            if let s = semana, s.requiereEleccion, let e = s.eleccion {
                EleccionSeisView(candidatas: e.candidatas, elegir: e.elegir, semana: s.semana) { ids in await elegir(ids) }
                    .transition(reduceMotion ? .opacity : .asymmetric(insertion: .identity, removal: .scale(scale: 0.01)))
            } else {
                SobresHoy(baraja: baraja, control: sobres) { p in tarjeta(p) }
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.01))
            }
        }
    }

    /// Estados sin baraja: centrados y con "tirar para actualizar".
    private func deslizable<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        ScrollView {
            c().containerRelativeFrame(.vertical)
        }
        .scrollIndicators(.hidden)
        .refreshable { await cargar() }
    }

    private func tarjeta(_ p: Propuesta) -> some View {
        let saliendo = salida?.id == p.id
        let arriba = salida?.arriba ?? true
        let dy = sobres.fase.abiertoId == p.id ? min(0, arrastre) : 0
        return ProposalCard(
            propuesta: p,
            busy: busy == p.id,
            onPorQue: { porQue = p },
            onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { altoTarjeta = $0 }
            .offset(y: saliendo ? (arriba ? -1000 : 0) : dy)
            .scaleEffect(saliendo && !arriba ? 0.85 : 1)
            .rotationEffect(.degrees(saliendo && arriba && !reduceMotion ? -4 : 0))
            .opacity(saliendo ? 0 : 1)
            .simultaneousGesture(deslizarArriba(p))
    }

    /// Deslizar hacia arriba = "Quiero conocerte". Solo desde la fila de botones, bajo la carta:
    /// la carta tiene su propio scroll y leerla no puede aceptar el café por accidente.
    private func deslizarArriba(_ p: Propuesta) -> some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { v in
                guard p.estado == .pendiente, busy == nil, desdeLosBotones(v.startLocation),
                      abs(v.translation.height) > abs(v.translation.width) * 1.5 else { return }
                arrastre = v.translation.height
            }
            .onEnded { v in
                let acepta = p.estado == .pendiente && busy == nil && desdeLosBotones(v.startLocation)
                    && v.translation.height < -140 && abs(v.translation.height) > abs(v.translation.width) * 1.5
                withAnimation(.spring(duration: 0.35)) { arrastre = 0 }
                if acepta { Task { await responder(p, acepta: true) } }
            }
    }

    /// La fila de "Ahora no" y "Quiero conocerte" (56 pt de alto) más el hueco de 16 pt que la separa de la carta.
    private func desdeLosBotones(_ punto: CGPoint) -> Bool {
        guard altoTarjeta > 0 else { return false }
        return punto.y > altoTarjeta - 72
    }

    /// Fin de la tirada: empuja fuera de la app, no a seguir mirando.
    private var final: some View {
        VStack(spacing: 16) {
            DosTazas(size: 96)
            Text(huboMatch || tieneMatch ? "Café en marcha. Nos vemos en el bar." : "Ya está por esta semana.")
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                .multilineTextAlignment(.center)
            Text(semana?.nadieEncaja == true && !(huboMatch || tieneMatch)
                 ? "Esta semana no hay nadie que encaje. Te escribimos cuando lo haya."
                 : "Nuevas el lunes. Mientras, deja el móvil: lo bueno pasa en persona.")
                .font(.kithTexto(16))
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
            if huboMatch || tieneMatch {
                Button("Ver mis quedadas") { app.selectedTab = .quedadas }
                    .buttonStyle(BotonBlancoKith())
                    .frame(maxWidth: 260)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
    }

    /// Error al traer la semana (no de red: eso lo enseña SinServidorView): qué ha pasado y reintentar.
    private func fallo(_ texto: String) -> some View {
        VStack(spacing: 16) {
            DosTazas(size: 80, juntas: false)
            Text("No hemos podido traer tus cafés.")
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                .multilineTextAlignment(.center)
            Text(texto)
                .font(.kithTexto(16))
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
            Button {
                Task { await cargar() }
            } label: {
                if cargando { ProgressView().tint(Theme.noche) } else { Text("Reintentar") }
            }
            .buttonStyle(BotonBlancoKith())
            .frame(maxWidth: 260)
            .disabled(cargando)
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
    }

    /// "Has pasado · Deshacer" unos segundos después de pasar.
    @ViewBuilder
    private var avisoDeshacer: some View {
        if let p = pasadaReciente {
            HStack(spacing: 12) {
                Text("Has pasado")
                    .font(.kithTexto(16, .medium))
                Spacer(minLength: 8)
                Button { Task { await deshacer(p) } } label: {
                    Text("Deshacer")
                        .font(.kithTexto(16, .semibold))
                        .padding(.horizontal, 16)
                        .frame(minHeight: Theme.minTouch)
                        .foregroundStyle(Theme.noche)
                        .background(Color.white, in: .capsule)
                }
                .buttonStyle(.softPlain)
            }
            .foregroundStyle(.white)
            .padding(.leading, 20)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .kithGlass(in: Capsule())
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 16)
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        }
    }

    private var tieneMatch: Bool { semana?.propuestas.contains { $0.estado == .match } ?? false }

    private func cargar() async {
        guard !cargando else { return }
        cargando = true
        defer { cargando = false }
        async let e = app.intentar(silencioso: true) { try await $0.eventoActual() }
        await traerSemana()
        if let ev = await e { eventoServidor = ev }
        if enEvento { avisarEvento() }
        #if DEBUG
        if DebugNav.abrir == "match", matchCon == nil, let m = semana?.propuestas.first(where: { $0.estado == .match }) {
            try? await Task.sleep(for: .seconds(1)); matchCon = m
        }
        if DebugNav.abrir == "guion" { await guion() }
        if let p = baraja.first {
            if ["porque", "aceptar", "abrir"].contains(DebugNav.abrir ?? "") { sobres.abrir(p.id); try? await Task.sleep(for: .seconds(1.2)) }
            if DebugNav.abrir == "porque" { porQue = p }
            if DebugNav.abrir == "aceptar" { try? await Task.sleep(for: .seconds(1)); await responder(p, acepta: true) }
        }
        #endif
    }

    #if DEBUG
    /// `-kithAbrir guion`: recorre los sobres solo, para grabar vídeo sin tocar la pantalla.
    private func guion() async {
        avisoEvento = false
        let ids = baraja.map(\.id)
        guard ids.count >= 3 else { return }
        func espera(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        await espera(3)
        for paso in [ids[0], ids[0], ids[1], ids[2], ids[2]] { sobres.toca(paso); await espera(2.5) }
        sobres.toca(ids[1]); await espera(2.5)
        if let p = baraja.first(where: { $0.id == ids[1] }) { await responder(p, acepta: false) }
        await espera(3)
        if let p = pasadaReciente { await deshacer(p) }
        await espera(2)
        sobres.toca(ids[1]); await espera(2.5)
        if let p = baraja.first(where: { $0.id == ids[1] }) { await responder(p, acepta: true) }
    }
    #endif

    /// GET /api/propuestas con un reintento. Sin red y sin nada que enseñar: SinServidorView.
    /// Otro error (429, 500...): bloque con "Reintentar" si aún no hay semana; si la hay, se queda la que había.
    private func traerSemana() async {
        for intento in 0..<2 {
            do {
                let s = try await app.service.propuestas()
                if app.sinServidor { app.sinServidor = false }
                error = nil
                aplicar(s)
                return
            } catch KithError.sinRespuesta {
                if Task.isCancelled { return }
                if intento == 0 { try? await Task.sleep(for: .milliseconds(600)); continue }
                if semana == nil { app.sinServidor = true }
            } catch {
                if Task.isCancelled { return }
                if semana == nil { self.error = error.localizedDescription; fallos += 1 }
            }
            return
        }
    }

    /// Pone la semana nueva, mantiene la página y, si alguna aceptada ya es match, lo enseña.
    private func aplicar(_ s: PropuestasSemana) {
        withAnimation(.snappy) { semana = s }
        sobres.recarga(baraja.map(\.id))
        // Solo las que aceptaste tú (en este iPhone o en otro) y aún no has visto: nunca una cita antigua.
        for p in s.propuestas where p.estado == .aceptada { Self.recordar(p.id, en: Self.claveAceptadas) }
        if let m = s.propuestas.first(where: { $0.estado == .match && Self.recordado($0.id, en: Self.claveAceptadas) && !Self.recordado($0.id, en: Self.claveMatches) }) {
            mostrarMatch(m)
        }
    }

    private func vigilarUbicacion() {
        guard let evento, evento.lat != nil, !app.simularEnEvento else { return }
        app.ubicacion.vigilar()
    }

    /// La hoja del evento sale una sola vez por evento.
    private func avisarEvento() {
        guard let evento, !EventoCerrado.estaCerrado(evento.id) else { return }
        let clave = "kith.eventoAvisado.\(evento.id)"
        guard !UserDefaults.standard.bool(forKey: clave) else { return }
        UserDefaults.standard.set(true, forKey: clave)
        avisoEvento = true
    }

    private func responder(_ p: Propuesta, acepta: Bool) async {
        guard busy == nil else { return }
        busy = p.id
        defer { busy = nil }
        if acepta { aceptadas += 1 } else { pasadas += 1 }
        if acepta, sobres.fase.abiertoId == p.id { return await guardarYEnviar(p) }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.55, bounce: 0.15)) {
            salida = (p.id, acepta)
        }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: acepta) }) else {
            fallos += 1
            withAnimation(.spring) { salida = nil }
            return
        }
        if nueva.estado == .aceptada {
            Self.recordar(nueva.id, en: Self.claveAceptadas)
            // Se queda en la baraja esperando el sí; la tirada pasa a la siguiente que falte por decidir.
            actualizar(nueva)
            withAnimation(.spring(duration: 0.5, bounce: 0.2)) { salida = nil }
            sobres.relevo(a: baraja.first { $0.estado == .pendiente && $0.id != p.id }?.id)
            return
        }
        actualizar(nueva)
        salida = nil
        if nueva.estado == .pasada { pasadaReciente = nueva }
    }

    /// "Quiero conocerte" con el sobre abierto: la carta vuelve al sobre, se cierra con su sello y, cuando el
    /// servidor confirma, sube a la isla despacio. Si falla, el sobre se vuelve a abrir con la carta.
    private func guardarYEnviar(_ p: Propuesta) async {
        let peticion = Task { await app.intentar({ try await $0.responder(propuesta: p.id, acepta: true) }) }
        await sobres.guardar()
        guard let nueva = await peticion.value else {
            fallos += 1
            sobres.relevo(a: p.id)
            return
        }
        VueloIslaPresentador.shared.lanzar(desde: sobres.marcoAbierto, texto: "Aceptada", reducir: reduceMotion, alTerminar: nil, ritmo: 1.7)
        // Deja ver el sobre subiendo antes de abrir el siguiente.
        try? await Task.sleep(for: .seconds(reduceMotion ? 0.2 : 1.4))
        if nueva.estado == .aceptada {
            Self.recordar(nueva.id, en: Self.claveAceptadas)
            actualizar(nueva)
            sobres.relevo(a: baraja.first { $0.estado == .pendiente && $0.id != p.id }?.id)
            return
        }
        actualizar(nueva)
    }

    /// Cambia una propuesta en la semana; si sale de la baraja, pasa a la siguiente; si es match, lo enseña.
    private func actualizar(_ nueva: Propuesta) {
        guard let i = semana?.propuestas.firstIndex(where: { $0.id == nueva.id }) else { return }
        withAnimation(.snappy) { semana?.propuestas[i] = nueva }
        sobres.recarga(baraja.map(\.id))
        if nueva.estado == .match {
            huboMatch = true
            mostrarMatch(nueva)
        }
    }

    /// Demo con dos iPhone (atajos activos): la carta de la otra persona llega cuando termina su alta.
    /// Mientras Hoy está abierto se mira cada 4 s y solo se toca la tirada si hay cartas nuevas.
    private func vigilarCartasNuevas() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(4))
            guard app.atajosDemo, busy == nil, semana?.requiereEleccion != true, salida == nil, matchCon == nil, let actual = semana,
                  let s = await app.intentar(reintentos: 0, silencioso: true, { try await $0.propuestas() }) else { continue }
            // Cartas nuevas (alguien del equipo se ha dado de alta) o una solicitud nueva (la otra persona ha dicho que sí).
            let firma = { (ps: [Propuesta]) in ps.map { "\($0.id)|\($0.estado.rawValue)|\($0.teLoPide == true)" } }
            guard firma(s.propuestas) != firma(actual.propuestas) else { continue }
            aplicar(s)
        }
    }

    /// Las tres que has elegido pasan a ser tus sobres. Si falla (por ejemplo alguien ya se llenó), se vuelve a pedir la semana.
    private func elegir(_ ids: [String]) async {
        guard let nueva = await app.intentar({ try await $0.elegir(ids: ids) }) else {
            fallos += 1
            await traerSemana()
            return
        }
        withAnimation(.spring(duration: 0.45)) { semana = nueva }
        sobres.recarga(baraja.map(\.id))
    }

    private func deshacer(_ p: Propuesta) async {
        pasadaReciente = nil
        guard let nueva = await app.intentar({ try await $0.deshacerPasar(propuesta: p.id) }) else { fallos += 1; return }
        deshechas += 1
        actualizar(nueva)
    }

    private func caducarDeshacer() async {
        guard pasadaReciente != nil else { return }
        try? await Task.sleep(for: .seconds(voiceOver ? 12 : 5))
        if !Task.isCancelled { pasadaReciente = nil }
    }

    /// Aceptaste y falta la otra persona: mientras miras la pestaña se pregunta por cada una
    /// (GET /api/propuestas/:id, sin motor ni tope) cada vez más espaciado, hasta 15 s.
    /// Al volver a la app o a la pestaña se recarga todo, así que nada se pierde al salir.
    private func vigilarAceptadas() async {
        let ids = esperando
        guard !ids.isEmpty else { return }
        var espera = 2.0
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(espera))
            if Task.isCancelled { return }
            espera = min(espera * 1.5, 15)
            for id in ids {
                guard let p = try? await app.service.propuesta(id: id), !Task.isCancelled else { continue }
                if p.estado != .aceptada { actualizar(p); return }
            }
        }
    }

    /// El momento del match: una vez por propuesta, encima de la tirada. "Ahora no" vuelve a las que quedan.
    private func mostrarMatch(_ p: Propuesta) {
        guard matchCon == nil, !Self.recordado(p.id, en: Self.claveMatches), p.quedadaId != nil else { return }
        Self.recordar(p.id, en: Self.claveMatches)
        huboMatch = true
        matchCon = p
    }

    private static let claveMatches = "kith.matchesVistos"
    private static let claveAceptadas = "kith.propuestasAceptadas"
    private static func recordado(_ id: String, en clave: String) -> Bool {
        UserDefaults.standard.stringArray(forKey: clave)?.contains(id) ?? false
    }
    private static func recordar(_ id: String, en clave: String) {
        guard !recordado(id, en: clave) else { return }
        let lista = (UserDefaults.standard.stringArray(forKey: clave) ?? []) + [id]
        UserDefaults.standard.set(Array(lista.suffix(100)), forKey: clave)
    }

    private func abrir(_ p: Propuesta) {
        guard let q = p.quedadaId else { return }
        app.quedadaAbierta = q
        app.selectedTab = .quedadas
    }
}
