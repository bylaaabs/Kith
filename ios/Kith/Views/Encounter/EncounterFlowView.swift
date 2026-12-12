import SwiftUI

/// 05 Buscar → 05b Acercad los iPhone → 06 Tap y revelado → valoración.
/// Vale para una quedada y para cualquier encuentro en persona ("He conocido a alguien").
struct EncounterFlowView: View {
    enum Mode {
        case quedada(Quedada)
        case encuentro
    }

    enum Phase: Equatable {
        case buscar, caraACara, revelado(Conexion), valoracion(Conexion)
    }

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    let mode: Mode
    let encounter: Encounter

    @State private var phase: Phase
    @State private var quedada: Quedada?
    @State private var status: String?
    @State private var tapping = false
    @State private var revealCount = 0
    @State private var tapTask: Task<Void, Never>?
    @State private var hapticos = HapticsEncuentro()
    /// Sube con cada latido: la flecha y el anillo laten con él.
    @State private var latidos = 0
    @State private var fuerzaLatido = 0.3

    init(mode: Mode, encounter: Encounter) {
        self.mode = mode
        self.encounter = encounter
        switch mode {
        case .quedada(let q):
            _quedada = State(initialValue: q)
            _phase = State(initialValue: .buscar)
        case .encuentro:
            _phase = State(initialValue: .caraACara)
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Theme.background.ignoresSafeArea()
            Group {
                switch phase {
                case .buscar:
                    FindView(quedada: quedada, encounter: encounter, latido: latidos, fuerza: fuerzaLatido) {
                        withAnimation(.smooth) { phase = .caraACara }
                    }
                case .caraACara:
                    FaceToFaceView(encounter: encounter, demo: app.encuentroSimulado, hasQuedada: quedadaId != nil, tapping: tapping, status: status, latido: latidos)
                case .revelado(let c):
                    RevealView(conexion: c, hapticos: hapticos) { withAnimation(.smooth) { phase = .valoracion(c) } }
                case .valoracion(let c):
                    RatingView(conexion: c) { dismiss() }
                }
            }
            .transition(.opacity)

            if !isFinal {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .background(Theme.surface, in: .circle)
                }
                .accessibilityLabel("Cerrar")
                .padding(.leading, Theme.margin)
                .padding(.top, 4)
            }
        }
        .onAppear {
            app.mantenerPantalla(true)
            hapticos.arrancar()
            start()
        }
        .onDisappear {
            app.mantenerPantalla(false)
            hapticos.parar()
            tapTask?.cancel()
            encounter.stop()
        }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { encounter.resume() }
        }
        .onChange(of: encounter.distance) {
            if phase == .buscar, let d = encounter.distance, d < 1.5 {
                withAnimation(.smooth) { phase = .caraACara }
            }
        }
        .onChange(of: encounter.tapped) { _, tapped in
            if tapped, phase == .buscar { withAnimation(.smooth) { phase = .caraACara } }
        }
        .task(id: pollingId) { await poll() }
        .task(id: latiendo) { await latir() }
        .onChange(of: phase) { anterior, nueva in
            if anterior == .buscar, nueva == .caraACara {
                hapticos.caraACara()
                latidos += 1
            }
        }
        .onChange(of: encounter.tapped) { _, tapped in
            if tapped { hapticos.tap() }
        }
    }

    /// Buscar y cara a cara laten mientras no haya tap en marcha.
    private var latiendo: Bool {
        (phase == .buscar || phase == .caraACara) && !encounter.tapped && !tapping
    }

    /// Como en Buscar de Apple: cada 50 ms mira la distancia (real o simulada) y, si ya toca, late.
    /// Sin distancia no late. El intervalo se recalcula en cada vuelta, así acelera en cuanto te acercas.
    private func latir() async {
        guard latiendo else { return }
        while !Task.isCancelled {
            if let l = LatidoEncuentro.latido(distancia: encounter.distance),
               hapticos.desdeUltimoPulso.map({ $0 >= .seconds(l.intervalo) }) ?? true {
                hapticos.latido(l)
                fuerzaLatido = Double(l.intensidad)
                latidos += 1
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    private var isFinal: Bool {
        if case .revelado = phase { return true }
        if case .valoracion = phase { return true }
        return false
    }

    private var pollingId: String? {
        if case .quedada(let q) = mode, phase == .buscar || phase == .caraACara { return q.id }
        return nil
    }

    private var quedadaId: String? {
        if case .quedada(let q) = mode { return q.id }
        return nil
    }

    private func start() {
        let u = app.usuario
        let qid = quedadaId
        encounter.onTap = { peerId in tapTask = Task { await tap(peerId: peerId) } }
        // Cada token propio nuevo se sube al servidor, por si Multipeer no llega a conectar.
        encounter.onMyToken = { token in
            guard let qid, !app.demoMode else { return }
            Task { _ = try? await app.servicioEncuentro.llegado(quedada: qid, niToken: token) }
        }
        encounter.start(
            myId: u?.id ?? "yo",
            grupo: qid,
            peerTokenFromServer: quedada?.otroNiToken,
            simulate: app.encuentroSimulado)
    }

    /// Consulta la quedada cada 2 s: llegada del otro y su token de NearbyInteraction.
    private func poll() async {
        guard case .quedada(let q) = mode else { return }
        while !Task.isCancelled {
            if let nueva = await app.intentar(sinFallbackDemo: true, reintentos: 0, silencioso: true, { try await $0.quedada(id: q.id) }) {
                quedada = nueva
                encounter.serverToken(nueva.otroNiToken)
            }
            try? await Task.sleep(for: .seconds(2))
        }
    }

    /// POST /api/tap. Conecta solo si los dos lo envían en menos de 30 s: reintenta mientras tanto.
    /// En una quedada (también la que crea el agitar) se manda siempre el id de la quedada.
    private func tap(peerId: String?) async {
        guard !tapping else { return }
        // El id de ejemplo solo con demo (manual, automático o servidor en demo): nunca contra un servidor real.
        let otroId = quedadaId ?? peerId ?? (app.encuentroSimulado ? DemoData.otroDeLaQuedada : nil)
        guard let otroId else {
            status = "Aún no veo el otro iPhone. Acercaos un poco más."
            encounter.resetTap()
            return
        }
        tapping = true
        defer { tapping = false }
        // En demo automático, antes de revelar a nadie se comprueba si el servidor ya vuelve a responder.
        await app.reprobarServidor(recargar: false)
        let deadline = Date.now.addingTimeInterval(30)
        while Date.now < deadline, !Task.isCancelled {
            do {
                let r = try await app.servicioEncuentro.tap(con: otroId)
                if r.estado == .conectados, let c = r.conexion {
                    revealCount += 1
                    withAnimation(.spring(duration: 0.6, bounce: 0.25)) { phase = .revelado(c) }
                    return
                }
                status = "Esperando al otro iPhone…"
            } catch KithError.sinRespuesta {
                status = "Sin conexión con el servidor. Reintentando…"
            } catch is CancellationError {
                return
            } catch {
                status = error.localizedDescription
                break
            }
            try? await Task.sleep(for: .seconds(1.5))
        }
        if status == nil || status == "Esperando al otro iPhone…" || status?.hasPrefix("Sin conexión") == true {
            status = "No ha llegado la confirmación del otro iPhone. Probad otra vez."
        }
        encounter.resetTap()
    }
}

// MARK: - 05 Buscar

private struct FindView: View {
    let quedada: Quedada?
    let encounter: Encounter
    let latido: Int
    let fuerza: Double
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text(header)
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(Theme.accent)
                .multilineTextAlignment(.center)
            Text(quedada?.otro.rol ?? "Buscando")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
            Spacer()
            ArrowRadar(angle: encounter.angle, latido: latido, fuerza: fuerza)
                .frame(width: 260, height: 260)
            Spacer()
            Text(distanceText)
                .font(.system(size: 76, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.smooth, value: distanceText)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(detail)
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button("Ya nos vemos", action: onClose)
                .buttonStyle(.kithSecondary)
            Text("Cuando estéis cara a cara, acercad los iPhone")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 56)
        .padding(.bottom, 8)
        .accessibilityElement(children: .contain)
    }

    private var header: String {
        guard let q = quedada else { return "" }
        let local = q.local?.nombre ?? "Quedada"
        return q.otroLlegado ? "\(local) · Los dos habéis llegado" : "\(local) · Esperando a que llegue"
    }

    private var distanceText: String {
        if let d = encounter.distance { return Bearing.distanceText(meters: d) }
        return encounter.link.isConnected ? "Cerca" : "—"
    }

    private var detail: String {
        if encounter.finder.permisoDenegado {
            return "Kith no tiene permiso de «Dispositivos cercanos». Actívalo en Ajustes › Kith, vuelve a abrir Buscar y, mientras, pulsad «Ya nos vemos»."
        }
        if let a = encounter.angle, encounter.distance != nil { return Bearing.text(angle: a) }
        if encounter.distance != nil, !encounter.simulated {
            if encounter.finder.usesCameraAssistance || encounter.finder.needsMovement {
                return "Mueve un poco el iPhone para orientar la flecha."
            }
            if !encounter.finder.providesDirection {
                return "Este iPhone mide la distancia, no la dirección. Gira despacio: el número baja al acercarte."
            }
            return "Apunta con la parte de arriba del iPhone hacia delante."
        }
        if encounter.link.isConnected { return "Estáis a pocos metros. Mira a tu alrededor." }
        if encounter.noUWB && !encounter.simulated { return "Este iPhone no mide la distancia. Pulsad «Ya nos vemos» cuando estéis cara a cara." }
        return "Buscando su iPhone…"
    }
}

private struct ArrowRadar: View {
    let angle: Double?
    /// Cambia con cada latido háptico; `fuerza` (0-1) es su intensidad.
    let latido: Int
    let fuerza: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .strokeBorder(Theme.line, lineWidth: 1)
                    .padding(CGFloat(i) * 40)
            }
            LatidoOnda(latido: latido, fuerza: fuerza, reduceMotion: reduceMotion)
            if let angle {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 92, weight: .bold))
                    .foregroundStyle(Theme.accent)
                    .rotationEffect(.radians(angle))
                    .animation(.smooth(duration: 0.4), value: angle)
                    .keyframeAnimator(initialValue: 1.0, trigger: latido) { flecha, escala in
                        flecha.scaleEffect(escala)
                    } keyframes: { _ in
                        SpringKeyframe(reduceMotion ? 1 : 1 + 0.08 * fuerza, duration: 0.1, spring: .snappy)
                        SpringKeyframe(1.0, duration: 0.35, spring: .smooth)
                    }
                    .accessibilityLabel("Flecha hacia \(Bearing.text(angle: angle))")
            } else {
                Circle()
                    .fill(Theme.accent.opacity(0.25))
                    .frame(width: 60, height: 60)
                    .scaleEffect(pulse ? 1.6 : 0.8)
                    .opacity(pulse ? 0 : 1)
                    .animation(.easeOut(duration: 1.4).repeatForever(autoreverses: false), value: pulse)
                    .onAppear { pulse = true }
                    .accessibilityLabel("Buscando")
            }
        }
    }
}

