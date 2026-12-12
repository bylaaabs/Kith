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
    @State private var arrastre: CGFloat = 0
    @State private var porQue: Propuesta?
    @State private var matchCon: Propuesta?
    @State private var avisoEvento = false
    @State private var abrirEvento = false
    @State private var aceptadas = 0
    @State private var huboMatch = false

    private var baraja: [Propuesta] {
        (semana?.propuestas ?? []).filter { $0.estado == .pendiente || $0.estado == .aceptada }
    }

    /// "Estoy en el evento" es una simulación de ubicación en la app: si el servidor no tiene evento, usa el de la demo.
    private var evento: Evento? { eventoServidor ?? (app.simularEnEvento ? DemoData.evento : nil) }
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
            }
            .kithFondo(.propuestas)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .animation(.smooth, value: enEvento)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $abrirEvento) {
                if let evento { EventView(evento: evento) }
            }
            .sheet(item: $porQue) { PorQueSheet(propuesta: $0) }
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
            .task(id: evento?.id) { vigilarUbicacion() }
            .onChange(of: enEvento) { _, dentro in if dentro { avisarEvento() } }
            .onDisappear { app.ubicacion.parar() }
            .sensoryFeedback(.impact(weight: .light), trigger: aceptadas)
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Esta semana")
                .font(.kith(.largeTitle).weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            HStack(spacing: 6) {
                Label(Tirada.textoCuentaAtras(), systemImage: "clock")
                if app.demoMode {
                    Text("·")
                    Label("Demo", systemImage: "theatermasks")
                        .accessibilityLabel("Modo demo con datos de ejemplo")
                }
            }
            .font(.kith(.subheadline))
            .foregroundStyle(Theme.textSecondary)
            .lineLimit(1)
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if semana == nil {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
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
            HStack(spacing: 10) {
                PageIndicator(actual: actual, total: baraja.count)
                Text("\(actual + 1) de \(baraja.count)")
                    .font(.kith(.footnote).weight(.medium)).monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func tarjeta(_ p: Propuesta) -> some View {
        let saliendo = salida?.id == p.id
        let arriba = salida?.arriba ?? true
        let dy = pagina == p.id ? min(0, arrastre) : 0
        return ProposalCard(
            propuesta: p,
            busy: busy == p.id,
            onPorQue: { porQue = p },
            onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
            .offset(y: saliendo ? (arriba ? -1000 : 0) : dy)
            .scaleEffect(saliendo && !arriba ? 0.85 : 1)
            .rotationEffect(.degrees(saliendo && arriba && !reduceMotion ? -4 : 0))
            .opacity(saliendo ? 0 : 1)
            .simultaneousGesture(deslizarArriba(p))
    }

    /// Deslizar la tarjeta hacia arriba = "Quiero conocerte".
    private func deslizarArriba(_ p: Propuesta) -> some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { v in
                guard p.estado == .pendiente, busy == nil, abs(v.translation.height) > abs(v.translation.width) * 1.5 else { return }
                arrastre = v.translation.height
            }
            .onEnded { v in
                let acepta = p.estado == .pendiente && busy == nil && v.translation.height < -140
                    && abs(v.translation.height) > abs(v.translation.width) * 1.5
                withAnimation(.spring(duration: 0.35)) { arrastre = 0 }
                if acepta { Task { await responder(p, acepta: true) } }
            }
    }

    /// Fin de la tirada: empuja fuera de la app, no a seguir mirando.
    private var final: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().strokeBorder(Theme.accent, lineWidth: 6).frame(width: 64, height: 64).offset(x: -18)
                Circle().strokeBorder(Theme.accentAlt, lineWidth: 6).frame(width: 64, height: 64).offset(x: 18)
            }
            .accessibilityHidden(true)
            Text(huboMatch || tieneMatch ? "Ya está. Nos vemos en la quedada." : "Ya está por esta semana.")
                .font(.kith(.title2).weight(.bold))
                .multilineTextAlignment(.center)
            Text(semana?.nadieEncaja == true && !(huboMatch || tieneMatch)
                 ? "Prefiero no proponerte a nadie antes que hacerte perder el tiempo. Nuevas el lunes."
                 : "Nuevas el lunes. Mientras, deja el móvil: lo bueno pasa en persona.")
                .font(.kith(.callout))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            if huboMatch || tieneMatch {
                Button("Ver mis quedadas", systemImage: "calendar") { app.selectedTab = .quedadas }
                    .buttonStyle(.kithSecondary)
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
        if let s = await s { semana = s }
        eventoServidor = (await e) ?? nil
        if pagina == nil { pagina = baraja.first?.id }
        if enEvento { avisarEvento() }
        #if DEBUG
        switch app.pantallaDebug {
        case "match": matchCon = baraja.first
        case "match-propuesta":
            if let id = baraja.first?.id { matchCon = await app.intentar { try await $0.responder(propuesta: id, acepta: true) } }
        case "porque": porQue = baraja.first
        case "evento": avisoEvento = true
        case "final":
            for i in (semana?.propuestas ?? []).indices { semana?.propuestas[i].estado = .match }
        default: break
        }
        #endif
    }

    private func vigilarUbicacion() {
        guard let evento, evento.lat != nil, !app.simularEnEvento, app.pantallaDebug == nil else { return }
        app.ubicacion.vigilar()
    }

    /// La hoja del evento sale una sola vez por evento.
    private func avisarEvento() {
        guard let evento, app.pantallaDebug == nil else { return }
        let clave = "kith.eventoAvisado.\(evento.id)"
        guard !UserDefaults.standard.bool(forKey: clave) else { return }
        UserDefaults.standard.set(true, forKey: clave)
        avisoEvento = true
    }

    private func responder(_ p: Propuesta, acepta: Bool) async {
        guard busy == nil else { return }
        busy = p.id
        defer { busy = nil }
        if acepta { aceptadas += 1 }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.55, bounce: 0.15)) {
            salida = (p.id, acepta)
        }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: acepta) }) else {
            withAnimation(.spring) { salida = nil }
            return
        }
        let restantes = baraja.filter { $0.id != p.id }
        if let i = semana?.propuestas.firstIndex(where: { $0.id == p.id }) {
            if nueva.estado == .aceptada {
                semana?.propuestas[i] = nueva
                withAnimation(.spring(duration: 0.5, bounce: 0.2)) { salida = nil }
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
            matchCon = nueva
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
                .font(.kith(.footnote).weight(.medium))
                .lineLimit(2)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: Theme.minTouch)
        .background(Theme.surface, in: .capsule)
        .accessibilityLabel("Modo evento: \(evento.nombre), \(evento.asistentes) personas")
    }
}
