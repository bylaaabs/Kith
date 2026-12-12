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
    /// "Cambiar" sobre la propuesta de Kith: se abre el selector de siempre.
    @State private var cambiando = false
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
        .kithFondo(.propuestas)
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
        if q.estado == .propuesta, q.propuestaPorKith, !cambiando {
            VStack(alignment: .leading, spacing: 10) {
                PasosQuedada(actual: .sitio)
                Text("Ya tenéis plan").font(.kith(.largeTitle).weight(.bold)).padding(.top, 6)
                HStack(spacing: 8) {
                    BlindArt(semilla: q.propuestaId).frame(width: 24, height: 24).clipShape(.circle)
                    Text("Con \(q.otro.rol)").font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                }
            }
            PropuestaKithCard(
                quedada: q, ocupado: busy,
                onAceptar: { Task { await act { try await $0.confirmar(quedada: q.id) } } },
                onCambiar: { withAnimation(.snappy) { cambiando = true } })
            Text("Elegido con vuestra disponibilidad y a mitad de camino. Si aceptáis los dos, queda confirmada.")
                .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
        } else {
            picker(q)
        }
    }

    @ViewBuilder
    private func picker(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            PasosQuedada(actual: .sitio)
            if q.propuestaPorKith, cambiando {
                Button("Volver a la propuesta de Kith", systemImage: "chevron.left") { withAnimation(.snappy) { cambiando = false } }
                    .font(.kith(.subheadline).weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.minTouch)
            }
            Text("¿Dónde os veis?").font(.kith(.largeTitle).weight(.bold)).padding(.top, 6)
            HStack(spacing: 8) {
                BlindArt(semilla: q.propuestaId).frame(width: 24, height: 24).clipShape(.circle)
                Text("Con \(q.otro.rol)").font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
            }
        }

        if q.estado == .propuesta, q.propuestaPorMi != true, !q.propuestaPorKith, let local = q.local {
            VStack(alignment: .leading, spacing: 12) {
                Text("Te propone").sectionLabel()
                LocalCard(local: local, selected: true)
                Label(Formato.cuando(q.hora) ?? Formato.hora(q.hora), systemImage: "clock").font(.kith(.headline))
                Button("Confirmar") { Task { await act { try await $0.confirmar(quedada: q.id) } } }
                    .buttonStyle(.kithPrimary)
                    .disabled(busy)
                Text("O propón otra cosa:").font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
            }
        } else if q.estado == .propuesta, q.propuestaPorMi == true {
            Label("Has propuesto \(q.local?.nombre ?? "un sitio") · \(Formato.cuando(q.hora) ?? Formato.hora(q.hora)). Esperando a que confirme.", systemImage: "hourglass")
                .font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
        }

        Text("Sitio · a mitad de camino").font(.kith(.caption).weight(.semibold)).textCase(.uppercase).foregroundStyle(Theme.textSecondary)
        VStack(spacing: 12) {
            ForEach(q.locales) { local in
                Button { withAnimation(.snappy) { localId = local.id } } label: { LocalCard(local: local, selected: localId == local.id) }
                    .buttonStyle(.plain)
            }
        }
        Text("Hora").font(.kith(.caption).weight(.semibold)).textCase(.uppercase).foregroundStyle(Theme.textSecondary)
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(Self.horas(), id: \.iso) { h in
                Button { withAnimation(.snappy) { hora = h.iso } } label: { HoraChip(iso: h.iso, selected: hora == h.iso) }
                    .buttonStyle(.plain)
            }
        }
        Button {
            guard let localId, let hora else { return }
            Task { await act { try await $0.proponer(quedada: q.id, localId: localId, hora: hora) } }
        } label: {
            if busy { ProgressView().tint(Theme.onAccent) } else { Text(proposeTitle(q)).lineLimit(1).minimumScaleFactor(0.7) }
        }
        .buttonStyle(.kithPrimary)
        .disabled(localId == nil || hora == nil || busy)
        .padding(.top, 4)
    }

    private func proposeTitle(_ q: Quedada) -> String {
        guard let local = q.locales.first(where: { $0.id == localId }), let hora else { return "Proponer sitio y hora" }
        return "Proponer \(local.nombre) · \(Formato.cuando(hora) ?? Formato.hora(hora))"
    }

    // MARK: - Confirmada y en el sitio

    @ViewBuilder
    private func confirmed(_ q: Quedada) -> some View {
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { llegar(q) }, ocupado: busy)
        if Formato.esHoy(q.hora) {
            Text("Cuando estés en el sitio, pulsa «He llegado». Os guiaremos el uno al otro con una flecha.")
                .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
        } else {
            Button { llegar(q) } label: { Label("Ya estoy allí: he llegado", systemImage: "mappin.and.ellipse") }
                .buttonStyle(.kithSecondary)
                .disabled(busy)
        }
    }

    private func llegar(_ q: Quedada) {
        Task {
            encounter.finder.prepare()
            let token = encounter.finder.myTokenBase64
            await act { try await $0.llegado(quedada: q.id, niToken: token) }
            if quedada?.estado == .llegado || quedada?.yoLlegado == true { finding = true }
        }
    }

    @ViewBuilder
    private func arrived(_ q: Quedada) -> some View {
        Pill(text: q.otroLlegado ? "Los dos habéis llegado" : "Esperando a que llegue", systemImage: "location")
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { finding = true })
    }

    @ViewBuilder
    private func connected(_ q: Quedada) -> some View {
        PasosQuedada(actual: .conectados)
        Text("Ya os conocéis").font(.kith(.largeTitle).weight(.bold))
        Text("La encontrarás en Mi red.").font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
        Button("Ir a Mi red") { app.selectedTab = .red }
            .buttonStyle(.kithSecondary)
    }

    // MARK: - Datos

    private func cargar() async {
        guard let q = await app.intentar({ [quedadaId] in try await $0.quedada(id: quedadaId) }) else { return }
        quedada = q
        if app.cambiarQuedada {
            app.cambiarQuedada = false
            cambiando = true
        }
        if q.propuestaPor == "yo" { cambiando = false }
        if localId == nil { localId = q.local?.id ?? q.locales.first?.id }
        if hora == nil { hora = q.hora }
    }

    private func act(_ op: @escaping @Sendable (any KithService) async throws -> Quedada) async {
        busy = true
        defer { busy = false }
        if let q = await app.intentar(sinFallbackDemo: true, op) {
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

/// Local con mini-mapa: nombre, barrio, minutos para los dos y oferta si la hay.
struct LocalCard: View {
    let local: Local
    let selected: Bool

    var body: some View {
        HStack(spacing: 12) {
            MapaLocal(local: local, distancia: 650, conNombre: false)
                .frame(width: 92, height: 92)
                .clipShape(.rect(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(local.nombre).font(.kith(.headline)).lineLimit(1).minimumScaleFactor(0.8)
                    if local.patrocinado { SponsoredTag().fixedSize() }
                }
                Text(local.barrio).font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                Label("\(max(local.minutosA, local.minutosB)) min para los dos", systemImage: "figure.walk")
                    .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                if let oferta = local.oferta {
                    Label(oferta, systemImage: "tag").font(.kith(.footnote).weight(.semibold)).foregroundStyle(Theme.accent)
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.kith(.title2))
                .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
        }
        .padding(10)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(selected ? Theme.accent : Theme.line, lineWidth: selected ? 2 : 1))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Hora en dos líneas: el día arriba, la hora grande abajo.
struct HoraChip: View {
    let iso: String
    let selected: Bool

    var body: some View {
        let fecha = Formato.fecha(iso) ?? .now
        let es = Locale(identifier: "es_ES")
        let cal = Calendar.current
        let dia = cal.isDateInToday(fecha) ? "Hoy" : cal.isDateInTomorrow(fecha) ? "Mañana"
            : fecha.formatted(.dateTime.weekday(.abbreviated).day().locale(es))
        VStack(spacing: 2) {
            Text(dia).font(.kith(.caption).weight(.semibold)).textCase(.uppercase)
                .foregroundStyle(selected ? Theme.onAccent.opacity(0.8) : Theme.textSecondary)
            Text(fecha.formatted(.dateTime.hour().minute().locale(es))).font(.kith(.title3)).monospacedDigit()
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: 60)
        .foregroundStyle(selected ? Theme.onAccent : Theme.textPrimary)
        .background(selected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(selected ? .clear : Theme.line))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
