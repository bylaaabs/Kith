import SwiftUI

/// "Kith os propone: jueves 18:00 en <local>" con Aceptar y Cambiar (contrato v1.2).
struct PropuestaKithCard: View {
    let quedada: Quedada
    var ocupado = false
    var alturaMapa: CGFloat = 128
    let onAceptar: () -> Void
    let onCambiar: () -> Void

    private var cuando: String {
        let t = Formato.diaYHora(quedada.hora) ?? Formato.hora(quedada.hora)
        return t.prefix(1).uppercased() + t.dropFirst()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let local = quedada.local {
                MapaLocal(local: local, distancia: 900)
                    .frame(height: alturaMapa)
            }
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Label("Kith os propone", systemImage: "sparkles")
                        .font(.kith(.caption).weight(.semibold)).textCase(.uppercase)
                        .foregroundStyle(Theme.accent)
                    Text(cuando)
                        .font(.kith(.title).weight(.bold))
                        .contentTransition(.numericText())
                    if let local = quedada.local {
                        HStack(spacing: 6) {
                            Text("en \(local.nombre)").font(.kith(.headline)).lineLimit(1).minimumScaleFactor(0.8)
                            if local.patrocinado { SponsoredTag().fixedSize() }
                        }
                        Label("\(local.barrio) · \(max(local.minutosA, local.minutosB)) min para los dos", systemImage: "figure.walk")
                            .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                        if let oferta = local.oferta {
                            Label(oferta, systemImage: "tag").font(.kith(.footnote).weight(.semibold)).foregroundStyle(Theme.accent)
                                .lineLimit(1).minimumScaleFactor(0.8)
                        }
                    }
                }
                .accessibilityElement(children: .combine)

                if quedada.yoAcepto == true {
                    Label("Has aceptado. Falta que acepte la otra persona.", systemImage: "hourglass")
                        .font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
                    Button("Cambiar sitio u hora", systemImage: "arrow.triangle.2.circlepath", action: onCambiar)
                        .buttonStyle(.kithSecondary)
                } else {
                    if quedada.otroAcepto == true {
                        Label("La otra persona ya ha aceptado", systemImage: "checkmark.circle.fill")
                            .font(.kith(.footnote).weight(.semibold)).foregroundStyle(Theme.accent)
                    }
                    HStack(spacing: 10) {
                        Button(action: onCambiar) { Text("Cambiar") }
                            .buttonStyle(.kithSecondary)
                        Button(action: onAceptar) {
                            if ocupado { ProgressView().tint(Theme.onAccent) } else { Text("Aceptar") }
                        }
                        .buttonStyle(.kithPrimary)
                    }
                    .disabled(ocupado)
                }
            }
            .padding(16)
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .clipShape(.rect(cornerRadius: Theme.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.line))
        .sensoryFeedback(.success, trigger: quedada.yoAcepto == true)
    }
}
