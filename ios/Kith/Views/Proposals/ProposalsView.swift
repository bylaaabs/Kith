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
    /// Cambia en cada decisión para descartar lecturas que salieron antes de responder.
    @State private var revision = 0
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
    /// Último cambio hecho desde este iPhone: una lectura del vigilante anterior a él se ignora.
    @State private var cambioLocal = Date.distantPast

    private var baraja: [Propuesta] {
        (semana?.propuestas ?? []).filter { $0.estado == .pendiente }
    }

    private func sincronizarEspera() {
        app.cafesEnEspera = semana?.propuestas.filter { $0.estado == .aceptada } ?? []
    }

    /// El evento viene siempre del servidor ("Estoy en el evento" solo simula la ubicación).
    private var evento: Evento? { eventoServidor }
    private var enEvento: Bool { evento.map(app.estaEnEvento) ?? false }
    private var tarjetaCerrada: Bool { _ = cierres; return evento.map { EventoCerrado.estaCerrado($0.id) } ?? false }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                if !sobres.hayAbierto {
                    cabecera.padding(.horizontal, Theme.margin)
                }
                if let evento, !tarjetaCerrada, !sobres.hayAbierto {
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
                    .entradaKith(0.12, sinFundido: true)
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
                // Sin evento (se recargaba justo entonces) nunca una pantalla vacía en negro: el fondo de Kith.
                if let evento { EventView(evento: evento) } else { FondoKith(fondo: .faro) }
            }
            .sheet(item: $porQue) { PorQueSheet(propuesta: $0, demo: app.usuario?.demo == true) }
            .fullScreenCover(item: $matchCon) { p in
                MatchView(propuesta: p, onElegir: { matchCon = nil; abrir(p) },
                          onCambiar: { matchCon = nil; app.cambiarQuedada = true; abrir(p) }, onCerrar: { matchCon = nil })
            }
            .background {
                Color.clear.sheet(isPresented: $avisoEvento) {
                    if let evento, !tarjetaCerrada {
                        // Primero se cierra la hoja y luego se abre el evento: las dos transiciones a la vez dejaban ver negro.
                        EventoAvisoSheet(evento: evento) {
                            avisoEvento = false
                            Task { try? await Task.sleep(for: .milliseconds(350)); abrirEvento = true }
                        }
                    } else {
                        FondoKith(fondo: .faro).presentationBackground { FondoKith(fondo: .faro) }
                    }
                }
            }
            .task(id: app.recargas) {
                if app.selectedTab == .propuestas { await cargar() }
            }
            .task(id: pasadaReciente?.id) { await caducarDeshacer() }
            .onChange(of: app.latidoSolicitudes) { _, _ in revisarVigilada() }
            .task(id: evento?.id) { vigilarUbicacion() }
            .onChange(of: enEvento) { _, dentro in if dentro { avisarEvento() } }
            .onChange(of: app.selectedTab) { _, t in
                if t == .propuestas { Task { await cargar() } }
                else { abrirEvento = false }
            }
            .onChange(of: scenePhase) { _, fase in
                if fase == .active, app.selectedTab == .propuestas { Task { await cargar() } }
            }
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
                .foregroundStyle(.white)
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
                SobresHoy(baraja: baraja, control: sobres, ocupado: busy != nil) { p in tarjeta(p) }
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
        ProposalCard(
            propuesta: p,
            busy: busy == p.id,
            onPorQue: { porQue = p },
            onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
    }

    /// Fin de la tirada: empuja fuera de la app, no a seguir mirando. Una sola acción, la que toca ahora.
    private var final: some View {
        EstadoVacioKith(
            titulo: tieneMatch ? "Os habéis dicho que sí" : hayEspera ? "Tu carta está en camino"
                : semana?.nadieEncaja == true ? "Esta semana, nadie encaja" : "Ya está por esta semana",
            texto: tieneMatch ? "Elige sitio y hora en Quedadas."
                : hayEspera ? "Te avisamos en cuanto conteste. Su respuesta llega a Quedadas."
                : semana?.nadieEncaja == true ? "Preferimos nada a un café que no te sirve. Te escribimos cuando haya alguien."
                : "Nuevas el lunes. Mientras, deja el móvil: lo bueno pasa en persona.",
            juntas: tieneMatch || hayEspera
        ) {
            if tieneMatch || hayEspera {
                Button("Ver mis quedadas") { Haptics.confirmarAhora(); app.selectedTab = .quedadas }
                    .buttonStyle(BotonBlancoKith())
            } else {
                Button {
                    Task { await cargar() }
                } label: {
                    if cargando { ProgressView().tint(.white) } else { Label("Buscar de nuevo", systemImage: "arrow.clockwise") }
                }
                .buttonStyle(.kithCristal)
                .disabled(cargando)
            }
        }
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

    private var hayEspera: Bool { semana?.propuestas.contains { $0.estado == .aceptada } ?? false }
    private var tieneMatch: Bool { semana?.propuestas.contains { $0.estado == .match } ?? false }

    private func cargar() async {
        guard !cargando, busy == nil else { return }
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
        guard busy == nil else { return }
        let origen = revision
        for intento in 0..<2 {
            do {
                let s = try await app.service.propuestas()
                guard !Task.isCancelled, origen == revision, busy == nil, app.selectedTab == .propuestas else { return }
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

    /// Los cafés ya enviados pertenecen a Quedadas incluso tras reiniciar la app.
    private func aplicar(_ s: PropuestasSemana) {
        withAnimation(reduceMotion ? nil : .snappy) { semana = s }
        sincronizarEspera()
        sobres.recarga(baraja.map(\.id))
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
        guard busy == nil, !sobres.animando, sobres.fase.abiertoId == p.id,
              baraja.contains(where: { $0.id == p.id }) else { return }
        busy = p.id
        pasadaReciente = nil
        revision += 1
        cambioLocal = .now
        defer { busy = nil }
        if acepta {
            await guardarYEnviar(p)
        } else {
            guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: false) }) else {
                fallos += 1
                return
            }
            pasadas += 1
            actualizar(nueva)
            if nueva.estado == .pasada { pasadaReciente = nueva }
        }
    }

    /// Al confirmar el servidor, llevar el mismo sobre a la isla y de ahí a Quedadas.
    /// Un error deja la carta abierta y conserva tanto la página como las acciones.
    private func guardarYEnviar(_ p: Propuesta) async {
        let peticion = Task { await app.intentar({ try await $0.responder(propuesta: p.id, acepta: true) }) }
        await sobres.guardar()
        guard let nueva = await peticion.value else {
            fallos += 1
            sobres.reabrir(p.id)
            return
        }
        guard nueva.estado == .aceptada || nueva.estado == .match else {
            actualizar(nueva)
            if nueva.estado == .pendiente { sobres.reabrir(p.id) }
            return
        }
        aceptadas += 1
        if app.selectedTab == .propuestas && scenePhase == .active && !reduceMotion {
            await sobres.volar()
        }
        actualizar(nueva)
        guard app.selectedTab == .propuestas else { return }
        app.quedadaAbierta = nueva.quedadaId
        app.selectedTab = .quedadas
        AccessibilityNotification.Announcement(nueva.estado == .match ? "Tenéis un café" : "Carta enviada. Esperando respuesta en Quedadas.").post()
    }

    private func actualizar(_ nueva: Propuesta) {
        guard let i = semana?.propuestas.firstIndex(where: { $0.id == nueva.id }) else { return }
        revision += 1
        cambioLocal = .now
        // Al despegar desaparece el original; no dejar que una transición lo vuelva a pintar.
        withAnimation(reduceMotion || sobres.volando ? nil : .snappy) {
            semana?.propuestas[i] = nueva
        }
        sincronizarEspera()
        sobres.recarga(baraja.map(\.id))
    }

    /// Demo con dos iPhone: el vigilante de AppModel lee la semana cada 2 s en cualquier pestaña.
    /// Aquí se aplica si ha cambiado algo (cartas nuevas, una solicitud, un match), sin pisar una animación
    /// ni un cambio tuyo posterior a esa lectura. Si la otra persona acepta tu solicitud, sale el match.
    private func revisarVigilada() {
        guard app.atajosDemo, busy == nil, !sobres.animando, matchCon == nil, semana?.requiereEleccion != true,
              let actual = semana, let s = app.semanaVigilada, app.semanaVigiladaPedida > cambioLocal else { return }
        let firma = { (ps: [Propuesta]) in ps.map { "\($0.id)|\($0.estado.rawValue)|\($0.teLoPide == true)|\($0.quedadaId ?? "")" } }
        guard firma(s.propuestas) != firma(actual.propuestas) else { return }
        let nuevoMatch = s.propuestas.first { p in
            p.estado == .match && actual.propuestas.contains { $0.id == p.id && $0.estado != .match }
        }
        aplicar(s)
        guard let nuevoMatch, app.selectedTab == .propuestas else { return }
        // La hoja del evento no puede tapar el match: se cierra y el match sale cuando termina de irse.
        if avisoEvento {
            avisoEvento = false
            Task { try? await Task.sleep(for: .milliseconds(450)); if matchCon == nil { matchCon = nuevoMatch } }
        } else {
            matchCon = nuevoMatch
        }
    }

    /// Las tres que has elegido pasan a ser tus sobres. Si falla (por ejemplo alguien ya se llenó), se vuelve a pedir la semana.
    private func elegir(_ ids: [String]) async {
        guard let nueva = await app.intentar({ try await $0.elegir(ids: ids) }) else {
            fallos += 1
            await traerSemana()
            return
        }
        revision += 1
        cambioLocal = .now
        aplicar(nueva)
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

    private func abrir(_ p: Propuesta) {
        guard let q = p.quedadaId else { return }
        app.quedadaAbierta = q
        app.selectedTab = .quedadas
    }
}
