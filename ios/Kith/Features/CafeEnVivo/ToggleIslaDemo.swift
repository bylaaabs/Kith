import SwiftUI

/// Yo › Ajustes › Demo: finge que tu café confirmado es dentro de 25 min para enseñar la isla en directo.
/// Al cambiarlo, la isla se pone al día al momento con las quedadas que haya.
struct ToggleIslaDemo: View {
    @Environment(AppModel.self) private var app
    @AppStorage(CafeEnVivo.claveDemo) private var activa = false

    var body: some View {
        Toggle("Isla de demo (café en 25 min)", isOn: $activa)
            .sensoryFeedback(Haptics.elegir, trigger: activa)
            .accessibilityHint("Enseña tu próximo café confirmado en la Dynamic Island como si fuera dentro de 25 minutos.")
            .onChange(of: activa) {
                Task {
                    guard let quedadas = await app.intentar(silencioso: true, { try await $0.quedadas() }) else { return }
                    await CafeEnVivo.shared.terminarTodas()
                    await Recordatorios.shared.sincronizar(quedadas)
                }
            }
    }
}
