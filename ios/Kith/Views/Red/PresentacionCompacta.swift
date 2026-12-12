import SwiftUI

/// Versión compacta para destacar en Inicio: "Nueva presentación de tu red".
/// Primero el porqué, luego el quién: Ana ve a Carla, Carla ve a Ana (quien la presenta) y Bruno ve silueta hasta que Carla acepta.
struct PresentacionCompacta: View {
    let vista: PresentacionVista
    /// En Inicio va destacada (borde azul); en la lista, plana.
    var destacada = false
    var abrir: () -> Void = {}

    @State private var toque = 0

    var body: some View {
        Button {
            toque += 1
            abrir()
        } label: {
            HStack(alignment: .top, spacing: 16) {
                avatar
                VStack(alignment: .leading, spacing: 4) {
                    Text(rotulo)
                        .font(Red.rotulo)
                        .foregroundStyle(Red.accion)
                    Text(vista.tituloCompacto)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Red.texto)
                        .multilineTextAlignment(.leading)
                    Text(vista.porque.frase)
                        .font(Red.secundario)
                        .foregroundStyle(Red.textoSecundario)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Red.textoTerciario)
                    .padding(.top, 4)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Red.tarjeta, in: .rect(cornerRadius: Red.cardRadius))
            .overlay { if destacada { RoundedRectangle(cornerRadius: Red.cardRadius).strokeBorder(Red.accion, lineWidth: 1.5) } }
            .contentShape(.rect(cornerRadius: Red.cardRadius))
        }
        .buttonStyle(PulsadoSuave())
        .sensoryFeedback(.selection, trigger: toque)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Abre la presentación")
    }

    private var rotulo: String {
        switch vista.estadoVisible {
        case .sugerida: "Nueva presentación de tu red"
        case .propuesta: "Presentación en marcha"
        case .aceptada: "Presentación aceptada"
        case .rechazada: "Presentación de tu red"
        }
    }

    @ViewBuilder private var avatar: some View {
        if vista.papel == .recibes, let otra = vista.otra {
            AvatarPresentacion(persona: otra, size: 48)
        } else if vista.papel == .presentas {
            AvatarPresentacion(persona: vista.quien, size: 48)
        } else if vista.estaRevelada, let otra = vista.otra {
            AvatarPresentacion(persona: otra, size: 48)
        } else {
            SiluetaCiega(size: 48)
        }
    }
}

/// Pulsado 150 ms: se hunde un poco, sin rebote.
struct PulsadoSuave: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reducirMovimiento ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
