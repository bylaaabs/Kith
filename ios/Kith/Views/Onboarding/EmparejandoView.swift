import SwiftUI

/// Tras el alta: lo que hace Kith mientras llega la primera respuesta real. Nunca retiene más de 12 s.
struct EmparejandoView: View {
    let candidatos: Int
    let espera: () async -> PropuestasSemana?
    let onTerminar: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var paso = PasoEmparejando.leyendo
    @State private var final: String?
    @State private var aviso = false
    @State private var latido = false
    @State private var entra = false
    @State private var salio = false
    /// `nil` mientras no ha vuelto; `.some(nil)` si la espera falló.
    @State private var recibida: PropuestasSemana??

    var body: some View {
        VStack(spacing: 36) {
            CartaKith(ancho: 200, fase: .sellada)
                .scaleEffect(entra || reduceMotion ? 1 : 0.01)
                .scaleEffect(latido ? 1.035 : 1)
                .accessibilityHidden(true)
            VStack(spacing: 14) {
                ForEach(PasoEmparejando.allCases.filter { $0.rawValue <= paso.rawValue }, id: \.self) { p in
                    fila(p)
                }
                if let final {
                    Text(final)
                        .font(.kithTexto(19, .medium, relativeTo: .title3))
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                        .transition(entrada)
                }
            }
            .padding(.horizontal, Theme.margin)
            .frame(minHeight: 190, alignment: .top)
            if aviso && final == nil {
                VStack(spacing: 4) {
                    Text(EmparejandoLogic.textoAviso)
                        .font(.kithTexto(15, .regular, relativeTo: .subheadline))
                        .foregroundStyle(Theme.textSecondary)
                    Button(EmparejandoLogic.textoEntrarYa, action: salir)
                        .font(.kith(.subheadline, .semibold))
                        .foregroundStyle(Color.white)
                        .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
                        .buttonStyle(.softPlain)
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task { await secuencia() }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.spring(duration: 0.5, bounce: 0.25)) { entra = true }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { latido = true }
        }
    }

    private var entrada: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    private func fila(_ p: PasoEmparejando) -> some View {
        let hecho = p.rawValue < paso.rawValue || (p == paso && final != nil)
        return HStack(spacing: 8) {
            if hecho { Image(systemName: "checkmark").font(.kith(.subheadline, .semibold)).accessibilityHidden(true) }
            Text(EmparejandoLogic.texto(p, candidatos: candidatos))
                .font(.kithTexto(19, .medium, relativeTo: .title3))
        }
        .foregroundStyle(Color.white)
        .opacity(hecho ? 0.45 : 1)
        .transition(entrada)
    }

    private func mostrar(paso nuevo: PasoEmparejando) {
        withAnimation(reduceMotion ? .easeOut(duration: 0.22) : .spring(duration: 0.4, bounce: 0.15)) { paso = nuevo }
        AccessibilityNotification.Announcement(EmparejandoLogic.texto(nuevo, candidatos: candidatos)).post()
    }

    private func mostrar(final texto: String) {
        withAnimation(reduceMotion ? .easeOut(duration: 0.22) : .spring(duration: 0.4, bounce: 0.15)) { final = texto }
        AccessibilityNotification.Announcement(texto).post()
    }

    private func salir() {
        guard !salio else { return }
        salio = true
        onTerminar()
    }

    private func secuencia() async {
        let inicio = ContinuousClock.now
        // Sin atar a esta vista: si se sale por el aviso o el techo, el cálculo sigue y Home se engancha.
        Task { recibida = .some(await espera()) }
        mostrar(paso: .leyendo)
        while !Task.isCancelled {
            let ms = Int((ContinuousClock.now - inicio) / .milliseconds(1))
            let debido = EmparejandoLogic.paso(ms: ms)
            if debido != paso { mostrar(paso: debido) }
            if let r = recibida, ms >= EmparejandoLogic.suelo {
                mostrar(final: EmparejandoLogic.final(r))
                try? await Task.sleep(for: .milliseconds(EmparejandoLogic.pausaFinal(r)))
                return salir()
            }
            if ms >= EmparejandoLogic.techo {
                mostrar(final: EmparejandoLogic.textoFallo)
                try? await Task.sleep(for: .milliseconds(EmparejandoLogic.pausaFinal(nil)))
                return salir()
            }
            if ms >= EmparejandoLogic.aviso, !aviso, recibida == nil {
                withAnimation(.easeOut(duration: 0.22)) { aviso = true }
            }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}
