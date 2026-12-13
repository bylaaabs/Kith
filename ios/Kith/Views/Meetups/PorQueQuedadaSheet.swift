import SwiftUI

/// Id de la propuesta detrás de una quedada, para abrir su hoja (un String no es Identifiable).
struct PorQueRef: Identifiable, Hashable {
    let id: String
}

/// "Por qué os merece la pena" desde la quedada: carga la propuesta anonimizada y enseña la misma hoja que al principio.
struct PorQueQuedadaSheet: View {
    let propuestaId: String
    @Environment(AppModel.self) private var app
    @State private var propuesta: Propuesta?
    @State private var fallo = false

    var body: some View {
        Group {
            if let propuesta {
                PorQueSheet(propuesta: propuesta, demo: app.usuario?.demo == true)
            } else if fallo {
                VStack(spacing: 12) {
                    Text("No hemos podido cargarlo").font(.kithTexto(16, .semibold)).foregroundStyle(Theme.noche)
                    Button("Reintentar") { fallo = false }
                        .font(.kith(.subheadline, .semibold))
                        .foregroundStyle(Theme.azul700)
                        .frame(minHeight: Theme.minTouch)
                        .buttonStyle(.softPlain)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task(id: fallo) {
            guard propuesta == nil, !fallo else { return }
            if let p = await app.intentar({ [propuestaId] in try await $0.propuesta(id: propuestaId) }) {
                propuesta = p
            } else {
                fallo = true
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
