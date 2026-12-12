import SwiftUI

/// Pantalla de presentaciones de tu red: pensada como hoja o fila dentro de Mi red (sin pestaña nueva).
/// Recibe todo ya resuelto; quien la integre pasa los datos reales y reacciona a `accion`.
struct PresentacionesView: View {
    enum Carga {
        case cargando
        case error
        case datos([PresentacionVista])
    }

    let carga: Carga
    var reintentar: () -> Void = {}
    var accion: (PresentacionVista.ID, PresentacionAccion) -> Void = { _, _ in }

    @State private var intento = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Presentaciones")
                    .font(Red.titularPantalla)
                    .foregroundStyle(Red.texto)
                    .accessibilityAddTraits(.isHeader)
                contenido
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 24)
        }
        .background(Red.fondo.ignoresSafeArea())
        .scrollBounceBehavior(.basedOnSize)
    }

    @ViewBuilder private var contenido: some View {
        switch carga {
        case .cargando:
            VStack(spacing: 16) {
                PuntosEnEspera()
                Text("Preparando tu café").font(Red.secundario).foregroundStyle(Red.textoSecundario)
            }
            .frame(maxWidth: .infinity, minHeight: 240)
            .accessibilityElement(children: .combine)
        case .error:
            VStack(spacing: 16) {
                Text("No hemos podido cargar. Comprueba la conexión y prueba otra vez.")
                    .font(Red.cuerpo)
                    .foregroundStyle(Red.textoSecundario)
                    .multilineTextAlignment(.center)
                Button("Probar otra vez") { intento += 1; reintentar() }
                    .buttonStyle(.kithPrimary)
            }
            .frame(maxWidth: .infinity, minHeight: 240)
            .sensoryFeedback(.selection, trigger: intento)
        case .datos(let todas):
            let visibles = todas.filter(\.seMuestraEnLista)
            if visibles.isEmpty {
                EmptyStateView(
                    title: "Nada por ahora",
                    systemImage: "person.2",
                    message: "Esta semana no hay nadie que encaje. Te escribimos cuando lo haya."
                )
                .frame(minHeight: 280)
            } else {
                ForEach(Array(visibles.enumerated()), id: \.element.id) { indice, vista in
                    PresentacionCard(vista: vista) { accion(vista.id, $0) }
                        .aparicion(indice)
                }
                Text("Eso es todo esta semana")
                    .font(Red.secundario)
                    .foregroundStyle(Red.textoTerciario)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
