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
    /// "Aquí": 1,2 s de llegada antes de pasar a cara a cara.
    @State private var llegando = false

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
            if phase == .buscar || phase == .caraACara {
                FondoKith(fondo: .faro)
            } else {
                FondoKith(fondo: .match)
            }
            Group {
                switch phase {
                case .buscar:
                    FindView(quedada: quedada, encounter: encounter, latido: latidos, fuerza: fuerzaLatido, aqui: llegando) {
                        llegar()
                    }
                case .caraACara:
                    FaceToFaceView(encounter: encounter, demo: app.encuentroSimulado, hasQuedada: quedadaId != nil, tapping: tapping, status: status, latido: latidos)
                case .revelado(let c):
                    RevealView(conexion: c, hapticos: hapticos) { withAnimation(.smooth) { phase = .valoracion(c) } }
                case .valoracion(let c):
                    RatingView(conexion: c) { dismiss() }
                }
            }
            .foregroundStyle(Theme.noche)
            .transition(.opacity)

            if !isFinal {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.kith(.headline))
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .foregroundStyle(Theme.noche).background(Color.white, in: .circle)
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
            if phase == .buscar, let d = encounter.distance, d < 1.5 { llegar() }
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

    /// Llegada: la brújula se llena y dice "Aquí" 1,2 s; luego, cara a cara.
    private func llegar() {
        guard phase == .buscar, !llegando else { return }
        llegando = true
        Task {
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth) { phase = .caraACara }
            llegando = false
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
        #if DEBUG
        if DebugNav.abrir == "juntos" {
            Task { try? await Task.sleep(for: .seconds(14)); encounter.confirmTogether(allowed: true) }
        }
        #endif
        // Cada token propio nuevo se sube al servidor, por si Multipeer no llega a conectar.
        encounter.onMyToken = { token in
            guard let qid else { return }
            Task { _ = try? await app.service.llegado(quedada: qid, niToken: token) }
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
            if let nueva = await app.intentar(reintentos: 0, silencioso: true, { try await $0.quedada(id: q.id) }) {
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
        let otroId = quedadaId ?? peerId
        guard let otroId else {
            status = "Aún no veo el otro iPhone. Acercaos un poco más."
            encounter.resetTap()
            return
        }
        tapping = true
        defer { tapping = false }
        let deadline = Date.now.addingTimeInterval(30)
        while Date.now < deadline, !Task.isCancelled {
            do {
                let r = try await app.service.tap(con: otroId)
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
    let aqui: Bool
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text(header)
                .font(.kithTexto(15, .medium))
                .foregroundStyle(Theme.noche)
                .multilineTextAlignment(.center)
            Text(quedada?.otro.rol ?? "Buscando")
                .font(.kithDisplay(22, .bold, relativeTo: .title3))
                .multilineTextAlignment(.center)
            Spacer()
            Brujula(angle: encounter.angle, latido: latido, fuerza: fuerza, aqui: aqui)
                .frame(width: 280, height: 280)
            Spacer()
            cifra
            Text(detail)
                .font(.kithTexto(16))
                .foregroundStyle(Theme.noche)
                .multilineTextAlignment(.center)
                .frame(minHeight: 44, alignment: .top)
            Spacer()
            Button("Ya nos vemos", action: onClose)
                .buttonStyle(.kithPrimarySobreClaro)
                .disabled(aqui)
            Text("Cuando estéis cara a cara, juntad los iPhone")
                .font(.kithTexto(13))
                .foregroundStyle(Theme.noche)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 56)
        .padding(.bottom, 8)
        .accessibilityElement(children: .contain)
    }

    /// La cifra en Martian Mono y la unidad más pequeña.
    @ViewBuilder
    private var cifra: some View {
        let partes = distanceText.split(separator: " ").map(String.init)
        Group {
            if partes.count == 2 {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(partes[0]).font(.kithDato(56, .medium)).contentTransition(.numericText())
                    Text(partes[1]).font(.kithDato(24, .regular))
                }
            } else {
                Text(distanceText).font(.kithDato(56, .medium))
            }
        }
        .monospacedDigit()
        .animation(.smooth, value: distanceText)
        .minimumScaleFactor(0.5)
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(distanceText)
    }

    private var header: String {
        guard let q = quedada else { return "" }
        let local = q.local?.nombre ?? "Quedada"
        return q.otroLlegado ? "\(local) · Los dos habéis llegado" : "\(local) · Esperando a que llegue"
    }

    private var distanceText: String {
        if aqui { return "Aquí" }
        if let d = encounter.distance { return Bearing.distanceText(meters: d) }
        return encounter.link.isConnected ? "Cerca" : "—"
    }

    private var detail: String {
        if aqui { return "Estáis a un paso." }
        if encounter.finder.permisoDenegado {
            return "Kith necesita «Dispositivos cercanos». Actívalo en Ajustes › Kith y vuelve a abrir Buscar. Mientras, pulsad «Ya nos vemos»."
        }
        if let a = encounter.angle, let d = encounter.distance { return "Está a \(Bearing.distanceText(meters: d)), \(Bearing.text(angle: a))." }
        if encounter.distance != nil, !encounter.simulated {
            if encounter.finder.usesCameraAssistance || encounter.finder.needsMovement {
                return "Mueve un poco el iPhone para orientar la aguja."
            }
            if !encounter.finder.providesDirection {
                return "Gira despacio: el número baja cuando te acercas."
            }
            return "Apunta con la parte de arriba del iPhone hacia delante."
        }
        if encounter.link.isConnected { return "Estáis a pocos metros. Mira a tu alrededor." }
        if encounter.noUWB && !encounter.simulated { return "Este iPhone no mide la distancia. Pulsad «Ya nos vemos» cuando estéis cara a cara." }
        return "No encuentro su iPhone. Acercaos un poco más."
    }
}

/// La brújula de la marca: disco, 36 marcas, aguja azul y el punto del otro. Al llegar se llena de azul y dice "Aquí".
/// Solo transform y opacidad. La lógica de cercanía y el latido háptico no se tocan: llegan por `angle`, `latido` y `fuerza`.
private struct Brujula: View {
    let angle: Double?
    /// Cambia con cada latido háptico; `fuerza` (0-1) es su intensidad.
    let latido: Int
    let fuerza: Double
    let aqui: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.86)).entradaKith()
            ForEach(0..<36, id: \.self) { i in
                Capsule()
                    .fill(Theme.azul700.opacity(0.6))
                    .frame(width: 2, height: 10)
                    .offset(y: -128)
                    .rotationEffect(.degrees(Double(i) * 10))
            }
            Circle().strokeBorder(Theme.azul.opacity(0.55), lineWidth: 2).padding(44)
            LatidoOnda(latido: latido, fuerza: fuerza, reduceMotion: reduceMotion)
            Circle()
                .fill(Theme.azul)
                .scaleEffect(aqui ? 1 : 0.001)
                .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.3), value: aqui)
            if let angle {
                ZStack {
                    Circle().fill(aqui ? Theme.noche : .white).frame(width: 12, height: 12).offset(y: -100)
                    Aguja()
                        .fill(aqui ? Theme.noche : Theme.azul700)
                        .overlay(Aguja().stroke(aqui ? Theme.noche : Theme.azul700, style: StrokeStyle(lineWidth: 6, lineJoin: .round)))
                        .frame(width: 112, height: 112)
                }
                .rotationEffect(.radians(angle))
                .animation(.smooth(duration: 0.4), value: angle)
                .keyframeAnimator(initialValue: 1.0, trigger: latido) { aguja, escala in
                    aguja.scaleEffect(escala)
                } keyframes: { _ in
                    SpringKeyframe(reduceMotion ? 1 : 1 + 0.08 * fuerza, duration: 0.1, spring: .snappy)
                    SpringKeyframe(1.0, duration: 0.35, spring: .smooth)
                }
                .accessibilityLabel("Aguja hacia \(Bearing.text(angle: angle))")
            } else if !aqui {
                Circle()
                    .fill(Theme.azul.opacity(0.25))
                    .frame(width: 60, height: 60)
                    .scaleEffect(pulse ? 1.2 : 0.94)
                    .opacity(pulse ? 0.2 : 0.65)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 4.5).repeatForever(autoreverses: true), value: pulse)
                    .onAppear { pulse = true }
                    .accessibilityLabel("Buscando")
            }
            Text("Aquí")
                .font(.kithDisplay(44, .heavy))
                .foregroundStyle(Theme.noche)
                .scaleEffect(aqui ? 1 : 0.6)
                .opacity(aqui ? 1 : 0)
                .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.35), value: aqui)
        }
        .keyframeAnimator(initialValue: 0.0, trigger: aqui) { disco, dx in
            disco.offset(x: dx)
        } keyframes: { _ in
            let temblor: Double = (aqui && !reduceMotion) ? 4 : 0
            KeyframeTrack {
                LinearKeyframe(0, duration: 0.01)
                LinearKeyframe(temblor, duration: 0.07)
                LinearKeyframe(-temblor, duration: 0.09)
                LinearKeyframe(0, duration: 0.07)
            }
        }
    }
}