/// Onda del latido: un anillo turquesa que sale del centro y se apaga. Más visible cuanto más cerca.
/// Con «Reducir movimiento» no crece: solo se enciende y se apaga.
private struct LatidoOnda: View {
    let latido: Int
    let fuerza: Double
    let reduceMotion: Bool

    private struct Onda {
        var escala = 1.0
        var opacidad = 0.0
    }

    var body: some View {
        Circle()
            .strokeBorder(Theme.accent, lineWidth: 2)
            .keyframeAnimator(initialValue: Onda(), trigger: latido) { anillo, onda in
                anillo.scaleEffect(onda.escala).opacity(onda.opacidad)
            } keyframes: { _ in
                KeyframeTrack(\.escala) {
                    LinearKeyframe(reduceMotion ? 1 : 0.35, duration: 0)
                    CubicKeyframe(1.0, duration: 0.7)
                }
                KeyframeTrack(\.opacidad) {
                    LinearKeyframe(0.25 + 0.5 * fuerza, duration: 0.06)
                    CubicKeyframe(0, duration: 0.64)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - 05b Acercad los iPhone

private struct FaceToFaceView: View {
    let encounter: Encounter
    let demo: Bool
    let hasQuedada: Bool
    let tapping: Bool
    let status: String?
    /// Cambia con cada latido: los dos iPhone laten con él.
    let latido: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var float = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Estáis cara a cara")
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
                .padding(.top, 56)
            Spacer()
            ZStack {
                PhoneShape().rotationEffect(.degrees(-12)).offset(x: float ? -18 : -40)
                PhoneShape().rotationEffect(.degrees(10)).offset(x: float ? 18 : 40)
            }
            .frame(height: 240)
            .animation(.easeInOut(duration: 1.2).repeatForever(), value: float)
            .keyframeAnimator(initialValue: 1.0, trigger: latido) { telefonos, escala in
                telefonos.scaleEffect(escala)
            } keyframes: { _ in
                SpringKeyframe(reduceMotion ? 1 : 1.04, duration: 0.1, spring: .snappy)
                SpringKeyframe(1.0, duration: 0.3, spring: .smooth)
            }
            .onAppear { float = true }
            .accessibilityHidden(true)
            Spacer()
            peerStatus
            if let status {
                Text(status).font(.footnote).foregroundStyle(Theme.textSecondary).multilineTextAlignment(.center)
            }
            if hasQuedada || encounter.link.isConnected || encounter.simulated {
                Button {
                    encounter.confirmTogether(allowed: hasQuedada)
                } label: {
                    if tapping { ProgressView().tint(Theme.onAccent) } else { Text("Estamos juntos") }
                }
                .buttonStyle(.kithPrimary)
                .disabled(tapping)
            }
            Text("Acercad la parte de arriba de los dos iPhone. Como AirDrop: al tocaros, os veréis las caras. Si no salta solo, basta con que uno pulse «Estamos juntos».")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var peerStatus: some View {
        if let d = encounter.distance, encounter.hasPreciseRanging {
            Pill(text: Bearing.distanceText(meters: d), systemImage: "wave.3.right")
        } else if encounter.link.isConnected {
            Pill(text: "Conectado con el otro iPhone", systemImage: "checkmark.circle")
        } else if demo {
            Pill(text: "Demo: pulsa «Estamos juntos»", systemImage: "theatermasks")
        } else {
            Label("Buscando el otro iPhone…", systemImage: "antenna.radiowaves.left.and.right")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
        }
    }
}

private struct PhoneShape: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Theme.surface)
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Theme.line, lineWidth: 2))
            .frame(width: 96, height: 190)
            .shadow(color: Theme.accent.opacity(0.35), radius: 24, y: 12)
    }
}
