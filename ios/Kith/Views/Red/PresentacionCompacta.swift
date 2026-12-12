import SwiftUI

/// Versión compacta para destacar en Inicio: "Nueva presentación de tu red".
/// Primero el porqué, luego el quién: Ana ve a Carla, Carla ve a Ana (quien la presenta) y Bruno ve silueta hasta que Carla acepta.
struct PresentacionCompacta: View {
    let vista: PresentacionVista
    /// En Inicio va destacada (sombra azul y punto); en la lista, plana.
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
                    HStack(spacing: 6) {
                        if destacada { Circle().fill(Theme.accent).frame(width: 8, height: 8) }
                        Text(rotulo)
                            .font(Red.rotulo)
                            .foregroundStyle(Theme.azul700)
                    }
                    Text(vista.tituloCompacto)
                        .font(.kith(.headline))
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
                    .font(.kith(.footnote).weight(.semibold))
                    .foregroundStyle(Red.textoTerciario)
                    .padding(.top, 4)
                    .accessibilityHidden(true)
            }
            .kithTarjeta(padding: 16)
            .shadow(color: destacada ? Theme.accent.opacity(0.35) : .clear, radius: 18, y: 8)
            .contentShape(.rect(cornerRadius: Red.cardRadius, style: .continuous))
        }
        .buttonStyle(PulsadoSuave())
        .sensoryFeedback(.selection, trigger: toque)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Abre la presentación")
    }

    private var rotulo: String {
        if let aviso = vista.avisoPedida { return aviso }
        return switch vista.estadoVisible {
        case .sugerida: "Nueva presentación de tu red"
        case .propuesta: "Presentación en marcha"
        case .aceptada: "Presentación aceptada"
        case .rechazada: "Presentación de tu red"
        }
    }

    @ViewBuilder private var avatar: some View {
        if vista.papel == .presentas, let otra = vista.otra {
            AvatarPresentacion(persona: otra, size: 48)
        } else if vista.papel == .tePresentan {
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
