import SwiftUI

/// Yo › Demo: «Simular el encuentro» y, con él activado, un botón para abrir el encuentro simulado al momento
/// (flecha lejos, la mesa, alejarse y volver, juntar los iPhone) sin necesitar quedada ni el otro iPhone.
/// En DEBUG, `-kithSimularEncuentro abrir` lo abre solo (capturas).
struct SimularEncuentroAjuste: View {
    @Environment(AppModel.self) private var app
    @State private var abierto = false
    @State private var encounter = Encounter()

    var body: some View {
        @Bindable var app = app
        Toggle("Rellenar con ejemplos", isOn: $app.rellenarDemo)
            .sensoryFeedback(Haptics.elegir, trigger: app.rellenarDemo)
            .accessibilityHint("Completa el grafo de Kith con kith de ejemplo")
        Toggle("Simular el encuentro", isOn: $app.simularEncuentro)
            .sensoryFeedback(Haptics.elegir, trigger: app.simularEncuentro)
        if app.simularEncuentro {
            Button { abierto = true } label: {
                Label("Probar el encuentro simulado", systemImage: "location.north.line")
            }
            .fullScreenCover(isPresented: $abierto) {
                EncounterFlowView(mode: .encuentro, encounter: encounter)
            }
            #if DEBUG
            .task {
                guard UserDefaults.standard.string(forKey: "kithSimularEncuentro") == "abrir" else { return }
                try? await Task.sleep(for: .seconds(1))
                abierto = true
            }
            #endif
        }
    }
}
