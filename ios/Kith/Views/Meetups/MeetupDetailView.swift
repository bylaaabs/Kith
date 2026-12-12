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

    /// El selector de sitio y hora está a la vista (no la propuesta de Kith ni los estados posteriores).
    private var mostrandoSelector: Bool {
        guard let q = quedada, q.estado == .eligiendo || q.estado == .propuesta else { return false }
        return !(q.estado == .propuesta && q.propuestaPorKith && !cambiando)
    }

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
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Quedada cancelada").font(.kithDisplay(24, .heavy, relativeTo: .title2))
                            Text("No pasa nada: la semana que viene habrá más.")
                                .font(.kithTexto(16)).foregroundStyle(Theme.textSecondary)
                        }
                        .padding(.top, 40)
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 24)
            } else {
                CargandoSobre(texto: "Abriendo la quedada", tinta: Theme.textPrimary).padding(.top, 80).frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(mostrandoSelector ? .hidden : .automatic, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if mostrandoSelector, let q = quedada { botonProponer(q) }
        }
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
                Text("Ya tenéis plan").font(.kithDisplay(34, .heavy, relativeTo: .largeTitle)).padding(.top, 6)
                Text("Con \(q.otro.rol)").font(.kithTexto(16)).foregroundStyle(Theme.textSecondary).lineLimit(1)
            }
            PropuestaKithCard(
                quedada: q, ocupado: busy,
                onAceptar: { Task { await act { try await $0.confirmar(quedada: q.id) } } },
                onCambiar: { withAnimation(.snappy) { cambiando = true } })
            Text("Elegido con vuestra disponibilidad y a mitad de camino. Si aceptáis los dos, queda confirmada.")
                .font(.kithTexto(14)).foregroundStyle(Theme.textSecondary)
        } else {
            picker(q)
        }
    }

    @ViewBuilder
    private func picker(_ q: Quedada) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if q.propuestaPorKith, cambiando {
                Button("Volver a la propuesta de Kith", systemImage: "chevron.left") { withAnimation(.snappy) { cambiando = false } }
                    .font(.kith(.subheadline, .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.minTouch)
            }
            Text("¿Dónde os veis?").font(.kithDisplay(34, .heavy, relativeTo: .largeTitle)).padding(.top, 6)
            Text("Con \(q.otro.rol)").font(.kithTexto(16)).foregroundStyle(Theme.textSecondary).lineLimit(1)
        }

        if q.estado == .propuesta, q.propuestaPorMi != true, !q.propuestaPorKith, let local = q.local {
            VStack(alignment: .leading, spacing: 12) {
                Text("Te propone").font(.kithTexto(14, .medium)).foregroundStyle(Theme.textSecondary)
                LocalCard(local: local, selected: true)
                Text(Formato.cuando(q.hora) ?? Formato.hora(q.hora)).font(.kithDato(20, .medium))
                Button("Confirmar") { Task { await act { try await $0.confirmar(quedada: q.id) } } }
                    .buttonStyle(.kithPrimary)
                    .disabled(busy)
                Text("O propón otra cosa:").font(.kithTexto(14)).foregroundStyle(Theme.textSecondary)
            }
        } else if q.estado == .propuesta, q.propuestaPorMi == true {
            Text("Has propuesto \(q.local?.nombre ?? "un sitio") · \(Formato.cuando(q.hora) ?? Formato.hora(q.hora)). Esperando a que confirme.")
                .font(.kithTexto(16)).foregroundStyle(Theme.textSecondary)
        }

        MapaLocales(locales: q.locales, elegido: localId)
            .frame(height: 180)
            .clipShape(.rect(cornerRadius: Theme.cardRadius))
        Text("Sitio, a mitad de camino").font(.kithTexto(14, .medium)).foregroundStyle(Theme.textSecondary)
        VStack(spacing: 10) {
            ForEach(q.locales) { local in
                Button { withAnimation(.snappy) { localId = local.id } } label: { LocalCard(local: local, selected: localId == local.id) }
                    .buttonStyle(.plain)
            }
        }
        Text("Hora").font(.kithTexto(14, .medium)).foregroundStyle(Theme.textSecondary)
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(Self.horas(), id: \.iso) { h in
                Button { withAnimation(.snappy) { hora = h.iso } } label: { HoraChip(iso: h.iso, selected: hora == h.iso) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// "Proponer" fijo abajo: no se tapa con la barra de pestañas (oculta en esta pantalla).
    private func botonProponer(_ q: Quedada) -> some View {
        Button {
            guard let localId, let hora else { return }
            Task { await act { try await $0.proponer(quedada: q.id, localId: localId, hora: hora) } }
        } label: {
            if busy { ProgressView().tint(Theme.onAccent) } else { Text(proposeTitle(q)).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 16) }
        }
        .buttonStyle(.kithPrimary)
        .disabled(localId == nil || hora == nil || busy)
        .accessibilityIdentifier("proponer")
        .padding(.horizontal, Theme.margin)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Color(.systemBackground))
    }

    private func proposeTitle(_ q: Quedada) -> String {
        guard q.locales.contains(where: { $0.id == localId }), let hora else { return "Proponer sitio y hora" }
        return "Proponer · \(Formato.cuando(hora) ?? Formato.hora(hora))"
    }

    // MARK: - Confirmada y en el sitio

    @ViewBuilder
    private func confirmed(_ q: Quedada) -> some View {
        Text("Cita para dos").font(.kithDisplay(34, .heavy, relativeTo: .largeTitle)).padding(.top, 6)
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { llegar(q) }, ocupado: busy)
        if Formato.esHoy(q.hora) {
            Text("Cuando estés en el sitio, pulsa «He llegado». Os guiaremos el uno al otro.")
                .font(.kithTexto(14)).foregroundStyle(Theme.textSecondary)
        } else {
            Button { llegar(q) } label: { Label("He llegado", systemImage: "mappin.and.ellipse") }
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
        Text(q.otroLlegado ? "Los dos habéis llegado" : "Esperando a que llegue")
            .font(.kithDisplay(24, .heavy, relativeTo: .title2)).padding(.top, 6)
        QuedadaHero(quedada: q, mostrarPregunta: true, onAbrir: {}, onLlegado: { finding = true })
    }

    @ViewBuilder
    private func connected(_ q: Quedada) -> some View {
        Text("Ya sois kith").font(.kithDisplay(34, .heavy, relativeTo: .largeTitle)).padding(.top, 6)
        Text("Está en tus kith.").font(.kithTexto(16)).foregroundStyle(Theme.textSecondary)
        Button("Ir a tus kith") { app.selectedTab = .red }
            .buttonStyle(.kithSecondary)
    }

    // MARK: - Datos

    private func cargar() async {
        guard let q = await app.intentar({ [quedadaId] in try await $0.quedada(id: quedadaId) }) else { return }
        quedada = q
        await Recordatorios.shared.sincronizar(q)
        if app.cambiarQuedada {
            app.cambiarQuedada = false
            cambiando = true
        }
        if q.propuestaPor == "yo" { cambiando = false }
        if localId == nil { localId = q.local?.id ?? q.locales.first?.id }
        if hora == nil { hora = q.hora }
        #if DEBUG
        if DebugNav.abrir == "cambiar" { cambiando = true }
        if ["buscar", "juntos"].contains(DebugNav.abrir ?? "") {
            var actual = q
            if q.estado == .propuesta, q.propuestaPorKith, let c = await app.intentar({ try await $0.confirmar(quedada: q.id) }) { actual = c; quedada = c }
            if actual.estado == .confirmada || actual.estado == .llegado { llegar(actual) }
        }
        #endif
    }

    private func act(_ op: @escaping @Sendable (any KithService) async throws -> Quedada) async {
        busy = true
        defer { busy = false }
        if let q = await app.intentar(op) {
            withAnimation(.snappy) { quedada = q }
            await Recordatorios.shared.sincronizar(q)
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

/// Sitio: nombre, barrio y minutos para los dos. El elegido va en azul con tinta noche.
struct LocalCard: View {
    let local: Local
    let selected: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(local.nombre)
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .lineLimit(1).minimumScaleFactor(0.8)
                Text(local.barrio)
                    .font(.kithTexto(14))
                    .foregroundStyle(selected ? Theme.noche : Theme.textSecondary)
                    .lineLimit(1)
                Text("\(max(local.minutosA, local.minutosB)) min para los dos")
                    .font(.kithDato(13, .medium, relativeTo: .footnote))
                    .foregroundStyle(selected ? Theme.noche : Theme.cielo)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.kith(.title2))
                .foregroundStyle(selected ? Theme.noche : Theme.textSecondary)
        }
        .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
        .padding(16)
        .background(selected ? Theme.azul : Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Hora en dos líneas: el día arriba, la hora en Martian Mono abajo.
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
            Text(dia).font(.kithTexto(14, .medium))
                .foregroundStyle(selected ? Theme.noche : Theme.textSecondary)
            Text(fecha.formatted(.dateTime.hour().minute().locale(es))).font(.kithDato(20, .medium)).monospacedDigit()
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: 60)
        .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
        .background(selected ? Theme.azul : Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius))
        .scaleEffect(selected ? 1.04 : 1)
        .animation(.spring(duration: 0.3, bounce: 0.4), value: selected)
        .sensoryFeedback(.selection, trigger: selected) { _, ahora in ahora }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
