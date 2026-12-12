import SwiftUI

/// 04 Match: sitio y hora, y el estado de la quedada hasta el encuentro.
struct MeetupDetailView: View {
    @Environment(AppModel.self) private var app
    let quedadaId: String

    @State private var quedada: Quedada?
    @State private var localId: String?
    @State private var hora: String?
    @State private var busy = false
    @State private var finding = false
    @State private var encounter = Encounter()

    var body: some View {
        ScrollView {
            if let q = quedada {
                VStack(alignment: .leading, spacing: 20) {
                    switch q.estado {
                    case .eligiendo, .propuesta: chooser(q)
                    case .confirmada: confirmed(q)
                    case .llegado: arrived(q)
                    case .conectados: connected(q)
                    case .cancelada:
                        EmptyStateView(title: "Quedada cancelada", systemImage: "xmark.circle", message: "No pasa nada: la semana que viene habrá más.")
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
            } else {
                ProgressView().padding(.top, 80)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task { await cargar() }
        .fullScreenCover(isPresented: $finding, onDismiss: { Task { await cargar() } }) {
            if let q = quedada {
                EncounterFlowView(mode: .quedada(q), encounter: encounter)
            }
        }
    }

    // MARK: - Elegir sitio y hora

    @ViewBuilder
    private func chooser(_ q: Quedada) -> some View {
        Pill(text: "Match: os habéis elegido los dos", systemImage: "checkmark.seal")
        Text("¿Dónde os veis?").font(.largeTitle.weight(.bold))
        Text("Locales a mitad de camino entre los dos. Elige uno y una hora.")
            .font(.callout).foregroundStyle(Theme.textSecondary)

        if q.estado == .propuesta, q.propuestaPorMi != true, let local = q.local {
            VStack(alignment: .leading, spacing: 12) {
                Text("Te propone").sectionLabel()
                LocalRow(local: local, selected: true)
                Text(Formato.hora(q.hora)).font(.headline)
                Button("Confirmar") { Task { await act { try await $0.confirmar(quedada: q.id) } } }
                    .buttonStyle(.kithPrimary)
                    .disabled(busy)
                Text("O propón otra cosa:").font(.footnote).foregroundStyle(Theme.textSecondary)
            }
        } else if q.estado == .propuesta, q.propuestaPorMi == true {
            Label("Has propuesto \(q.local?.nombre ?? "un sitio") · \(Formato.hora(q.hora)). Esperando a que confirme.", systemImage: "hourglass")
                .font(.callout).foregroundStyle(Theme.textSecondary)
        }

        VStack(spacing: 10) {
            ForEach(q.locales) { local in
                Button { localId = local.id } label: { LocalRow(local: local, selected: localId == local.id) }
                    .buttonStyle(.plain)
            }
        }
        Text("Hora").font(.subheadline).foregroundStyle(Theme.textSecondary)
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.horas(), id: \.iso) { h in
                    Button { hora = h.iso } label: { Chip(text: h.label, selected: hora == h.iso) }
                        .buttonStyle(.plain)
                }
            }
        }
        Button {
            guard let localId, let hora else { return }
            Task { await act { try await $0.proponer(quedada: q.id, localId: localId, hora: hora) } }
        } label: {
            if busy { ProgressView().tint(Theme.onAccent) } else { Text(proposeTitle(q)).lineLimit(1).minimumScaleFactor(0.8) }
        }
        .buttonStyle(.kithPrimary)
        .disabled(localId == nil || hora == nil || busy)
    }

    private func proposeTitle(_ q: Quedada) -> String {
        guard let local = q.locales.first(where: { $0.id == localId }), let hora else { return "Proponer sitio y hora" }
        return "Proponer \(local.nombre) · \(Formato.hora(hora))"
    }

    // MARK: - Confirmada

    @ViewBuilder
    private func confirmed(_ q: Quedada) -> some View {
        Pill(text: "Confirmada", systemImage: "checkmark")
        Text(q.local?.nombre ?? "Quedada").font(.largeTitle.weight(.bold))
        Text([q.local?.barrio, Formato.hora(q.hora)].compactMap { $0 }.joined(separator: " · "))
            .font(.title3).foregroundStyle(Theme.textSecondary)
        otherCard(q)
        Text("Cuando estés en el sitio, pulsa «He llegado». Os guiaremos el uno al otro con una flecha.")
            .font(.callout).foregroundStyle(Theme.textSecondary)
        Button {
            Task {
                encounter.finder.prepare()
                let token = encounter.finder.myTokenBase64
                await act { try await $0.llegado(quedada: q.id, niToken: token) }
                if quedada?.estado == .llegado || quedada?.yoLlegado == true { finding = true }
            }
        } label: {
            if busy { ProgressView().tint(Theme.onAccent) } else { Label("He llegado", systemImage: "mappin.and.ellipse") }
        }
        .buttonStyle(.kithPrimary)
        .disabled(busy)
    }

    // MARK: - Llegado

    @ViewBuilder
    private func arrived(_ q: Quedada) -> some View {
        Pill(text: q.otroLlegado ? "Los dos habéis llegado" : "Esperando a que llegue", systemImage: "location")
        Text(q.local?.nombre ?? "En el sitio").font(.largeTitle.weight(.bold))
        otherCard(q)
        Button("Buscar", systemImage: "location.north.line") { finding = true }
            .buttonStyle(.kithPrimary)
    }

    @ViewBuilder
    private func connected(_ q: Quedada) -> some View {
        Pill(text: "Conexión hecha", systemImage: "person.2")
        Text("Ya os conocéis").font(.largeTitle.weight(.bold))
        Text("La encontrarás en Mi red.").font(.callout).foregroundStyle(Theme.textSecondary)
        Button("Ir a Mi red") { app.selectedTab = .red }
            .buttonStyle(.kithSecondary)
    }

    private func otherCard(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                BlindAvatar()
                VStack(alignment: .leading, spacing: 2) {
                    Text(q.otro.rol).font(.headline)
                    Text(q.otro.subtitulo).font(.subheadline).foregroundStyle(Theme.textSecondary)
                }
            }
            Text("Empieza por aquí").sectionLabel()
            Text("«\(q.pregunta)»").font(.callout)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCard()
    }

