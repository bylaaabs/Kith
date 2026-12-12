import SwiftUI

/// Antes del encuentro no se muestra la foto de la persona.
struct BlindAvatar: View {
    var size: CGFloat = 44

    var body: some View {
        Image("AvatarCiego").resizable().scaledToFit()
            .frame(width: size, height: size)
            .clipShape(.circle)
            .accessibilityLabel("Perfil a ciegas")
    }
}

/// Foto (si hay URL) o iniciales.
struct PersonAvatar: View {
    let nombre: String
    let fotoUrl: String?
    var size: CGFloat = 44

    private var initials: String {
        nombre.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }

    var body: some View {
        Group {
            if let fotoUrl, let url = URL(string: fotoUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    initialsView
                }
            } else {
                initialsView
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }

    private var initialsView: some View {
        Text(initials)
            .font(.kithDisplay(size * 0.38, .bold))
            .foregroundStyle(Theme.noche)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.cielo)
    }
}

/// El chip único sobre el azul. No tiene acción: la vibración (`Haptics.elegir`) va en quien lo usa.
struct Chip: View {
    let text: String
    var selected = false
    @Environment(\.accessibilityReduceMotion) private var reducir

    var body: some View {
        HStack(spacing: 6) {
            if selected {
                Image(systemName: "checkmark")
                    .font(.kith(.footnote, .bold))
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
            Text(text)
        }
        .font(.kith(.subheadline, .semibold))
        .padding(.horizontal, 16)
        .frame(minHeight: Theme.minTouch)
        .foregroundStyle(selected ? Theme.azul700 : Theme.sobreAzul)
        .background(selected ? Color.white : Theme.cristalSobreAzul, in: .capsule)
        .overlay {
            if !selected { Capsule().strokeBorder(Theme.lineaSobreAzul, lineWidth: 1) }
        }
        .animation(.kith(Theme.Movimiento.pulsar, reducir: reducir), value: selected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Etiqueta pequeña sobre azul: negrita blanca sobre un velo noche (el blanco normal sobre azul no pasa).
struct Pill: View {
    let text: String
    var systemImage: String?

    var body: some View {
        Label {
            Text(text)
        } icon: {
            if let systemImage { Image(systemName: systemImage) }
        }
        .font(.kith(.footnote, .bold))
        .foregroundStyle(Theme.sobreAzul)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.veloNoche, in: .capsule)
    }
}

/// Lockup de marca: el logo de Kith (vector del kit, #57), todo en una tinta. Sin "by Nova": Kith es un SaaS propio.
struct KithWordmark: View {
    var tinta: Color = Theme.textPrimary
    var alto: CGFloat = 30

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ZStack {
                KithArtwork(mark: .wordmark).fill(tinta)
                KithArtwork(mark: .drop).fill(tinta)
            }
            .frame(width: alto * 976 / 383, height: alto)
        }
        .foregroundStyle(tinta)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Kith")
    }
}

/// Estado vacío o de cierre sobre azul: icono, titular blanco y una línea con plan concreto.
/// Ej.: "Esta semana, hecho." / "Tu próxima carta llega el lunes a las 9:00."
struct EstadoKith: View {
    let titulo: String
    let linea: String
    /// Símbolo SF opcional; sin él se pinta el símbolo de Kith.
    var simbolo: String? = nil

    var body: some View {
        VStack(spacing: 10) {
            Group {
                if let simbolo {
                    Image(systemName: simbolo).font(.system(size: 28, weight: .semibold))
                } else {
                    KithArtwork(mark: .symbol).fill(Theme.sobreAzul).frame(width: 28, height: 28)
                }
            }
            .foregroundStyle(Theme.sobreAzul)
            .padding(.bottom, 4)
            Text(titulo)
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                .foregroundStyle(Theme.sobreAzul)
            Text(linea)
                .font(.kithTexto(17, .semibold))
                .foregroundStyle(Theme.sobreAzulSuave)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(Theme.margin)
        .entradaKith()
        .accessibilityElement(children: .combine)
    }
}
