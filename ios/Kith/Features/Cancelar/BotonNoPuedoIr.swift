import SwiftUI

/// "No puedo ir": botón de texto discreto que abre `NoPuedoIrSheet`. Solo aparece mientras se puede cancelar.
struct BotonNoPuedoIr: View {
    let quedada: Quedada
    var alCancelar: (Quedada) -> Void

    @State private var abierta = false
    /// La quedada cancelada se entrega al cerrar la hoja: si se aplicara antes, la vista padre quitaría este botón
    /// (y con él la hoja) de golpe y no se vería el "Cancelado. Sin dramas.".
    @State private var cancelada: Quedada?

    static let estadosCancelables: [EstadoQuedada] = [.eligiendo, .propuesta, .confirmada, .llegado]

    var body: some View {
        if Self.estadosCancelables.contains(quedada.estado) {
            Button("No puedo ir") { abierta = true }
                .font(.kithTexto(15, relativeTo: .footnote))
                .foregroundStyle(.white.opacity(0.85))
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .contentShape(.rect)
                .accessibilityHint("Abre las opciones para cancelar este café")
                .sheet(isPresented: $abierta, onDismiss: entregar) {
                    NoPuedoIrSheet(quedada: quedada) { cancelada = $0 }
                }
        }
    }

    private func entregar() {
        guard let cancelada else { return }
        self.cancelada = nil
        alCancelar(cancelada)
    }
}
