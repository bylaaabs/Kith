import SwiftUI

/// "De qué hablar": abre la hoja Antes del café. Solo sale mientras el café está por venir o en marcha
/// (propuesta, confirmada, llegado). Una línea en la vista de la quedada: `BotonDeQueHablar(quedada: q)`.
struct BotonDeQueHablar: View {
    let quedada: Quedada
    @State private var abierta = false

    private static let estados: Set<EstadoQuedada> = [.propuesta, .confirmada, .llegado]

    var body: some View {
        if Self.estados.contains(quedada.estado) {
            Button {
                abierta = true
            } label: {
                Label("De qué hablar", systemImage: "bubble.left.and.bubble.right.fill")
                    .font(.kith(.headline))
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 20)
                    .frame(minHeight: Theme.minTouch + 4)
                    .background(Color.white, in: .capsule)
                    .shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 5)
                    .contentShape(.capsule)
            }
            .buttonStyle(PulsarSuave())
            .sensoryFeedback(Haptics.confirmar, trigger: abierta) { _, nuevo in nuevo }
            .accessibilityHint("Tres temas para el café y lo que tú le aportas.")
            .sheet(isPresented: $abierta) {
                AntesDelCafeView(quedadaId: quedada.id)
            }
        }
    }
}

/// Se hunde al tocar (feedback en el toque, no al soltar).
private struct PulsarSuave: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
    }
}
