import SwiftUI

/// Botones y nota al pie de una presentación, según papel y estado. Una sola acción principal.
/// Vive aparte para poder fijarse abajo con `safeAreaInset` en la hoja de detalle.
struct PresentacionAcciones: View {
    let vista: PresentacionVista
    /// Bruno ha pulsado "Pedírselo a Ana": se confirma en el contenido sin esperar al servidor.
    @Binding var pedido: Bool
    var accion: (PresentacionAccion) -> Void = { _ in }

    @State private var sello = 0
    @State private var seleccion = 0

    private var estado: PresentacionVista.Estado { vista.estadoVisible }

    var body: some View {
        VStack(spacing: 8) {
            botones
        }
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.impact(weight: .medium), trigger: sello)
        .sensoryFeedback(.selection, trigger: seleccion)
    }

    /// `true` si ahora mismo hay algo que pulsar (para no dejar una barra vacía en la hoja).
    var hayAcciones: Bool {
        switch (vista.papel, estado) {
        case (.presentas, .sugerida): true
        case (.recibes, .sugerida): !pedido
        case (.tePresentan, .propuesta), (.tePresentan, .sugerida): true
        case (_, .aceptada): vista.puedeVerCafe
        default: false
        }
    }

    @ViewBuilder private var botones: some View {
        switch (vista.papel, estado) {
        case (.presentas, .sugerida):
            conNota("Presentarlos con un café", "Si acepta, os proponemos sitio y hora.", principal: true) {
                sello += 1; accion(.proponerCafe)
            }
            conNota("Presentarlos", "Carla decide si quiere conocerle.", principal: false) {
                sello += 1; accion(.presentar)
            }
            pie("Carla decide. Si no quiere, nadie se entera.")

        case (.recibes, .sugerida) where !pedido:
            Button("Pedírselo a \(vista.quien.pila)") {
                sello += 1
                pedido = true
                accion(.pedirleAAna)
            }
            .buttonStyle(.redPrincipal)
            pie("Solo te la presentamos si ella también quiere.")

        case (.tePresentan, .propuesta), (.tePresentan, .sugerida):
            Button(vista.conCafe ? "Aceptar el café" : "Aceptar") { sello += 1; accion(.aceptar) }
                .buttonStyle(.redPrincipal)
            Button("Pasar") { seleccion += 1; accion(.pasar) }
                .font(.kith(.headline))
                .foregroundStyle(Red.textoSecundario)
                .frame(maxWidth: .infinity, minHeight: Red.minTouch)
            pie("Sin tu sí no se comparte nada.")

        case (_, .aceptada) where vista.puedeVerCafe:
            Button("Ver el café") { sello += 1; accion(.verCafe) }
                .buttonStyle(.redPrincipal)

        default:
            EmptyView()
        }
    }

    /// Botón con una línea debajo que dice qué pasa después.
    private func conNota(_ titulo: String, _ nota: String, principal: Bool, accion: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            if principal {
                Button(titulo, action: accion).buttonStyle(.redPrincipal)
            } else {
                Button(titulo, action: accion).buttonStyle(.redSecundario)
            }
            Text(nota)
                .font(Red.rotulo.weight(.regular))
                .foregroundStyle(Red.textoSecundario)
                .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 4)
    }

    private func pie(_ texto: String) -> some View {
        Text(texto)
            .font(Red.rotulo)
            .foregroundStyle(Red.textoTerciario)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}
