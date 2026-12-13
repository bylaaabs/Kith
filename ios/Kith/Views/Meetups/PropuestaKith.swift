import SwiftUI

/// "Kith os propone: jueves 18:00 en <local>" como ticket, con una acción clara y "cambiar" como enlace (contrato v1.2).
/// Sirve también para la propuesta de la otra persona (`titulo: "Te propone"`).
struct PropuestaKithCard: View {
    let quedada: Quedada
    var titulo = "Kith os propone"
    var ocupado = false
    let onAceptar: () -> Void
    let onCambiar: () -> Void
    /// "Por qué os merece la pena": solo si la quedada es a ciegas y hay propuesta detrás.
    var onPorQue: (() -> Void)? = nil

    @State private var toquesPorQue = 0

    private var cuando: String {
        let t = Formato.diaYHora(quedada.hora) ?? Formato.hora(quedada.hora)
        return t.prefix(1).uppercased() + t.dropFirst()
    }

    var body: some View {
        TicketView {
            VStack(alignment: .leading, spacing: 6) {
                Text(titulo).font(.kithTexto(15, .semibold)).foregroundStyle(Theme.pizarra)
                Text(cuando)
                    .font(.kithDato(22, .medium, relativeTo: .title2))
                    .foregroundStyle(Theme.noche)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                if let local = quedada.local {
                    if local.patrocinado { MarcaPatrocinado().padding(.top, 4) }
                    Text(local.nombre)
                        .font(.kithDisplay(20, .bold, relativeTo: .title3))
                        .foregroundStyle(Theme.noche)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(local.barrio)
                        .font(.kithTexto(14, .medium))
                        .foregroundStyle(Theme.pizarra)
                        .lineLimit(1)
                    if let minutos = local.minutosDeLosDos {
                        Label(minutos, systemImage: "figure.walk")
                            .font(.kithTexto(14, .medium))
                            .foregroundStyle(Theme.pizarra)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    if let oferta = local.oferta, !oferta.isEmpty { ChipVentaja(oferta: oferta).padding(.top, 4) }
                }
                if let onPorQue {
                    Button {
                        toquesPorQue += 1
                        onPorQue()
                    } label: {
                        Label("Por qué os merece la pena", systemImage: "sparkles")
                            .font(.kith(.subheadline, .semibold))
                            .foregroundStyle(Theme.azul700)
                            .frame(minHeight: Theme.minTouch, alignment: .leading)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.softPlain)
                    .sensoryFeedback(Haptics.elegir, trigger: toquesPorQue)
                }
                ConTapado(signos: true).padding(.top, 4)
            }
            .padding(.horizontal, 22)
            .padding(.top, 22)
            .padding(.bottom, 20)
            .accessibilityElement(children: .combine)
        } abajo: {
            VStack(alignment: .leading, spacing: 8) {
                if quedada.yaDijeSi {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(Theme.accent)
                            .symbolEffect(.bounce, value: quedada.yoAcepto)
                        Text(quedada.propuestaPorKith ? "Aceptado · falta que diga que sí" : "Has propuesto · falta que diga que sí")
                            .font(.kithTexto(16, .semibold))
                            .foregroundStyle(Theme.noche)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    Text("Ya dijiste que sí a esto. Si la otra persona cambia algo o cancela, te avisamos.")
                        .font(.kithTexto(14, .medium))
                        .foregroundStyle(Theme.pizarra)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    if quedada.otroAcepto == true {
                        Text("Ya ha dicho que sí. Solo faltas tú.")
                            .font(.kithTexto(15, .bold))
                            .foregroundStyle(Theme.azul700)
                    }
                    VStack(spacing: 6) {
                        Button(action: onAceptar) {
                            if ocupado { ProgressView().tint(.white) } else { Text("Me va bien") }
                        }
                        .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
                        enlaceCambiar(quedada.propuestaPorKith ? "Prefiero otro sitio u hora" : "Proponer otra cosa")
                    }
                    .disabled(ocupado)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            .padding(.bottom, 16)
        }
        .shadow(color: Theme.noche.opacity(0.22), radius: 28, y: 14)
        .sensoryFeedback(Haptics.aterriza, trigger: quedada.yoAcepto) { _, nuevo in nuevo == true }
        .entradaKith()
    }

    private func enlaceCambiar(_ texto: String) -> some View {
        Button(texto, action: onCambiar)
            .font(.kith(.subheadline, .semibold))
            .foregroundStyle(Theme.azul700)
            .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            .contentShape(.rect)
            .buttonStyle(.softPlain)
    }
}
