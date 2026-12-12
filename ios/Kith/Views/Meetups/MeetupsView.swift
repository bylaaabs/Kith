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
                        .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                    if quedadas == nil {
                        CargandoSobre(texto: "Buscando tus quedadas", tinta: Theme.textPrimary).frame(maxWidth: .infinity).padding(.top, 60)
                    } else if enCurso.isEmpty && anteriores.isEmpty {
                        vacio
                    } else {
                        if let proxima = enCurso.first {
                            QuedadaHero(quedada: proxima, onAbrir: { path = [proxima.id] })
                                .contentShape(.rect)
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
            .font(.kithTexto(14, .medium))
            .foregroundStyle(Theme.textSecondary)
            .padding(.top, 6)
    }

    private var vacio: some View {
        VStack(spacing: 18) {
            DosTazas(size: 88)
            VStack(spacing: 6) {
                Text("Aún no tienes quedadas").font(.kithDisplay(22, .bold, relativeTo: .title3))
                Text("Cuando os elijáis los dos, aparece aquí.")
                    .font(.kithTexto(16)).foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            Button("Ver la tirada de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(.kithSecondary)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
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
        if let q = await q {
            quedadas = q
            await Recordatorios.shared.sincronizar(q)
        }
        if let r = await r { anteriores = r.filter { $0.origen == .quedada } }
        #if DEBUG
        if ["quedada", "cambiar", "buscar", "juntos"].contains(DebugNav.abrir ?? ""), path.isEmpty, let q = enCurso.first { path = [q.id] }
        #endif
    }

    private func abrirPendiente() {
        guard let id = app.quedadaAbierta else { return }
        app.quedadaAbierta = nil
        path = [id]
    }
}
