import SwiftUI

/// 03 La tirada de la semana: tres propuestas a ciegas, una por pantalla, y se acaba.
/// Si estás en el sitio de un evento, el evento va primero (misma pantalla, misma barra de pestañas).
struct ProposalsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var semana: PropuestasSemana?
    @State private var eventoServidor: Evento?
    @State private var busy: String?
    @State private var pagina: String?
    @State private var salida: (id: String, arriba: Bool)?
    /// La primera carga de la tirada ha fallado (y aún no hay nada que enseñar).
    @State private var fallo = false
    /// Propuesta cuyo «Quedamos» no llegó al servidor: vuelve la tarjeta con «No se envió · Reintentar».
    @State private var noEnviada: String?
    @State private var porQue: Propuesta?
    @State private var matchCon: Propuesta?
    @State private var avisoEvento = false
    @State private var abrirEvento = false
    @State private var aceptadas = 0
    @State private var huboMatch = false

    private var baraja: [Propuesta] {
        (semana?.propuestas ?? []).filter { $0.estado == .pendiente || $0.estado == .aceptada }
    }

    /// El evento viene siempre del servidor ("Estoy en el evento" solo simula la ubicación).
    private var evento: Evento? { eventoServidor }
    private var enEvento: Bool { evento.map(app.estaEnEvento) ?? false }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                cabecera.padding(.horizontal, Theme.margin)
                if let evento {
                    if enEvento {
                        EventHeroCard(evento: evento) { abrirEvento = true }
                            .padding(.horizontal, Theme.margin)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    } else {
                        Button { abrirEvento = true } label: {
                            EventChip(evento: evento, distancia: app.ubicacion.distancia(a: evento))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, Theme.margin)
                    }
                }
                contenido
                    .entradaKith(0.12)
            }
            .padding(.top, 8)
            .padding(.bottom, 12)
            .foregroundStyle(Color.white)
            .kithFondo(.propuestas)
            .animation(.smooth, value: enEvento)
            .barraKith()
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
                    if let evento {
                        EventoAvisoSheet(evento: evento) { avisoEvento = false; abrirEvento = true }
                    }
                }
            }
            .task { await cargar() }
            .task { await vigilarCartasNuevas() }
            .task(id: evento?.id) { vigilarUbicacion() }
            .onChange(of: enEvento) { _, dentro in if dentro { avisarEvento() } }
            .onDisappear { app.ubicacion.parar() }
            .sensoryFeedback(.impact(weight: .medium), trigger: aceptadas)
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
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if semana == nil {
            Group {
                if fallo { errorCarga } else { CargandoSobre() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if baraja.isEmpty {
            final.frame(maxHeight: .infinity)
        } else {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(baraja) { p in
                        tarjeta(p)
                            .padding(.horizontal, Theme.margin)
                            .containerRelativeFrame(.horizontal)
                            .id(p.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollIndicators(.hidden)
            .scrollPosition(id: $pagina)
            .scrollClipDisabled()

            let actual = baraja.firstIndex { $0.id == pagina } ?? 0
            Text("\(actual + 1) de \(baraja.count)")
                .font(.kithDato(13, .medium, relativeTo: .footnote))
                .frame(maxWidth: .infinity)
                .accessibilityLabel("\(actual + 1) de \(baraja.count)")
        }
    }

    /// El sí solo se da con el botón de la tarjeta: deslizar para leer nunca acepta un café.
    private func tarjeta(_ p: Propuesta) -> some View {
        let saliendo = salida?.id == p.id && salida?.arriba == false
        return ProposalCard(
            propuesta: p,
            busy: busy == p.id,
            demo: app.usuario?.demo == true,
            onPorQue: { porQue = p },
            onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
            .overlay(alignment: .bottom) {
                if noEnviada == p.id && p.estado == .pendiente {
                    Button("No se envió · Reintentar") { Task { await responder(p, acepta: true) } }
                        .buttonStyle(BotonBlancoKith())
                        .padding(.horizontal, 24)
                        .padding(.bottom, 8)
                        .transition(.opacity)
                }
            }
            .scaleEffect(saliendo ? 0.85 : 1)
            .opacity(saliendo ? 0 : 1)
            .accessibilityAction(named: "Quedamos") { Task { await responder(p, acepta: true) } }
            .accessibilityAction(named: "Pasar") { Task { await responder(p, acepta: false) } }
    }

    /// No hay conexión y aún no tenemos tirada.
    private var errorCarga: some View {
        VStack(spacing: 14) {
            Text("No hemos podido traer tus propuestas")
                .font(.kithDisplay(22, .heavy, relativeTo: .title2))
            Text("Comprueba la conexión y vuelve a intentarlo.")
                .font(.kithTexto(16))
            Button("Reintentar") { fallo = false; Task { await cargar() } }
                .buttonStyle(BotonBlancoKith())
                .frame(maxWidth: 240)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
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

    private var tieneMatch: Bool { semana?.propuestas.contains { $0.estado == .match } ?? false }

    private func cargar() async {
        async let s = app.intentar { try await $0.propuestas() }
        async let e = app.intentar { try await $0.eventoActual() }
        if let s = await s { semana = s; fallo = false } else if semana == nil { fallo = true }
        eventoServidor = (await e) ?? nil
        if pagina == nil { pagina = baraja.first?.id }
        if enEvento { avisarEvento() }
        #if DEBUG
        if DebugNav.abrir == "match", let m = semana?.propuestas.first(where: { $0.estado == .match }) {
            try? await Task.sleep(for: .seconds(1)); matchCon = m
        }
        if let p = baraja.first {
            if DebugNav.abrir == "porque" { try? await Task.sleep(for: .seconds(1)); porQue = p }
            if DebugNav.abrir == "aceptar" { try? await Task.sleep(for: .seconds(1)); await responder(p, acepta: true) }
        }
        #endif
    }

    private func vigilarUbicacion() {
        guard let evento, evento.lat != nil, !app.simularEnEvento else { return }
        app.ubicacion.vigilar()
    }

    /// La hoja del evento sale una sola vez por evento.
    private func avisarEvento() {
        guard let evento else { return }
        let clave = "kith.eventoAvisado.\(evento.id)"
        guard !UserDefaults.standard.bool(forKey: clave) else { return }
        UserDefaults.standard.set(true, forKey: clave)
        avisoEvento = true
    }

    private func responder(_ p: Propuesta, acepta: Bool) async {
        guard busy == nil else { return }
        busy = p.id
        defer { busy = nil }
        noEnviada = nil
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.55, bounce: 0.15)) {
            salida = (p.id, acepta)
        }
        guard let nueva = await app.intentar(reintentos: 0, silencioso: true, { try await $0.responder(propuesta: p.id, acepta: acepta) }) else {
            withAnimation(.spring) { salida = nil; if acepta { noEnviada = p.id } }
            return
        }
        // El háptico del sí, solo cuando el servidor lo ha confirmado.
        if acepta { aceptadas += 1 }
        let restantes = baraja.filter { $0.id != p.id }
        if let i = semana?.propuestas.firstIndex(where: { $0.id == p.id }) {
            if nueva.estado == .aceptada {
                semana?.propuestas[i] = nueva
                withAnimation(.spring(duration: 0.5, bounce: 0.2)) { salida = nil }
                Task { await esperarMatch(p.id) }
                return
            }
            withAnimation(.snappy) {
                semana?.propuestas[i] = nueva
                pagina = restantes.first { $0.estado == .pendiente }?.id ?? restantes.first?.id
            }
        }
        salida = nil
        if nueva.estado == .match {
            huboMatch = true
            abrir(nueva)
        }
    }

    /// Demo con dos iPhone (atajos activos): la carta de la otra persona llega cuando termina su alta.
    /// Mientras Hoy está abierto se mira cada 4 s y solo se toca la tirada si hay cartas nuevas.
    private func vigilarCartasNuevas() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(4))
            guard app.atajosDemo, busy == nil, salida == nil, matchCon == nil, let actual = semana,
                  let s = await app.intentar(reintentos: 0, silencioso: true, { try await $0.propuestas() }) else { continue }
            let antes = Set(actual.propuestas.map(\.id))
            let nuevas = s.propuestas.filter { !antes.contains($0.id) }
            guard !nuevas.isEmpty else { continue }
            withAnimation(.snappy) {
                semana = s
                if let primera = nuevas.first(where: { $0.estado == .pendiente }) { pagina = primera.id }
            }
        }
    }

    /// Aceptaste y falta la otra persona: se mira cada segundo y, en cuanto hay match,
    /// te lleva a Quedadas con la cita abierta (si sigues en Hoy; si no, solo se actualiza).
    private func esperarMatch(_ id: String) async {
        for _ in 0..<45 {
            try? await Task.sleep(for: .seconds(1))
            guard let s = await app.intentar(reintentos: 0, silencioso: true, { try await $0.propuestas() }) else { continue }
            semana = s
            guard let p = s.propuestas.first(where: { $0.id == id }) else { return }
            if p.estado == .match {
                huboMatch = true
                if app.selectedTab == .propuestas { abrir(p) }
                return
            }
            if p.estado != .aceptada { return }
        }
    }

    private func abrir(_ p: Propuesta) {
        guard let q = p.quedadaId else { return }
        app.quedadaAbierta = q
        app.selectedTab = .quedadas
    }
}

struct EventBanner: View {
    let evento: Evento

    var body: some View {
        HStack(spacing: 10) {
            Circle().fill(Theme.accent).frame(width: 8, height: 8)
            Text("\(evento.lugar) · \(evento.nombre) · \(evento.asistentes) aquí")
                .font(.kith(.footnote, .medium))
                .lineLimit(2)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: Theme.minTouch)
        .background(Theme.surface, in: .capsule)
        .accessibilityLabel("\(evento.nombre), \(evento.asistentes) personas")
    }
}
