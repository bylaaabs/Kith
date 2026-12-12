import SwiftUI

/// 05 Buscar → 05b Acercad los iPhone → 06 Tap y revelado. Acaba en «Listo», en lo alto.
/// La valoración va después del café, desde Tus kith.
/// Vale para una quedada y para cualquier encuentro en persona ("He conocido a alguien").
struct EncounterFlowView: View {
    enum Mode {
        case quedada(Quedada)
        case encuentro
    }

    enum Phase: Equatable {
        case buscar, caraACara, revelado(Conexion)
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
    /// Taps sin confirmación del otro: cada uno vibra con aviso y el botón dice «Probar otra vez».
    @State private var fallos = 0
    /// En el destello del revelado el fondo pasa a `.match`.
    @State private var fondoMatch = false
    @State private var tapTask: Task<Void, Never>?
    @State private var hapticos = HapticsEncuentro()
    /// Sube con cada latido: la flecha y el anillo laten con él.
    @State private var latidos = 0
    @State private var fuerzaLatido = 0.3
    /// "Aquí": 1,2 s de llegada antes de pasar a cara a cara.
    @State private var llegando = false
    /// El otro canceló mientras buscabas: aviso y cierre.
    @State private var cancelada = false
    /// Contacto físico (o «Estamos juntos»): un golpe suave; el fuerte llega cuando el servidor confirma.
    @State private var toques = 0
    /// Última distancia anunciada a VoiceOver (cada ~5 m).
    @State private var anunciada: Float?

