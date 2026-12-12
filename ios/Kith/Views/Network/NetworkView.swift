import SwiftUI

/// Mi red: solo gente vista en persona. El tap es la única forma de añadir a alguien.
struct NetworkView: View {
    @Environment(AppModel.self) private var app
    @State private var conexiones: [Conexion]?
    @State private var meeting = false
    @State private var rating: Conexion?
    @State private var encounter = Encounter()

    var body: some View {
        NavigationStack {
            List {
                DemoBanner().listRowBackground(Color.clear).listRowInsets(.init())
                Section {
                    Button {
                        meeting = true
                    } label: {
                        Label("He conocido a alguien", systemImage: "iphone.radiowaves.left.and.right")
                            .font(.kith(.headline))
                            .frame(minHeight: Theme.minTouch)
                    }
                    .listRowBackground(Theme.surface)
                } footer: {
                    Text("Juntad los iPhone para conectar. No hay otra forma: solo entra quien has visto en persona.")
                }

                if let conexiones {
                    if conexiones.isEmpty {
                        EmptyStateView(title: "Tu red está vacía", systemImage: "person.2",
                                       message: "Cuando os juntéis en persona y hagáis tap, aparecerá aquí.")
                            .listRowBackground(Color.clear)
                    } else {
                        Section("\(conexiones.count) personas") {
                            ForEach(conexiones) { c in
                                ConnectionRow(conexion: c) { rating = c }
                                    .listRowBackground(Theme.surface)
                            }
                        }
                    }
                } else {
                    ProgressView().frame(maxWidth: .infinity).listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .kithFondo(.red)
            .scrollContentBackground(.hidden)
            .navigationTitle("Mi red")
            .refreshable { await cargar() }
            .task { await cargar() }
            .fullScreenCover(isPresented: $meeting, onDismiss: { Task { await cargar() } }) {
                EncounterFlowView(mode: .encuentro, encounter: encounter)
            }
            .sheet(item: $rating, onDismiss: { Task { await cargar() } }) { c in
                RatingView(conexion: c) { rating = nil }
                    .presentationDetents([.medium])
                    .presentationBackground(Theme.background)
            }
        }
    }

    private func cargar() async {
        if let c = await app.intentar({ try await $0.red() }) { conexiones = c }
    }
}

private struct ConnectionRow: View {
    let conexion: Conexion
    let onRate: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl)
            VStack(alignment: .leading, spacing: 2) {
                Text(conexion.otra.nombre).font(.kith(.headline))
                Text([conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary)
                Label("\(conexion.donde) · \(Formato.dia(conexion.cuando))", systemImage: origenIcon)
                    .font(.kith(.caption)).foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 0)
            if conexion.servido == nil {
                Button("Valorar", action: onRate)
                    .font(.kith(.footnote).weight(.semibold))
                    .buttonStyle(.bordered)
                    .frame(minHeight: Theme.minTouch)
            } else if conexion.servido == true {
                Image(systemName: "hand.thumbsup.fill").foregroundStyle(Theme.accent)
                    .accessibilityLabel("Os sirvió")
            }
        }
        .padding(.vertical, 4)
    }

    private var origenIcon: String {
        switch conexion.origen {
        case .quedada: "cup.and.saucer"
        case .evento: "person.3"
        case .encuentro: "hand.wave"
        }
    }
}
