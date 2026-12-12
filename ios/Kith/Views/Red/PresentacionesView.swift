import SwiftUI

/// Pantalla de presentaciones de tu red: pensada como hoja o fila dentro de Mi red (sin pestaña nueva).
/// La lista enseña filas compactas; al tocar una se abre la ficha en una hoja con el botón principal fijo abajo.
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
    @State private var abierta: PresentacionVista.ID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Presentaciones")
                    .font(Red.titularPantalla)
                    .foregroundStyle(Red.texto)
                    .accessibilityAddTraits(.isHeader)
                contenido
            }
            .padding(.horizontal, Red.margin)
            .padding(.vertical, 24)
        }
        .entradaKith(0.12)
        .kithFondo(.red)
        .scrollBounceBehavior(.basedOnSize)
        .sheet(item: Binding(get: { vistaAbierta }, set: { abierta = $0?.id })) { vista in
            PresentacionDetalle(vista: vista) { accion(vista.id, $0) }
        }
    }

    private var vistaAbierta: PresentacionVista? {
        guard case .datos(let todas) = carga, let abierta else { return nil }
        return todas.first { $0.id == abierta }
    }

    @ViewBuilder private var contenido: some View {
        switch carga {
        case .cargando:
            VStack(spacing: 16) {
                PuntosEnEspera()
                Text("Preparando tu café").font(Red.secundario).foregroundStyle(Red.textoSecundario)
            }
            .frame(maxWidth: .infinity, minHeight: 240)
            .padding(18).background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius))
            .accessibilityElement(children: .combine)
        case .error:
            VStack(spacing: 16) {
                Text("No hemos podido cargar. Comprueba la conexión y prueba otra vez.")
                    .font(Red.cuerpo)
                    .foregroundStyle(Red.textoSecundario)
                    .multilineTextAlignment(.center)
                Button("Probar otra vez") { intento += 1; reintentar() }
                    .buttonStyle(.redPrincipal)
            }
            .frame(maxWidth: .infinity, minHeight: 240)
            .padding(18).background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius))
            .sensoryFeedback(.selection, trigger: intento)
        case .datos(let todas):
            let visibles = todas.filter { $0.seMuestraEnLista() }
            if visibles.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "person.2")
                        .font(.system(size: 36, weight: .regular))
                        .foregroundStyle(Red.textoTerciario)
                        .accessibilityHidden(true)
                    Text("Nada por ahora").font(Red.titular).foregroundStyle(Red.texto)
                    Text("Esta semana no hay nadie que encaje. Te escribimos cuando lo haya.")
                        .font(Red.cuerpo)
                        .foregroundStyle(Red.textoSecundario)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 280)
                .padding(18).background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius))
                .accessibilityElement(children: .combine)
            } else {
                // Las caducadas se retiran con un fundido.
                VStack(spacing: 12) {
                    ForEach(Array(visibles.enumerated()), id: \.element.id) { indice, vista in
                        PresentacionCompacta(vista: vista) { abierta = vista.id }
                            .aparicion(indice)
                            .transition(.opacity)
                    }
                }
                .animation(.smooth(duration: 0.4), value: visibles.map(\.id))
                Text("Eso es todo esta semana")
                    .font(Red.secundario)
                    .foregroundStyle(Theme.noche)
                    .padding(10)
                    .background(Color.white.opacity(0.95), in: Capsule())
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

/// Ficha en hoja: el contenido se desplaza y la acción principal queda fija abajo.
struct PresentacionDetalle: View {
    let vista: PresentacionVista
    var accion: (PresentacionAccion) -> Void = { _ in }

    @State private var pedido = false
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        let acciones = PresentacionAcciones(vista: vista, pedido: $pedido, accion: accion)
        ScrollView {
            PresentacionContenido(vista: vista, pedido: pedido, revelarAlAparecer: false, accion: accion)
                .padding(20)
                .background(Color.white.opacity(0.95), in: .rect(cornerRadius: Theme.cardRadius))
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            if acciones.hayAcciones {
                acciones
                    .padding(.horizontal, Red.margin)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                    .background(Red.fondo)
            }
        }
        .kithFondo(.red)
        .presentationBackground(Red.fondo)
        .presentationCornerRadius(28)
        .presentationDragIndicator(.visible)
    }
}