    init(mode: Mode, encounter: Encounter) {
        self.mode = mode
        self.encounter = encounter
        switch mode {
        case .quedada(let q):
            _quedada = State(initialValue: q)
            // Sin su iPhone no hay nada que buscar: directamente a cara a cara.
            _phase = State(initialValue: q.sinSuMovil ? .caraACara : .buscar)
        case .encuentro:
            _phase = State(initialValue: .caraACara)
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            FondoKith(fondo: fondoMatch ? .match : .faro)
            Group {
                switch phase {
                case .buscar:
                    FindView(quedada: quedada, encounter: encounter, latido: latidos, fuerza: fuerzaLatido, aqui: llegando) {
                        llegar()
                    }
                case .caraACara:
                    FaceToFaceView(
                        encounter: encounter, hasQuedada: quedadaId != nil, sinSuMovil: quedada?.sinSuMovil == true,
                        tapping: tapping, status: status, latido: latidos, fallos: fallos)
                case .revelado(let c):
                    RevealView(conexion: c, hapticos: hapticos, onFundido: { fondoMatch = true }, onListo: { dismiss() })
                }
            }
            .foregroundStyle(.white)
            .transition(.opacity)

            if cancelada {
                VStack(spacing: 10) {
                    Image(systemName: "cup.and.saucer")
                        .font(.system(size: 40, weight: .semibold))
                        .accessibilityHidden(true)
                    Text("Ha cancelado el café")
                        .font(.kithDisplay(28, .heavy, relativeTo: .title))
                    Text("No pasa nada: Kith te propondrá a otra persona.")
                        .font(.kithTexto(16, .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(.white)
                .padding(28)
                .kithGlass(in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .padding(.horizontal, Theme.margin)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .accessibilityElement(children: .combine)
            }

            if !isFinal {
                BotonCerrarCristal { dismiss() }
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
        // Solo distancia medida de verdad (UWB): nunca se llega sola por una estimación.
        .onChange(of: encounter.distance) {
            guard phase == .buscar, let d = encounter.distance else { return }
            if d < 1.5 { llegar() } else { anunciarDistancia(d) }
        }
        .onChange(of: encounter.tapped) { _, tapped in
            guard tapped else { return }
            toques += 1
            if phase == .buscar { withAnimation(.smooth) { phase = .caraACara } }
        }
        .onChange(of: status) { _, nuevo in
            if let nuevo { anunciar(nuevo) }
        }
        .task(id: pollingId) { await poll() }
        .task(id: latiendo) { await latir() }
        .onChange(of: phase) { anterior, nueva in
            if anterior == .buscar, nueva == .caraACara {
                hapticos.caraACara()
                latidos += 1
            }
        }
        // Mientras se confirma el tap, las tazas laten en blanco cada 0,8 s. Solo visual: el háptico ya sonó.
        .task(id: tapping) {
            while tapping && !Task.isCancelled {
                fuerzaLatido = 0.7
                latidos += 1
                try? await Task.sleep(for: .milliseconds(800))
            }
        }
        .sensoryFeedback(.warning, trigger: fallos)
        .sensoryFeedback(.impact(weight: .light, intensity: 0.8), trigger: toques)
        .sensoryFeedback(Haptics.aviso, trigger: cancelada) { _, nueva in nueva }
    }

    private func anunciar(_ texto: String) {
        AccessibilityNotification.Announcement(texto).post()
    }

    /// Con VoiceOver, la distancia se dice cada ~5 m (no en cada lectura).
    private func anunciarDistancia(_ d: Float) {
        if let a = anunciada, abs(a - d) < 5 { return }
        anunciada = d
        anunciar("A \(Bearing.distanceText(meters: d))")
    }

    /// Llegada: la brújula se llena y dice "Aquí" 1,2 s; luego, cara a cara.
    private func llegar() {
        guard phase == .buscar, !llegando else { return }
        llegando = true
        anunciar("Estáis a un paso. Juntad los iPhone.")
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
            peerTokenFromServer: quedada?.otroNiToken)
    }

    /// Consulta la quedada cada 2 s: llegada del otro y su token de NearbyInteraction.
    private func poll() async {
        guard case .quedada(let q) = mode else { return }
        while !Task.isCancelled {
            if let nueva = await app.intentar(reintentos: 0, silencioso: true, { try await $0.quedada(id: q.id) }) {
                quedada = nueva
                switch nueva.estado {
                case .cancelada:
                    await cerrarCancelada()
                    return
                case .conectados:
                    // El otro ya confirmó el tap: se pide la conexión y se revela aquí también.
                    if !tapping { tapTask = Task { await tap(peerId: nil) } }
                    return
                default:
                    encounter.serverToken(nueva.otroNiToken)
                    if nueva.sinSuMovil, phase == .buscar { withAnimation(.smooth) { phase = .caraACara } }
                }
            }
            try? await Task.sleep(for: .seconds(2))
        }
    }

    /// El otro canceló: para de buscar, avisa y cierra.
    private func cerrarCancelada() async {
        tapTask?.cancel()
        encounter.stop()
        withAnimation(.smooth) { cancelada = true }
        anunciar("Ha cancelado el café.")
        try? await Task.sleep(for: .seconds(2.4))
        dismiss()
    }

    /// POST /api/tap. Conecta solo si los dos lo envían en menos de 30 s: reintenta mientras tanto.
    /// En una quedada (también la que crea el agitar) se manda siempre el id de la quedada.
    private func tap(peerId: String?) async {
        guard !tapping else { return }
        let otroId = quedadaId ?? peerId
        guard let otroId else {
            status = "Aún no veo el otro iPhone. Acercaos un poco más."
            fallos += 1
            encounter.resetTap()
            return
        }
        tapping = true
        status = nil
        defer { tapping = false }
        let deadline = Date.now.addingTimeInterval(30)
        while Date.now < deadline, !Task.isCancelled {
            do {
                let r = try await app.service.tap(con: otroId)
                if r.estado == .conectados, let c = r.conexion {
                    hapticos.tap()
                    withAnimation(.spring(duration: 0.6, bounce: 0.25)) { phase = .revelado(c) }
                    return
                }
                status = "Esperando a su iPhone…"
            } catch KithError.sinRespuesta {
                status = "Sin conexión. Reintentando…"
            } catch is CancellationError {
                return
            } catch {
                status = error.localizedDescription
                break
            }
            try? await Task.sleep(for: .seconds(1.5))
        }
        if status == nil || status == "Esperando a su iPhone…" || status?.hasPrefix("Sin conexión") == true {
            status = "Casi. Volved a juntar los iPhone."
        }
        if !Task.isCancelled { fallos += 1 }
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
    /// A los 12 s sin su iPhone ni distancia, el detalle propone el siguiente paso y el botón se ilumina.
    @State private var sinRastro = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var perdido: Bool { sinRastro && encounter.distance == nil && !encounter.link.isConnected && !aqui }

    var body: some View {
        VStack(spacing: 8) {
            if !header.isEmpty {
                Text(header)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            Text(titulo)
                .font(.kithDisplay(22, .bold, relativeTo: .title3))
                .multilineTextAlignment(.center)
            Spacer(minLength: 12)
            Brujula(angle: encounter.angle, latido: latido, fuerza: fuerza, aqui: aqui)
                .frame(maxWidth: 280, maxHeight: 280)
                .aspectRatio(1, contentMode: .fit)
            Spacer(minLength: 12)
            cifra
            Text(detail)
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .frame(minHeight: 44, alignment: .top)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button("Ya nos vemos", action: onClose)
                .buttonStyle(BotonBlancoKith())
                .disabled(aqui)
                .overlay {
                    Capsule()
                        .strokeBorder(Color.white.opacity(perdido ? 0.6 : 0), lineWidth: 2)
                        .padding(-5)
                        .scaleEffect(perdido && !reduceMotion ? 1.02 : 1)
                        .animation(reduceMotion ? nil : .easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: perdido)
                        .allowsHitTesting(false)
                }
                .sensoryFeedback(Haptics.golpeMedio, trigger: perdido) { _, nuevo in nuevo }
            Text("Cuando estéis cara a cara, juntad los iPhone.")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 52)
        .padding(.bottom, 8)
        .accessibilityElement(children: .contain)
        .task {
            try? await Task.sleep(for: .seconds(12))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth) { sinRastro = true }
        }
    }

    /// El puesto a ciegas; en un café directo (sin puesto) o sin quedada, un título genérico.
    private var titulo: String {
        guard let q = quedada else { return "Buscando" }
        return q.otro.rol.isEmpty ? (q.esACiegas ? "Buscando" : "Tu café") : q.otro.rol
    }

    /// La cifra en Allo con cifras tabulares y la unidad más pequeña.
    @ViewBuilder
    private var cifra: some View {
        let partes = distanceText.split(separator: " ").map(String.init)
        Group {
            if partes.count == 2 {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(partes[0]).font(.kithDato(56, .medium)).contentTransition(.numericText())
                    Text(partes[1]).font(.kithDato(24, .semibold))
                }
            } else {
                Text(distanceText).font(.kithDato(56, .medium))
            }
        }
        .foregroundStyle(.white)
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
            return "Activa «Dispositivos cercanos» en Ajustes. Mientras, pulsad «Ya nos vemos»."
        }
        if encounter.link.redLocalDenegada {
            return "Activa «Red local» para Kith en Ajustes. Mientras, pulsad «Ya nos vemos»."
        }
        if let a = encounter.angle, let d = encounter.distance { return "Está a \(Bearing.distanceText(meters: d)), \(Bearing.text(angle: a))." }
        if encounter.distance != nil {
            if encounter.finder.usesCameraAssistance || encounter.finder.needsMovement {
                return "Mueve un poco el iPhone para orientar la aguja."
            }
            if !encounter.finder.providesDirection {
                return "Gira despacio: el número baja cuando te acercas."
            }
            return "Apunta con la parte de arriba del iPhone hacia delante."
        }
        if encounter.link.isConnected { return "Estáis a pocos metros. Mira a tu alrededor." }
        if encounter.noUWB { return "Este iPhone no mide la distancia. Pulsad «Ya nos vemos» cuando estéis cara a cara." }
        if perdido {
            return quedada?.otroLlegado == true
                ? "Ya ha llegado. Si os veis, pulsa «Ya nos vemos»."
                : "Aún no veo su iPhone. Si ya os veis, pulsa «Ya nos vemos»."
        }
        return "Buscando su iPhone. Mantén Kith abierto."
    }
}

/// La brújula de la marca, de cristal sobre el azul: 36 marcas, aguja blanca y el punto del otro.
/// Al llegar se llena de blanco y dice "Aquí" en noche. Se escala con el sitio que tenga (SE a Pro Max).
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
        GeometryReader { geo in
            let r = min(geo.size.width, geo.size.height) / 2
            ZStack {
                Circle()
                    .fill(.clear)
                    .kithGlass(in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.28), lineWidth: 1.5))
                    .entradaKith()
                ForEach(0..<36, id: \.self) { i in
                    Capsule()
                        .fill(.white.opacity(0.7))
                        .frame(width: 2, height: r * 0.07)
                        .offset(y: -r * 0.914)
                        .rotationEffect(.degrees(Double(i) * 10))
                }
                Circle().strokeBorder(Color.white.opacity(0.28), lineWidth: 2).padding(r * 0.314)
                LatidoOnda(latido: latido, fuerza: fuerza, reduceMotion: reduceMotion)
                Circle()
                    .fill(.white)
                    .scaleEffect(aqui ? 1 : 0.001)
                    .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.3), value: aqui)
                if let angle {
                    ZStack {
                        Circle()
                            .fill(aqui ? Theme.noche : .white)
                            .frame(width: 12, height: 12)
                            .shadow(color: .white.opacity(aqui ? 0 : 0.8), radius: 6)
                            .overlay(Circle().strokeBorder(Color.white.opacity(aqui ? 0 : 0.45), lineWidth: 1).padding(-5))
                            .offset(y: -r * 0.714)
                        Aguja()
                            .fill(aqui ? Theme.noche : .white)
                            .overlay(Aguja().stroke(aqui ? Theme.noche : .white, style: StrokeStyle(lineWidth: 6, lineJoin: .round)))
                            .frame(width: r * 0.8, height: r * 0.8)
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
                        .fill(.white.opacity(0.35))
                        .frame(width: r * 0.43, height: r * 0.43)
                        .scaleEffect(pulse ? 1.2 : 0.94)
                        .opacity(pulse ? 0.25 : 0.7)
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
            .frame(width: geo.size.width, height: geo.size.height)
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

/// Onda del latido: un anillo que sale del centro y se apaga. Más visible cuanto más cerca.
/// Con «Reducir movimiento» no crece: solo se enciende y se apaga.
private struct LatidoOnda: View {
    let latido: Int
    let fuerza: Double
    let reduceMotion: Bool
    var color: Color = .white

    private struct Onda {
        var escala = 1.0
        var opacidad = 0.0
    }

    var body: some View {
        Circle()
            .strokeBorder(color, lineWidth: 2)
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
    let hasQuedada: Bool
    /// La otra persona no lleva Kith en un iPhone: el tap lo confirma quien está allí.
    let sinSuMovil: Bool
    let tapping: Bool
    let status: String?
    /// Cambia con cada latido: las dos tazas y la onda laten con él.
    let latido: Int
    /// Taps sin confirmar: con alguno, el botón dice «Probar otra vez».
    let fallos: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var float = false
    /// Sin el otro iPhone a los 15 s, una pista de qué hacer.
    @State private var ayuda = false

    private var conectando: Bool { encounter.tapped || tapping }
    private var titulo: String { hasQuedada ? "Estáis en la misma mesa." : "Ya estáis cara a cara." }

    var body: some View {
        VStack(spacing: 16) {
            Text(conectando ? "Conectando…" : titulo)
                .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
                .animation(.smooth(duration: 0.25), value: conectando)
                .padding(.top, 56)
                .padding(.horizontal, 36)
            Spacer()
            ZStack {
                LatidoOnda(latido: latido, fuerza: 0.7, reduceMotion: reduceMotion, color: .white)
                    .frame(width: 240, height: 240)
                DosTazas(size: 116, juntas: float || reduceMotion)
                    .scaleEffect(conectando && !reduceMotion ? 1.06 : 1)
                    .animation(.spring(duration: 0.35, bounce: 0.3), value: conectando)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 1.9), value: float)
                    .keyframeAnimator(initialValue: 1.0, trigger: latido) { tazas, escala in
                        tazas.scaleEffect(escala)
                    } keyframes: { _ in
                        SpringKeyframe(reduceMotion ? 1 : 1.04, duration: 0.1, spring: .snappy)
                        SpringKeyframe(1.0, duration: 0.3, spring: .smooth)
                    }
                    .onAppear { float = true }
            }
            Spacer()
            VStack(spacing: 8) {
                peerStatus
                if let status {
                    capsula(status)
                } else if sinSuMovil, !conectando {
                    capsula("No usa Kith en el móvil. Cuando estéis juntos, pulsa «Estamos juntos».")
                } else if encounter.link.redLocalDenegada, !conectando {
                    capsula("Activa «Red local» para Kith en Ajustes para ver su iPhone.")
                } else if ayuda, !conectando {
                    capsula(hasQuedada
                        ? "¿No conecta? Pulsa «Estamos juntos» cuando estéis frente a frente."
                        : "Abrid Kith los dos en esta pantalla y acercad los iPhone.")
                }
            }
            .animation(.smooth(duration: 0.25), value: status)
            .animation(.smooth(duration: 0.25), value: ayuda)
            if hasQuedada || encounter.link.isConnected {
                Button {
                    encounter.confirmTogether(allowed: hasQuedada)
                } label: {
                    if tapping { ProgressView().tint(Theme.noche) } else { Text(fallos > 0 && !conectando ? "Probar otra vez" : "Estamos juntos") }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(tapping)
                .transition(.opacity)
            }
            Text(sinSuMovil ? "Saludad y pulsa «Estamos juntos»." : "Juntad la parte de arriba de los iPhone.")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .animation(.smooth(duration: 0.25), value: encounter.link.isConnected)
        .task {
            guard !sinSuMovil else { return }
            try? await Task.sleep(for: .seconds(15))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth) { ayuda = !encounter.link.isConnected }
        }
    }

    private func capsula(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(16, .semibold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .kithGlass(in: Capsule())
            .transition(.opacity)
    }

    @ViewBuilder
    private var peerStatus: some View {
        if let d = encounter.distance, encounter.hasPreciseRanging {
            Text(Bearing.distanceText(meters: d)).font(.kithDato(15, .semibold)).foregroundStyle(Color.white.opacity(0.9))
        } else if encounter.link.isConnected {
            Text("Conectado con su iPhone").font(.kithTexto(15, .semibold)).foregroundStyle(Color.white.opacity(0.9))
        } else if !sinSuMovil {
            Text("Buscando su iPhone…").font(.kithTexto(15, .semibold)).foregroundStyle(Color.white.opacity(0.9))
        }
    }
}
