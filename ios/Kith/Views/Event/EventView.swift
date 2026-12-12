import SwiftUI

/// 07 Modo evento: check-in, agitar para descubrir y quién te conviene en la sala.
struct EventView: View {
    @Environment(AppModel.self) private var app
    let evento: Evento

    @State private var checkedIn = false
    @State private var sala: [Propuesta] = []
    @State private var shake = ShakeMonitor()
    @State private var shaking = false
    @State private var shakeCount = 0
    @State private var match: RespuestaAgitar?
    @State private var noMatch = false
    @State private var meeting = false
    @State private var quedadaEncuentro: Quedada?
    @State private var abriendo = false
    @State private var encounter = Encounter()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                EventBanner(evento: evento).allowsHitTesting(false)
                Text("Agita para descubrir").font(.kith(.largeTitle).weight(.bold))
                if checkedIn {
                    shakeCard
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Di que estás aquí y te enseñamos a quién te conviene conocer en la sala, a ciegas.")
                            .font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
                        Button("Estoy aquí", systemImage: "mappin.circle") { Task { await checkin() } }
                            .buttonStyle(.kithPrimary)
                    }
                }
                if let match, let ficha = match.otro {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Habéis agitado a la vez").sectionLabel()
                        BlindRow(ficha: ficha, detail: match.propuesta?.porqueParaTi)
                        if let p = match.propuesta {
                            Text("«\(p.pregunta)»").font(.kith(.callout))
                        }
                        Button("Acercaos y haced tap", systemImage: "iphone.radiowaves.left.and.right") {
                            Task { await abrirEncuentro(match) }
                        }
                        .buttonStyle(.kithPrimary)
                        .disabled(abriendo)
                    }
                    .kithCard(highlighted: true)
                    .transition(.scale.combined(with: .opacity))
                } else if noMatch {
                    Text("Nadie ha agitado a la vez. Prueba otra vez con alguien cerca.")
                        .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
                }
                if !sala.isEmpty {
                    Text("Te conviene en esta sala").font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary)
                    ForEach(sala.prefix(3)) { p in
                        BlindRow(ficha: p.otro, detail: p.porqueParaTi)
                            .kithCard()
                    }
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 24)
        }
        .kithFondo(.faro)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .heavy), trigger: shakeCount)
        .onAppear {
            shake.onShake = { Task { await agitar() } }
            if checkedIn { shake.start() }
            app.mantenerPantalla(true)
        }
        .onDisappear {
            shake.stop()
            app.mantenerPantalla(false)
        }
        .fullScreenCover(item: $quedadaEncuentro, onDismiss: { if checkedIn { shake.start() } }) { q in
            EncounterFlowView(mode: .quedada(q), encounter: encounter)
        }
        .fullScreenCover(isPresented: $meeting, onDismiss: { if checkedIn { shake.start() } }) {
            EncounterFlowView(mode: .encuentro, encounter: encounter)
        }
    }

    private var shakeCard: some View {
        Button {
            Task { await agitar() }
        } label: {
            VStack(spacing: 16) {
                Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.accent)
                    .symbolEffect(.bounce, value: shakeCount)
                Text(shaking ? "Buscando a quien agitó contigo…" : "Agita el móvil a la vez que alguien cerca")
                    .font(.kith(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                if !shake.isAvailable {
                    Text("Sin acelerómetro: toca aquí para simular").font(.kith(.caption)).foregroundStyle(Theme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 200)
            .kithCard()
        }
        .buttonStyle(.plain)
        .disabled(shaking)
        .accessibilityLabel("Agitar para descubrir")
        .accessibilityHint("También puedes tocar para simular el gesto")
    }

    private func checkin() async {
        let id = evento.id
        guard await app.intentar(sinFallbackDemo: true, { try await $0.checkin(evento: id) }) != nil else { return }
        withAnimation { checkedIn = true }
        shake.start()
        if let s = await app.intentar({ try await $0.sala(evento: id) }) { sala = s.propuestas }
    }

    private func agitar() async {
        guard !shaking else { return }
        shaking = true
        shakeCount += 1
        defer { shaking = false }
        let id = evento.id
        let now = Date.now
        guard let r = await app.intentar(sinFallbackDemo: true, { try await $0.agitar(evento: id, en: now) }) else { return }
        withAnimation(.snappy) {
            match = r.otro == nil ? nil : r
            noMatch = r.otro == nil
        }
    }
}

extension EventView {
    /// El agitar ya crea una quedada (`propuesta.quedada_id`): el encuentro va en modo quedada, así el tap
    /// usa su id y Multipeer solo conecta con el iPhone de esa quedada.
    fileprivate func abrirEncuentro(_ match: RespuestaAgitar) async {
        guard let qid = match.propuesta?.quedadaId else {
            meeting = true
            return
        }
        abriendo = true
        defer { abriendo = false }
        if let q = await app.intentar(sinFallbackDemo: true, { try await $0.quedada(id: qid) }) {
            shake.stop()
            quedadaEncuentro = q
        }
    }
}

private struct BlindRow: View {
    let ficha: Ficha
    let detail: String?

    var body: some View {
        HStack(spacing: 12) {
            BlindAvatar()
            VStack(alignment: .leading, spacing: 2) {
                Text(ficha.rol).font(.kith(.headline))
                if let detail { Text(detail).font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary) }
            }
            Spacer(minLength: 0)
            if let d = Formato.distancia(km: ficha.distanciaKm) {
                Text(d).font(.kith(.caption).weight(.semibold)).foregroundStyle(Theme.accent)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Theme.accent.opacity(0.14), in: .capsule)
            }
        }
    }
}
