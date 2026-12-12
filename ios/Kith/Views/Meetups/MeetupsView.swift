import SwiftUI

/// Lista de quedadas.
struct MeetupsView: View {
    @Environment(AppModel.self) private var app
    @State private var quedadas: [Quedada]?
    @State private var path: [String] = []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                DemoBanner().listRowBackground(Color.clear).listRowInsets(.init())
                if let quedadas {
                    if quedadas.isEmpty {
                        EmptyStateView(title: "Sin quedadas", systemImage: "calendar",
                                       message: "Cuando aceptéis los dos una propuesta, aquí elegiréis sitio y hora.")
                            .listRowBackground(Color.clear)
                    }
                    ForEach(quedadas) { q in
                        NavigationLink(value: q.id) { MeetupRow(quedada: q) }
                            .listRowBackground(Theme.surface)
                    }
                } else {
                    ProgressView().frame(maxWidth: .infinity).listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Quedadas")
            .navigationDestination(for: String.self) { id in MeetupDetailView(quedadaId: id) }
            .refreshable { await cargar() }
            .task { await cargar() }
            .onAppear(perform: abrirPendiente)
            .onChange(of: app.quedadaAbierta) { abrirPendiente() }
        }
    }

    private func cargar() async {
        if let q = await app.intentar({ try await $0.quedadas() }) { quedadas = q }
    }

    private func abrirPendiente() {
        guard let id = app.quedadaAbierta else { return }
        app.quedadaAbierta = nil
        path = [id]
    }
}

private struct MeetupRow: View {
    let quedada: Quedada

    var body: some View {
        HStack(spacing: 12) {
            BlindAvatar()
            VStack(alignment: .leading, spacing: 2) {
                Text(quedada.otro.rol).font(.headline)
                Text(detalle).font(.subheadline).foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(.vertical, 6)
    }

    private var detalle: String {
        switch quedada.estado {
        case .eligiendo: "Elegid sitio y hora"
        case .propuesta: quedada.propuestaPorMi == true ? "Esperando confirmación" : "Te han propuesto sitio y hora"
        case .confirmada: [quedada.local?.nombre, Formato.hora(quedada.hora)].compactMap { $0 }.joined(separator: " · ")
        case .llegado: "En el sitio: buscaos"
        case .conectados: "Ya os conocéis"
        case .cancelada: "Cancelada"
        }
    }
}