/// Onda del latido: un anillo azul que sale del centro y se apaga. Más visible cuanto más cerca.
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
    /// Cambia con cada latido: las dos tazas laten con él.
    let latido: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var float = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Estáis en la misma mesa.")
                .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                .multilineTextAlignment(.center)
                .padding(.top, 56)
            Spacer()
            DosTazas(size: 116, juntas: float || reduceMotion)
                .animation(reduceMotion ? nil : .easeInOut(duration: 1.9), value: float)
                .keyframeAnimator(initialValue: 1.0, trigger: latido) { tazas, escala in
                    tazas.scaleEffect(escala)
                } keyframes: { _ in
                    SpringKeyframe(reduceMotion ? 1 : 1.04, duration: 0.1, spring: .snappy)
                    SpringKeyframe(1.0, duration: 0.3, spring: .smooth)
                }
                .onAppear { float = true }
            Spacer()
            peerStatus
            if let status {
                Text(status).font(.kith(.footnote)).foregroundStyle(Theme.noche).multilineTextAlignment(.center)
            }
            if hasQuedada || encounter.link.isConnected || encounter.simulated {
                Button {
                    encounter.confirmTogether(allowed: hasQuedada)
                } label: {
                    if tapping { ProgressView().tint(.white) } else { Text("Estamos juntos") }
                }
                .buttonStyle(.kithPrimarySobreClaro)
                .disabled(tapping)
            }
            Text("Juntad la parte de arriba de los dos iPhone.")
                .font(.kithTexto(14))
                .foregroundStyle(Theme.noche)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var peerStatus: some View {
        if let d = encounter.distance, encounter.hasPreciseRanging {
            Text(Bearing.distanceText(meters: d)).font(.kithDato(14, .medium)).foregroundStyle(Theme.noche)
        } else if encounter.link.isConnected {
            Text("Conectado con el otro iPhone").font(.kithTexto(14, .medium)).foregroundStyle(Theme.noche)
        } else if !demo {
            Text("Buscando el otro iPhone…").font(.kithTexto(14)).foregroundStyle(Theme.noche)
        }
    }
}
