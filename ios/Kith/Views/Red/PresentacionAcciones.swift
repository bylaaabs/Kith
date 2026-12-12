import SwiftUI

/// Lo que hace un botón de presentación: llama al servidor y dice si ha ido bien.
typealias AccionPresentacion = @MainActor (PresentacionAccion) async -> Bool

/// Botones y nota al pie de una presentación, según papel y estado. Una sola acción principal.
/// Vive aparte para poder fijarse abajo con `safeAreaInset` en la hoja de detalle.
/// Va sobre el azul (las notas en blanco); el botón principal es blanco con texto noche y el secundario, cristal con texto blanco.
struct PresentacionAcciones: View {
    let vista: PresentacionVista
    /// Bruno ha pulsado "Pedírselo a Ana" y el servidor lo ha confirmado.
    @Binding var pedido: Bool
    /// Mensaje del último fallo, si quien integra lo tiene (el del servidor). Si no, uno genérico.
    var fallo: String?
    var accion: AccionPresentacion = { _ in true }

    /// La acción que espera respuesta del servidor (su botón enseña la rueda y los demás se desactivan).
    @State private var enVuelo: PresentacionAccion?
    @State private var fallida = false
    @State private var avisos = 0
    @State private var seleccion = 0

    private var estado: PresentacionVista.Estado { vista.estadoVisible }
    /// Pedida en esta sesión o ya antes (el servidor lo recuerda): no se vuelve a ofrecer.
    private var yaPedida: Bool { pedido || vista.pedida }

    var body: some View {
        VStack(spacing: 8) {
            if fallida {
                Text(fallo ?? "No ha salido. Prueba otra vez.")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.noche)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            botones
        }
        .frame(maxWidth: .infinity)
        .disabled(enVuelo != nil)
        .animation(.smooth(duration: 0.3), value: fallida)
        .sensoryFeedback(Haptics.aviso, trigger: avisos)
        .sensoryFeedback(.selection, trigger: seleccion)
    }

    /// `true` si ahora mismo hay algo que pulsar (para no dejar una barra vacía en la hoja).
    var hayAcciones: Bool {
        switch (vista.papel, estado) {
        case (.presentas, .sugerida): true
        case (.recibes, .sugerida): !yaPedida
        case (.tePresentan, .propuesta), (.tePresentan, .sugerida): true
        case (_, .aceptada): vista.puedeVerCafe
        default: false
        }
    }

    @ViewBuilder private var botones: some View {
        let otra = vista.otra?.pila ?? "La otra persona"
        switch (vista.papel, estado) {
        case (.presentas, .sugerida):
            conNota(.proponerCafe, "Presentarlos con un café", "Si acepta, os proponemos sitio y hora.", principal: true)
            conNota(.presentar, "Presentarlos", "\(otra) decide si quiere conocer a \(vista.quien.pila).", principal: false)
            pie("\(otra) decide. Si no quiere, nadie se entera.")

        case (.recibes, .sugerida) where !yaPedida:
            Button { lanzar(.pedirleAAna) } label: { etiqueta(.pedirleAAna, "Pedírselo a \(vista.quien.pila)") }
                .buttonStyle(.redPrincipal)
            pie("Solo os presentamos si también quiere.")

        case (.tePresentan, .propuesta), (.tePresentan, .sugerida):
            Button { lanzar(.aceptar) } label: { etiqueta(.aceptar, vista.conCafe ? "Aceptar el café" : "Aceptar") }
                .buttonStyle(.redPrincipal)
            Button { seleccion += 1; lanzar(.pasar) } label: { etiqueta(.pasar, "Pasar", rueda: .white) }
                .font(.kith(.headline))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: Red.minTouch)
                .contentShape(.rect)
                .buttonStyle(.softPlain)
            pie("Sin tu sí no se comparte nada.")

        case (_, .aceptada) where vista.puedeVerCafe:
            Button("Ver el café") { lanzar(.verCafe) }
                .buttonStyle(.redPrincipal)

        default:
            EmptyView()
        }
    }

    /// Llama al servidor. Si falla: vibración de aviso y el mensaje encima de los botones (nunca en rojo).
    private func lanzar(_ a: PresentacionAccion) {
        guard enVuelo == nil else { return }
        enVuelo = a
        fallida = false
        Task {
            let ok = await accion(a)
            enVuelo = nil
            if ok {
                if a == .pedirleAAna { pedido = true }
            } else {
                fallida = true
                avisos += 1
            }
        }
    }

    /// El texto del botón, o la rueda mientras su acción espera al servidor.
    @ViewBuilder private func etiqueta(_ a: PresentacionAccion, _ titulo: String, rueda: Color = Theme.noche) -> some View {
        if enVuelo == a {
            ProgressView().tint(rueda).accessibilityLabel("Enviando")
        } else {
            Text(titulo)
        }
    }

    /// Botón con una línea debajo que dice qué pasa después.
    private func conNota(_ a: PresentacionAccion, _ titulo: String, _ nota: String, principal: Bool) -> some View {
        VStack(spacing: 6) {
            if principal {
                Button { lanzar(a) } label: { etiqueta(a, titulo) }.buttonStyle(.redPrincipal)
            } else {
                Button { lanzar(a) } label: { etiqueta(a, titulo, rueda: .white) }.buttonStyle(.redSecundario)
            }
            Text(nota)
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 4)
    }

    private func pie(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(15, .semibold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}
