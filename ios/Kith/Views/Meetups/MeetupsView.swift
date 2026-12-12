import SwiftUI

/// Quedadas: la próxima como una entrada grande, el resto en filas y los encuentros ya hechos abajo.
struct MeetupsView: View {
    @Environment(AppModel.self) private var app
    @State private var quedadas: [Quedada]?
    @State private var anteriores: [Conexion] = []
    @State private var path: [String] = []

    /// En curso, la más inmediata primero: confirmadas por hora y luego las que aún eligen sitio.
    private var enCurso: [Quedada] {
        (quedadas ?? [])
            .filter { [.eligiendo, .propuesta, .confirmada, .llegado].contains($0.estado) }
            .sorted { orden($0) < orden($1) }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Quedadas")
                        .font(.kith(.largeTitle).weight(.bold))
                    DemoBanner()
                    if quedadas == nil {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 80)
                    } else if enCurso.isEmpty && anteriores.isEmpty {
                        vacio
                    } else {
                        if let proxima = enCurso.first {
                            QuedadaHero(quedada: proxima, onAbrir: { path = [proxima.id] })
                                .contentShape(.rect(cornerRadius: 28))
                                .onTapGesture { path = [proxima.id] }
                        }
                        let resto = enCurso.dropFirst()
                        if !resto.isEmpty {
                            seccion("En curso")
                            ForEach(Array(resto)) { q in
                                NavigationLink(value: q.id) { QuedadaFila(quedada: q) }
                                    .buttonStyle(.plain)
                            }
                        }
                        if !anteriores.isEmpty {
                            seccion("Anteriores")
                            ForEach(anteriores) { QuedadaAnterior(conexion: $0) }
                        }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .kithFondo(.red)
            .defaultScrollAnchor(app.pantallaDebug == "quedadas-abajo" ? .bottom : .top)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in MeetupDetailView(quedadaId: id) }
            .refreshable { await cargar() }
            .task { await cargar() }
            .onAppear(perform: abrirPendiente)
            .onChange(of: app.quedadaAbierta) { abrirPendiente() }
            .onChange(of: path) { _, nuevo in if nuevo.isEmpty { Task { await cargar() } } }
        }
    }

    private func seccion(_ titulo: String) -> some View {
        Text(titulo)
            .font(.kith(.caption).weight(.semibold)).textCase(.uppercase)
            .foregroundStyle(Theme.textSecondary)
            .padding(.top, 6)
    }

    private var vacio: some View {
        VStack(spacing: 18) {
            ZStack {
                ForEach(0..<2) { i in
                    BlindArt(semilla: "vacio-\(i)")
                        .frame(width: 92, height: 92)
                        .clipShape(.circle)
                        .overlay(Circle().strokeBorder(Theme.background, lineWidth: 4))
                        .offset(x: i == 0 ? -34 : 34)
                }
                Image(systemName: "cup.and.saucer.fill")
                    .font(.kith(.title2).weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 52, height: 52)
                    .background(Theme.accent, in: .circle)
                    .overlay(Circle().strokeBorder(Theme.background, lineWidth: 4))
            }
            .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text("Aún no tienes quedadas").font(.kith(.title3).weight(.bold))
                Text("Cuando os elijáis los dos, aparece aquí.")
                    .font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            Button("Ver la tirada de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(.kithSecondary)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 70)
    }

    private func orden(_ q: Quedada) -> Double {
        let fecha = Formato.fecha(q.hora)?.timeIntervalSince1970 ?? .greatestFiniteMagnitude / 4
        switch q.estado {
        case .llegado: return -1
        case .confirmada: return fecha
        default: return .greatestFiniteMagnitude / 2 + (fecha == .greatestFiniteMagnitude / 4 ? 1 : 0)
        }
    }

    private func cargar() async {
        async let q = app.intentar { try await $0.quedadas() }
        async let r = app.intentar { try await $0.red() }
        if let q = await q { quedadas = q }
        if let r = await r { anteriores = r.filter { $0.origen == .quedada } }
    }

    private func abrirPendiente() {
        guard let id = app.quedadaAbierta else { return }
        app.quedadaAbierta = nil
        path = [id]
    }
}
