import SwiftUI

/// "Kith os propone: jueves 18:00 en <local>" como ticket, con Aceptar y Cambiar (contrato v1.2).
struct PropuestaKithCard: View {
    let quedada: Quedada
    var ocupado = false
    let onAceptar: () -> Void
    let onCambiar: () -> Void

    private var cuando: String {
        let t = Formato.diaYHora(quedada.hora) ?? Formato.hora(quedada.hora)
        return t.prefix(1).uppercased() + t.dropFirst()
    }

    var body: some View {
        TicketView {
            VStack(alignment: .leading, spacing: 6) {
                Text("Kith os propone").font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
                Text(cuando)
                    .font(.kithDato(22, .medium, relativeTo: .title2))
                    .foregroundStyle(Theme.noche)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                if let local = quedada.local {
                    Text(local.nombre)
                        .font(.kithDisplay(20, .bold, relativeTo: .title3))
                        .foregroundStyle(Theme.noche)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("\(local.barrio) · \(max(local.minutosA, local.minutosB)) min para los dos")
                        .font(.kithTexto(14))
                        .foregroundStyle(Theme.pizarra)
                        .lineLimit(1)
                }
                ConTapado().padding(.top, 4)
            }
            .padding(.horizontal, 22)
            .padding(.top, 22)
            .padding(.bottom, 20)
            .accessibilityElement(children: .combine)
        } abajo: {
            VStack(alignment: .leading, spacing: 12) {
                if quedada.yoAcepto == true {
                    Text("Has aceptado. Falta que acepte la otra persona.")
                        .font(.kithTexto(15, .medium)).foregroundStyle(Theme.pizarra)
                    Button("Cambiar sitio u hora", action: onCambiar)
                        .buttonStyle(.kithSecundarioClaro)
                } else {
                    if quedada.otroAcepto == true {
                        Text("La otra persona ya ha aceptado")
                            .font(.kithTexto(14, .semibold)).foregroundStyle(Theme.azul700)
                    }
                    HStack(spacing: 10) {
                        Button(action: onCambiar) { Text("Cambiar") }
                            .buttonStyle(.kithSecundarioClaro)
                        Button(action: onAceptar) {
                            if ocupado { ProgressView().tint(.white) } else { Text("Aceptar") }
                        }
                        .buttonStyle(.kithPrimarySobreClaro)
                    }
                    .disabled(ocupado)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            .padding(.bottom, 22)
        }
        .sensoryFeedback(.success, trigger: quedada.yoAcepto == true)
    }
}
