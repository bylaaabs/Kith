import SwiftUI

/// 03 Propuestas de la semana, a ciegas.
struct ProposalsView: View {
    @Environment(AppModel.self) private var app
    @State private var semana: PropuestasSemana?
    @State private var evento: Evento?
    @State private var expanded: String?
    @State private var busy: String?
    @State private var matchCount = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DemoBanner()
                    if let evento {
                        NavigationLink {
                            EventView(evento: evento)
                        } label: {
                            EventBanner(evento: evento)
                        }
                        .buttonStyle(.plain)
                    }
                    Text("3 personas con las que ganáis los dos. Sin fotos ni nombres.")
                        .font(.callout)
                        .foregroundStyle(Theme.textSecondary)
                    if let semana {
                        if semana.nadieEncaja || semana.propuestas.isEmpty {
                            EmptyStateView(
                                title: "Nadie encaja esta semana",
                                systemImage: "moon.zzz",
                                message: "Prefiero no proponerte a nadie antes que hacerte perder el tiempo. El lunes vuelvo a buscar.")
                                .padding(.top, 40)
                        } else {
                            ForEach(semana.propuestas) { p in
                                ProposalCard(
                                    propuesta: p,
                                    expanded: expanded == p.id || (expanded == nil && p.id == semana.propuestas.first?.id),
                                    busy: busy == p.id,
                                    onExpand: { withAnimation(.snappy) { expanded = p.id } },
                                    onAnswer: { acepta in Task { await responder(p, acepta: acepta) } },
                                    onOpenMeetup: { abrir(p) })
                            }
                        }
                    } else {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 60)
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
            }
            .navigationTitle("Esta semana")
            .refreshable { await cargar() }
            .task { await cargar() }
            .sensoryFeedback(.success, trigger: matchCount)
        }
    }

    private func cargar() async {
        async let s = app.intentar { try await $0.propuestas() }
        async let e = app.intentar { try await $0.eventoActual() }
        if let s = await s { semana = s }
        evento = (await e) ?? nil
    }

    private func responder(_ p: Propuesta, acepta: Bool) async {
        busy = p.id
        defer { busy = nil }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: acepta) }) else { return }
        withAnimation(.snappy) {
            if nueva.estado == .pasada {
                semana?.propuestas.removeAll { $0.id == p.id }
                if semana?.propuestas.isEmpty == true { semana?.nadieEncaja = true }
            } else if let i = semana?.propuestas.firstIndex(where: { $0.id == p.id }) {
                semana?.propuestas[i] = nueva
            }
        }
        if nueva.estado == .match {
            matchCount += 1
            abrir(nueva)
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
                .font(.footnote.weight(.medium))
                .lineLimit(2)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Theme.textSecondary)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: Theme.minTouch)
        .background(Theme.surface, in: .capsule)
        .accessibilityLabel("Modo evento: \(evento.nombre), \(evento.asistentes) personas")
    }
}

struct ProposalCard: View {
    let propuesta: Propuesta
    let expanded: Bool
    let busy: Bool
    let onExpand: () -> Void
    let onAnswer: (Bool) -> Void
    let onOpenMeetup: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button(action: onExpand) {
                HStack(spacing: 12) {
                    BlindAvatar()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(propuesta.otro.rol).font(.headline).multilineTextAlignment(.leading)
                        Text(propuesta.otro.subtitulo).font(.subheadline).foregroundStyle(Theme.textSecondary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .allowsHitTesting(!expanded)

            if expanded {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Para ti").sectionLabel()
                    Text(propuesta.porqueParaTi).font(.callout)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Para esta persona").sectionLabel()
                    Text(propuesta.porqueParaElOtro).font(.callout)
                }
                Label {
                    Text("«\(propuesta.pregunta)»").font(.callout)
                } icon: {
                    Image(systemName: "bubble.left").foregroundStyle(Theme.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface2, in: .rect(cornerRadius: 12))

                actions
            }
        }
        .kithCard(highlighted: expanded)
    }

    @ViewBuilder
    private var actions: some View {
        switch propuesta.estado {
        case .pendiente:
            HStack(spacing: 12) {
                Button("Pasar") { onAnswer(false) }
                    .buttonStyle(.kithSecondary)
                    .frame(maxWidth: 120)
                Button {
                    onAnswer(true)
                } label: {
                    if busy { ProgressView().tint(Theme.onAccent) } else { Label("Quiero conocerte", systemImage: "cup.and.saucer") }
                }
                .buttonStyle(.kithPrimary)
            }
            .disabled(busy)
        case .aceptada:
            Label("Esperando a que la otra persona responda", systemImage: "hourglass")
                .font(.callout).foregroundStyle(Theme.textSecondary)
                .frame(minHeight: Theme.minTouch)
        case .match:
            Button("Match: elegid sitio y hora", systemImage: "checkmark.seal", action: onOpenMeetup)
                .buttonStyle(.kithPrimary)
        case .pasada, .caducada:
            EmptyView()
        }
    }
}
