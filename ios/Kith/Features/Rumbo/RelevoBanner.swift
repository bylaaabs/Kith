import SwiftUI

/// El relevo en la pantalla de la ruta: al llegar al café, «¿Le buscamos?» y un toque abre el buscador.
/// Tarjeta azul de Kith con cristal: todo en blanco. Nunca nombra al otro antes del tap.
struct RelevoBanner: View {
    let quedada: Quedada
    let fase: Relevo.Fase
    /// Metros al café, para la tira de «Casi estás».
    var distancia: Double? = nil
    var ocupado: Bool = false
    let alBuscar: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulso = false
    @State private var pulsado = 0

    private var forma: RoundedRectangle { RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous) }

    var body: some View {
        Group {
            if fase == .llegando { tira } else { tarjeta }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.velo, in: forma)
        .kithGlass(in: forma)
        .background(Theme.accent, in: forma)
        .shadow(color: Theme.noche.opacity(0.22), radius: 18, y: 8)
        .sensoryFeedback(Haptics.confirmar, trigger: pulsado)
    }

    // MARK: - Casi estás

    private var tira: some View {
        HStack(spacing: 10) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.kith(.headline, .bold))
            Text(textoCasi)
                .font(.kithTexto(16, .bold))
                .contentTransition(.numericText())
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, 18)
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }

    private var textoCasi: String {
        guard let distancia else { return "Casi estás" }
        return "Casi estás · \(Rumbo.textoDistancia(distancia))"
    }

    // MARK: - ¿Le buscamos?

    private var titulo: String {
        quedada.otroLlegado ? "Ya ha llegado. ¿Le buscamos?" : "Ya estás. ¿Le buscamos?"
    }

    private let subtitulo = "Te guiamos con el móvil hasta su mesa."

    private var tarjeta: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if quedada.otroLlegado { punto }
                Text(titulo)
                    .font(.kithDisplay(22))
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
            }
            Text(subtitulo)
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                pulsado += 1
                alBuscar()
            } label: {
                HStack(spacing: 8) {
                    if ocupado { ProgressView().tint(Theme.noche) }
                    Text("Buscarle")
                }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(ocupado)
            .accessibilityHidden(true)
        }
        .foregroundStyle(Color.white)
        .padding(18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(titulo) \(subtitulo)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Abre el buscador de tu kith")
        .accessibilityAction {
            guard !ocupado else { return }
            pulsado += 1
            alBuscar()
        }
        .animation(reduceMotion ? nil : Movimiento.cambio, value: quedada.otroLlegado)
    }

    /// Punto blanco que respira: ya está allí. Quieto con «Reducir movimiento».
    private var punto: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 10, height: 10)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.45))
                    .scaleEffect(pulso ? 2.4 : 1)
                    .opacity(pulso ? 0 : 1)
            )
            .alignmentGuide(.firstTextBaseline) { d in d[.bottom] }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulso = true }
            }
            .accessibilityHidden(true)
    }
}
