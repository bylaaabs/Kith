import SwiftUI

/// Unas gracias que te han dado: una gota blanca, quién y por qué, y la frase si la hay.
/// Un solo botón, «Me ha alegrado el día». Nunca hay «leído»: quien la envió solo sabe si contestas.
struct GraciasRecibidaCard: View {
    let gracias: Gracias
    /// Devuelve las gracias ya contestadas (o `nil` si no ha ido).
    let reaccionar: (Gracias) async -> Gracias?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contestada = false
    @State private var enviando = false
    @State private var latido = 0

    private var yaContestada: Bool { contestada || gracias.reaccion != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30)
                    .padding(.top, 2)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    Text(GraciasTexto.recibida(gracias))
                        .font(.kithDisplay(20, .bold, relativeTo: .title3))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    if let texto = gracias.texto, !texto.isEmpty {
                        Text("«\(texto)»")
                            .font(.kithTexto(16, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .accessibilityElement(children: .combine)

            Button {
                Task { await contestar() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: yaContestada ? "heart.fill" : "heart")
                        .symbolEffect(.bounce, value: latido)
                        .accessibilityHidden(true)
                    Text(yaContestada ? "Se lo hemos dicho" : "Me ha alegrado el día")
                        .contentTransition(.opacity)
                }
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.noche)
                .padding(.horizontal, 18)
                .frame(minHeight: Theme.minTouch)
                .background(Color.white, in: .capsule)
            }
            .buttonStyle(.softPlain)
            .disabled(yaContestada || enviando)
            .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.35, bounce: 0.3), value: yaContestada)
            .accessibilityHint(yaContestada ? "" : "Le dice que te ha alegrado el día")
        }
        .kithFila(padding: 18)
        .sensoryFeedback(Haptics.confirmar, trigger: latido)
    }

    private func contestar() async {
        guard !yaContestada, !enviando else { return }
        enviando = true
        // Optimista: el corazón late al tocar; si el servidor falla, vuelve atrás.
        contestada = true
        latido += 1
        let r = await reaccionar(gracias)
        enviando = false
        if r == nil { contestada = false }
        else { AccessibilityNotification.Announcement("Se lo hemos dicho").post() }
    }
}

/// Unas gracias que diste, en el detalle de un kith: solo cambia si la otra persona contesta.
struct GraciasEnviadaFila: View {
    let gracias: Gracias

    private var nombre: String { GraciasTexto.nombreCorto(gracias.a.nombre) }

    var body: some View {
        Label {
            Text(gracias.alegrado ? "\(nombre): le ha alegrado el día" : "Le diste las gracias por \(RasgoGracias.frase(gracias.rasgos, voz: .suya))")
                .font(.kithTexto(14, .semibold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: gracias.alegrado ? "heart.fill" : "envelope.fill")
                .foregroundStyle(.white)
                .accessibilityHidden(true)
        }
    }
}

/// Unas gracias que te dieron, en el detalle de un kith (ya contestadas o no).
struct GraciasRecibidaFila: View {
    let gracias: Gracias

    var body: some View {
        Label {
            Text(GraciasTexto.recibida(gracias))
                .font(.kithTexto(14, .semibold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "drop.fill")
                .foregroundStyle(.white)
                .accessibilityHidden(true)
        }
    }
}