    // MARK: - Datos

    private func cargar() async {
        guard let q = await app.intentar({ [quedadaId] in try await $0.quedada(id: quedadaId) }) else { return }
        quedada = q
        if localId == nil { localId = q.local?.id ?? q.locales.first?.id }
        if hora == nil { hora = q.hora }
    }

    private func act(_ op: @escaping @Sendable (any KithService) async throws -> Quedada) async {
        busy = true
        defer { busy = false }
        if let q = await app.intentar(op) {
            withAnimation(.snappy) { quedada = q }
        }
    }

    static func horas(now: Date = .now) -> [(label: String, iso: String)] {
        let cal = Calendar.current
        let iso = ISO8601DateFormatter()
        func at(_ dayOffset: Int, _ h: Int, _ m: Int) -> Date? {
            guard let day = cal.date(byAdding: .day, value: dayOffset, to: now) else { return nil }
            return cal.date(bySettingHour: h, minute: m, second: 0, of: day)
        }
        let candidates = [at(0, 18, 30), at(1, 9, 0), at(1, 13, 30), at(2, 9, 0), at(2, 18, 30)]
        return candidates.compactMap { $0 }.filter { $0 > now }.prefix(4).map { d in
            (Formato.hora(iso.string(from: d)), iso.string(from: d))
        }
    }
}

struct LocalRow: View {
    let local: Local
    let selected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let s = local.fotoUrl, let url = URL(string: s) {
                    AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { Theme.surface2 }
                } else {
                    Image(systemName: "cup.and.saucer.fill")
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surface2)
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(.rect(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(local.nombre).font(.headline)
                    if local.patrocinado { SponsoredTag() }
                }
                Text("\(local.barrio) · \(max(local.minutosA, local.minutosB)) min de los dos")
                    .font(.subheadline).foregroundStyle(Theme.textSecondary)
                if let oferta = local.oferta {
                    Text(oferta).font(.subheadline).foregroundStyle(Theme.accent)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
        }
        .padding(12)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(selected ? Theme.accent : Theme.line))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
