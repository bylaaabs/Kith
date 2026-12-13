import SwiftUI

/// "¿No puedes ir?": una salida digna y sin culpa. Cancela para los dos sin decir quién.
/// Los dos botones pesan lo mismo: no hay presión para quedarse.
struct NoPuedoIrSheet: View {
    let quedada: Quedada
    /// Se llama en cuanto el servidor confirma, con la hoja aún abierta. Quien la presenta debe aplicar el cambio
    /// al cerrarse (`onDismiss`), no aquí, para que se vea la confirmación.
    var alCancelar: (Quedada) -> Void = { _ in }

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cancelando = false
    @State private var hecho = false
    @State private var fallo: String?

    /// Faltan menos de 2 h: cambiar suele ser mejor que no ir.
    static func quedaPoco(_ q: Quedada, ahora: Date = .now) -> Bool {
        guard let inicio = Formato.fecha(q.hora) else { return false }
        let falta = inicio.timeIntervalSince(ahora)
        return falta > 0 && falta < 2 * 3600
    }

    var body: some View {
        ZStack {
            if hecho { calma.transition(.opacity) } else { pregunta.transition(.opacity) }
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 28)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .foregroundStyle(.white)
        .tint(.white)
        .background { FondoKith(fondo: .datos).ignoresSafeArea() }
        .presentationBackground(Theme.azul700)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(cancelando)
        .sensoryFeedback(Haptics.golpeMedio, trigger: hecho) { _, nuevo in nuevo }
    }

    private var pregunta: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("¿No puedes ir?")
                .font(.kithDisplay(30))
                .accessibilityAddTraits(.isHeader)
            Text("No pasa nada. Le diremos que el café se ha cancelado, sin decir quién. Tu próxima propuesta llega el lunes.")
                .font(.kithTexto(17))
                .foregroundStyle(.white.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
            if Self.quedaPoco(quedada) {
                Label("Queda poco. Si te da tiempo, cambiarlo es mejor que no ir.", systemImage: "clock")
                    .font(.kithTexto(15, .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let fallo {
                Text(fallo)
                    .font(.kithTexto(15))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            HStack(spacing: 12) {
                Button("Mejor voy") { dismiss() }
                    .buttonStyle(BotonContornoBlanco())
                    .disabled(cancelando)
                    .accessibilityHint("Mantiene el café y cierra esta hoja")
                Button { cancelar() } label: {
                    ZStack {
                        Text("Cancelar el café").opacity(cancelando ? 0 : 1)
                        if cancelando { ProgressView().tint(Theme.noche) }
                    }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(cancelando)
                .accessibilityLabel(cancelando ? "Cancelando" : "Cancelar el café")
                .accessibilityHint("Cancela el café para los dos")
            }
        }
    }

    private var calma: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.system(size: 56, weight: .semibold))
                .accessibilityHidden(true)
            Text("Cancelado. Sin dramas.")
                .font(.kithDisplay(26))
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func cancelar() {
        guard !cancelando else { return }
        cancelando = true
        fallo = nil
        Task {
            let nueva = await app.cancelar(quedada)
            cancelando = false
            guard let nueva else {
                fallo = app.errorMessage ?? "No ha salido. Prueba otra vez."
                app.errorMessage = nil
                return
            }
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .smooth) { hecho = true }
            UIAccessibility.post(notification: .announcement, argument: "Cancelado. Sin dramas.")
            alCancelar(nueva)
            try? await Task.sleep(for: .seconds(1))
            dismiss()
        }
    }
}

/// Botón secundario sobre el azul: mismo tamaño y peso que `BotonBlancoKith`, pero con contorno blanco.
struct BotonContornoBlanco: ButtonStyle {
    @Environment(\.isEnabled) private var activo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(.white.opacity(activo ? 1 : 0.5))
            .overlay(Capsule().strokeBorder(.white.opacity(activo ? 1 : 0.5), lineWidth: 2))
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: configuration.isPressed) { _, p in p }
    }
}
