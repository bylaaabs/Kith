import SwiftUI

/// 03 La tirada de la semana: hasta tres propuestas a ciegas, la que mejor encaja primero, y se acaba.
/// Si estás en el sitio de un evento, el evento va primero (misma pantalla, misma barra de pestañas).
struct ProposalsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var semana: PropuestasSemana?
    @State private var eventoServidor: Evento?
    @State private var busy: String?
    @State private var pagina: String?
    /// Carta que se va al pasar (aceptar no la mueve).
    @State private var salida: String?
    @State private var porQue: Propuesta?
    @State private var matchCon: Propuesta?
    @State private var avisoEvento = false
    @State private var abrirEvento = false
    @State private var aceptadas = 0
    @State private var pasadas = 0
    @State private var fallos = 0
    @State private var fallida: String?
    @State private var huboMatch = false
    @State private var fallo = false
    /// Ids ya vistos (separados por comas): la entrada en dos tiempos solo la primera vez.
    @AppStorage("kith.semana.vistas") private var vistas = ""

    private var vistasSet: Set<String> { Set(vistas.split(separator: ",").map(String.init)) }

    /// Primero la que mejor encaja (orden estable) y como mucho tres.
    private var baraja: [Propuesta] {
        let vivas = (semana?.propuestas ?? []).filter { $0.estado == .pendiente || $0.estado == .aceptada }
        return Array(vivas.enumerated()
            .sorted { ($0.element.encajeMutuo ?? 0, -$0.offset) > ($1.element.encajeMutuo ?? 0, -$1.offset) }
            .map(\.element)
            .prefix(3))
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
                        .buttonStyle(.softPlain)
                        .padding(.horizontal, Theme.margin)
                    }
                }
                contenido
            }
            .padding(.top, 8)
            .padding(.bottom, 12)
            .foregroundStyle(Theme.tinta)
            .kithFondo(.propuestas)
            .animation(.smooth, value: enEvento)
            .toolbar(.hidden, for: .navigationBar)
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
            .task {
                await cargar()
                await abrirDepuracion()
            }
            .task(id: evento?.id) { vigilarUbicacion() }
            .onChange(of: enEvento) { _, dentro in if dentro { avisarEvento() } }
            .onChange(of: scenePhase) { _, fase in if fase == .active { Task { await cargar() } } }
            .onDisappear { app.ubicacion.parar() }
            .sensoryFeedback(Haptics.aterriza, trigger: aceptadas)
            .sensoryFeedback(Haptics.elegir, trigger: pasadas)
            .sensoryFeedback(Haptics.aviso, trigger: fallos)
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Esta semana")
                .font(.kithDisplay(36, .heavy, relativeTo: .largeTitle))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Text(subtitulo)
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.tintaSuave)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .contentTransition(.opacity)
                .animation(.smooth, value: baraja.count)
        }
    }

    private var subtitulo: String {
        let n = baraja.count
        let cuenta = Tirada.textoCuentaAtras()
        guard semana != nil, n > 0 else { return cuenta }
        return (n == 1 ? "1 persona para ti · " : "\(n) personas para ti · ") + cuenta
    }

    @ViewBuilder
    private var contenido: some View {
        if semana == nil {
            Group {
                if fallo { error } else { BuscandoSemana() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)
        } else if baraja.isEmpty {
            final.frame(maxHeight: .infinity)
        } else {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 12) {
                    ForEach(Array(baraja.enumerated()), id: \.element.id) { i, p in
                        tarjeta(p, orden: i)
                            .containerRelativeFrame(.horizontal)
                            .scrollTransition { c, f in
                                c.scaleEffect(f.isIdentity ? 1 : 0.93)
                                    .opacity(f.isIdentity ? 1 : 0.6)
                                    .rotationEffect(.degrees(reduceMotion ? 0 : f.value * 2))
                            }
                            .id(p.id)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 28, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .scrollPosition(id: $pagina)
            .scrollClipDisabled()

            indicador
        }
    }

    /// Puntos de la tirada: el actual se alarga, los aceptados van llenos.
    private var indicador: some View {
        let actual = baraja.firstIndex { $0.id == pagina } ?? 0
        return HStack(spacing: 6) {
            ForEach(baraja) { p in
                let esta = p.id == pagina
                Capsule()
                    .fill(.white.opacity(esta || p.estado == .aceptada ? 1 : 0.4))
                    .frame(width: esta ? 22 : 7, height: 7)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.snappy, value: pagina)
        .animation(.snappy, value: baraja.map(\.estado))
        .sensoryFeedback(Haptics.elegir, trigger: pagina)
        .accessibilityElement()
        .accessibilityLabel("Propuesta")
        .accessibilityValue("\(actual + 1) de \(baraja.count)")
    }

    private func tarjeta(_ p: Propuesta, orden: Int) -> some View {
        let saliendo = salida == p.id
        let pensando = busy == p.id && !saliendo
        return ProposalCard(
            propuesta: p,
            busy: busy == p.id,
            demo: app.usuario?.demo == true,
            primeraVez: !vistasSet.contains(p.id),
            orden: orden,
            onPorQue: { porQue = p },
            onAnswer: { acepta in Task { await responder(p, acepta: acepta) } })
            .scaleEffect(saliendo ? 0.85 : (pensando ? 0.98 : 1))
            .offset(y: saliendo && !reduceMotion ? 60 : 0)
            .opacity(saliendo ? 0 : 1)
            .keyframeAnimator(initialValue: 0.0, trigger: fallos) { vista, x in
                vista.offset(x: fallida == p.id && !reduceMotion ? x : 0)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(-8, duration: 0.06)
                    LinearKeyframe(8, duration: 0.07)
                    LinearKeyframe(-5, duration: 0.07)
                    LinearKeyframe(5, duration: 0.07)
                    LinearKeyframe(0, duration: 0.08)
                }
            }
            .accessibilityAction(named: "Quedamos") { Task { await responder(p, acepta: true) } }
            .accessibilityAction(named: "Pasar") { Task { await responder(p, acepta: false) } }
            .onAppear { marcarVista(p.id) }
    }

    private func marcarVista(_ id: String) {
        guard !vistasSet.contains(id) else { return }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            var set = vistasSet
            guard !set.contains(id) else { return }
            set.insert(id)
            vistas = set.sorted().joined(separator: ",")
        }
    }

    /// No hay conexión y aún no tenemos tirada.
    private var error: some View {
        VStack(spacing: 14) {
            KithArtwork(mark: .symbol)
                .fill(.white.opacity(0.6))
                .frame(width: 64, height: 68)
                .accessibilityHidden(true)
            Text("No llegamos a Kith.")
                .font(.kithDisplay(22, .heavy, relativeTo: .title2))
            Text("Vuelve a intentarlo en un momento.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.tintaSuave)
            Button("Reintentar") { Task { await cargar() } }
                .buttonStyle(.kithBlanco)
                .frame(maxWidth: 240)
                .padding(.top, 6)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
    }

    /// Fin de la tirada: empuja fuera de la app, no a seguir mirando.
    private var final: some View {
        let todas = semana?.propuestas ?? []
        let si = todas.filter { $0.estado == .match || $0.estado == .aceptada }.count
        let enMarcha = huboMatch || tieneMatch
        return VStack(spacing: 16) {
            KithArtwork(mark: .symbol)
                .fill(.white)
                .frame(width: 84, height: 88)
                .entradaFinal(reduceMotion: reduceMotion)
                .accessibilityHidden(true)
            Text(enMarcha ? "Café en marcha. Nos vemos allí." : "Esta semana, hecho.")
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(semana?.nadieEncaja == true && !enMarcha
                 ? "Esta semana nadie encaja del todo. Preferimos esperar a alguien bueno."
                 : "\(Tirada.textoCuentaAtras()). Mientras, lo bueno pasa en persona.")
                .font(.kithTexto(17, .semibold))
                .foregroundStyle(Theme.tintaSuave)
                .multilineTextAlignment(.center)
            if !todas.isEmpty {
                HStack(spacing: 8) {
                    ForEach(todas) { p in
                        if p.estado == .match || p.estado == .aceptada {
                            Circle().fill(.white).frame(width: 10, height: 10)
                        } else {
                            Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1.5).frame(width: 10, height: 10)
                        }
                    }
                }
                .accessibilityElement()
                .accessibilityLabel("\(si) aceptadas de \(todas.count)")
            }
            if enMarcha {
                Button("Ver mis quedadas") { app.selectedTab = .quedadas }
                    .buttonStyle(.kithBlanco)
                    .frame(maxWidth: 260)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
        .transition(.opacity)
    }

    private var tieneMatch: Bool { semana?.propuestas.contains { $0.estado == .match } ?? false }

    private func cargar() async {
        async let s = app.intentar { try await $0.propuestas() }
        async let e = app.intentar { try await $0.eventoActual() }
        if let s = await s {
            withAnimation(.smooth) { semana = s; fallo = false }
        } else if semana == nil {
            withAnimation(.smooth) { fallo = true }
        }
        eventoServidor = (await e) ?? nil
        if pagina == nil || !baraja.contains(where: { $0.id == pagina }) { pagina = baraja.first?.id }
        if enEvento { avisarEvento() }
    }

    private func abrirDepuracion() async {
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

    /// Quedamos: la carta no se va; cae el sello y cambia a «esperando su sí». Pasar: la carta baja y se funde.
    private func responder(_ p: Propuesta, acepta: Bool) async {
        guard busy == nil, p.estado == .pendiente else { return }
        withAnimation(Theme.Motion.aterriza) { busy = p.id }
        if !acepta {
            withAnimation(reduceMotion ? Theme.Motion.fundido : .spring(duration: 0.35, bounce: 0)) { salida = p.id }
        }
        defer { withAnimation(Theme.Motion.aterriza) { busy = nil } }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: acepta) }) else {
            fallida = p.id
            fallos += 1
            withAnimation(Theme.Motion.aterriza) { salida = nil }
            return
        }
        guard let i = semana?.propuestas.firstIndex(where: { $0.id == p.id }) else { salida = nil; return }
        let siguiente = baraja.first { $0.id != p.id && $0.estado == .pendiente }?.id

        switch nueva.estado {
        case .aceptada:
            withAnimation(Theme.Motion.aterriza) { semana?.propuestas[i] = nueva }
            aceptadas += 1
            AccessibilityNotification.Announcement("Enviado. Si dice que sí, os avisamos.").post()
            if let siguiente {
                Task {
                    try? await Task.sleep(for: .seconds(0.9))
                    guard pagina == p.id else { return }
                    withAnimation(.snappy) { pagina = siguiente }
                }
            }
        case .match:
            withAnimation(.snappy) {
                semana?.propuestas[i] = nueva
                pagina = siguiente ?? baraja.first { $0.id != p.id }?.id
            }
            huboMatch = true
            matchCon = nueva
        default:
            if !acepta { pasadas += 1 }
            withAnimation(.snappy) {
                semana?.propuestas[i] = nueva
                pagina = siguiente ?? baraja.first { $0.id != p.id }?.id
            }
        }
        salida = nil
    }

    private func abrir(_ p: Propuesta) {
        guard let q = p.quedadaId else { return }
        app.quedadaAbierta = q
        app.selectedTab = .quedadas
    }
}

/// Mientras llega la tirada: el símbolo respira y una línea cuenta lo que hace Kith. Tarda 0,4 s en salir para no parpadear.
private struct BuscandoSemana: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false
    @State private var respira = false
    @State private var linea = 0

    private static let lineas = ["Mirando lo que buscas…", "Cruzando con la red…", "Eligiendo a quién conocer…"]

    var body: some View {
        VStack(spacing: 18) {
            KithArtwork(mark: .symbol)
                .fill(.white)
                .frame(width: 72, height: 76)
                .scaleEffect(respira ? 1.04 : 1)
            Text(Self.lineas[linea])
                .font(.kithTexto(17, .semibold))
                .contentTransition(.opacity)
                .id(linea)
                .transition(.opacity)
        }
        .foregroundStyle(Theme.tinta)
        .opacity(visible ? 1 : 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preparando tu semana")
        .task {
            try? await Task.sleep(for: .seconds(0.4))
            withAnimation(.easeOut(duration: 0.3)) { visible = true }
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { respira = true }
            }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.4))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.35)) { linea = (linea + 1) % Self.lineas.count }
            }
        }
    }
}

private struct EntradaFinal: ViewModifier {
    let reduceMotion: Bool
    @State private var dentro = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(dentro || reduceMotion ? 1 : 0.8)
            .opacity(dentro ? 1 : 0)
            .onAppear { withAnimation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.aterriza.delay(0.1)) { dentro = true } }
    }
}

private extension View {
    func entradaFinal(reduceMotion: Bool) -> some View { modifier(EntradaFinal(reduceMotion: reduceMotion)) }
}
