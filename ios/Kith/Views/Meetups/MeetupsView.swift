import SwiftUI

/// Quedadas: la próxima como una entrada grande, el resto en filas y los encuentros ya hechos abajo.
struct MeetupsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var quedadas: [Quedada]?
    @State private var anteriores: [Conexion] = []
    @State private var path: [String] = []
    /// No llegaron las quedadas: se enseña "Reintentar" en vez de un esqueleto eterno.
    @State private var fallo = false
    @State private var juntas = false

    /// En curso, la más inmediata primero: confirmadas por hora y luego las que aún eligen sitio.
    private var enCurso: [Quedada] {
        (quedadas ?? [])
            .filter { [.eligiendo, .propuesta, .confirmada, .llegado].contains($0.estado) }
            .sorted { orden($0) < orden($1) }
    }

    /// Una línea de estado bajo el título: lo próximo, cuántas hay en marcha o cuántos cafés llevas.
    private var subtitulo: String? {
        guard let p = enCurso.first else { return anteriores.isEmpty ? nil : cafesHechos }
        if p.estado == .confirmada || p.estado == .llegado {
            if Formato.esHoy(p.hora) { return "Hoy, café a las \(Formato.hora(p.hora))" }
            if let f = Formato.cuentaAtras(p.hora) { return "Tu próximo café, \(f)" }
        }
        return enCurso.count == 1 ? "1 en marcha" : "\(enCurso.count) en marcha"
    }

    private var cafesHechos: String {
        anteriores.count == 1 ? "1 café hecho" : "\(anteriores.count) cafés hechos"
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    cabecera
                    if fallo && (quedadas ?? []).isEmpty {
                        FalloQuedadas { Task { await cargar() } }
                            .padding(.top, 20)
                    } else if quedadas == nil {
                        TicketFantasma().padding(.top, 8)
                    } else if enCurso.isEmpty && anteriores.isEmpty {
                        vacio
                    } else {
                        if let proxima = enCurso.first {
                            QuedadaHero(quedada: proxima, onAbrir: { path = [proxima.id] })
                                .id(proxima.id)
                                .entradaKith()
                        }
                        let resto = Array(enCurso.dropFirst())
                        if !resto.isEmpty {
                            seccion("En marcha")
                            ForEach(Array(resto.enumerated()), id: \.element.id) { i, q in
                                NavigationLink(value: q.id) { QuedadaFila(quedada: q) }
                                    .buttonStyle(.softPlain)
                                    .entradaKith(Double(i) * 0.06)
                            }
                        }
                        if !anteriores.isEmpty {
                            seccion("Cafés hechos · \(anteriores.count)")
                            ForEach(Array(anteriores.enumerated()), id: \.element.id) { i, c in
                                QuedadaAnterior(conexion: c)
                                    .entradaKith(Double(i + resto.count) * 0.06)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollContentBackground(.hidden)
            .foregroundStyle(Theme.textPrimary)
            .tint(.white)
            .kithFondo(.faro)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in MeetupDetailView(quedadaId: id) }
            .refreshable { await cargar() }
            .task { await cargar() }
            .onAppear(perform: abrirPendiente)
            .onChange(of: app.quedadaAbierta) { abrirPendiente() }
            .onChange(of: path) { _, nuevo in if nuevo.isEmpty { Task { await cargar() } } }
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Quedadas")
                .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                .accessibilityAddTraits(.isHeader)
            if let subtitulo {
                Text(subtitulo)
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.textPrimary.opacity(0.88))
                    .contentTransition(.numericText())
                    .transition(.opacity)
            }
        }
        .animation(Movimiento.cambio, value: subtitulo)
    }

    private func seccion(_ titulo: String) -> some View {
        Text(titulo)
            .font(.kithTexto(15, .bold))
            .foregroundStyle(Theme.textPrimary)
            .contentTransition(.numericText())
            .padding(.top, 10)
            .accessibilityAddTraits(.isHeader)
    }

    private var vacio: some View {
        VStack(spacing: 18) {
            DosTazas(size: 88, juntas: juntas || reduceMotion)
            VStack(spacing: 8) {
                Text("Aún no hay café a la vista")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .multilineTextAlignment(.center)
                Text("Cuando os elijáis los dos, aparece aquí con sitio y hora.")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.textPrimary.opacity(0.88))
                    .multilineTextAlignment(.center)
            }
            Button("Ver tu tirada de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
        .entradaKith(0.1)
        .onAppear {
            guard !reduceMotion, !juntas else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(250))
                withAnimation(.spring(duration: 0.6, bounce: 0.4)) { juntas = true }
            }
        }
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
        async let r = app.intentar(silencioso: true) { try await $0.red() }
        if let q = await q {
            if quedadas == nil {
                quedadas = q
            } else {
                // Al volver del detalle, la que se confirmó sube al ticket con un reordenado suave.
                withAnimation(Movimiento.cambio) { quedadas = q }
            }
            fallo = false
            await Recordatorios.shared.sincronizar(q)
        } else if quedadas == nil {
            quedadas = []
            fallo = true
        }
        if let r = await r { anteriores = r.filter { $0.origen == .quedada } }
        #if DEBUG
        if ["quedada", "cambiar", "buscar", "juntos", "ruta"].contains(DebugNav.abrir ?? ""), path.isEmpty, let q = enCurso.first { path = [q.id] }
        #endif
    }

    private func abrirPendiente() {
        guard let id = app.quedadaAbierta else { return }
        app.quedadaAbierta = nil
        path = [id]
    }
}
