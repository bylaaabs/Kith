import SwiftUI

/// Antes del encuentro no se muestra la foto de la persona: disco azul de la marca con filo blanco
/// y una silueta blanca. Se lee igual sobre el azul que sobre una tarjeta blanca.
struct BlindAvatar: View {
    var size: CGFloat = 44

    var body: some View {
        Circle()
            .fill(LinearGradient(colors: [Theme.cielo, Theme.accent, Theme.azul700], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.46, weight: .semibold))
                    .foregroundStyle(.white)
                    .offset(y: size * 0.04)
                    .shadow(color: Theme.noche.opacity(0.2), radius: size * 0.04, y: size * 0.02)
            }
            .overlay { Circle().strokeBorder(.white.opacity(0.85), lineWidth: max(1, size * 0.035)) }
            .frame(width: size, height: size)
            .accessibilityElement()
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

struct Chip: View {
    let text: String
    var selected = false

    var body: some View {
        Text(text)
            .font(.kith(.subheadline, .medium))
            .padding(.horizontal, 16)
            .frame(minHeight: Theme.minTouch)
            .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
            .background(selected ? Theme.cielo : Theme.surface, in: .capsule)
            .overlay(Capsule().strokeBorder(selected ? .clear : Theme.line))
    }
}

struct Pill: View {
    let text: String
    var systemImage: String?

    var body: some View {
        Label {
            Text(text)
        } icon: {
            if let systemImage { Image(systemName: systemImage) }
        }
        .font(.kith(.footnote, .medium))
        .foregroundStyle(Theme.cielo)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.azul.opacity(0.2), in: .capsule)
    }
}

/// En la app la versión espaciada separa el travesaño de la t de la h.
/// La bienvenida y su sello mantienen el dibujo del alta.
private enum MarcaDePestana: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var marcaDePestana: Bool {
        get { self[MarcaDePestana.self] }
        set { self[MarcaDePestana.self] = newValue }
    }
}

struct KithWordmark: View {
    @Environment(\.marcaDePestana) private var enApp
    var tinta: Color = Theme.textPrimary
    var alto: CGFloat = 30

    var body: some View {
        Image(enApp ? "KithOriginal" : "KithLogoClaro")
            .renderingMode(.template)
            .resizable().scaledToFit()
            .frame(width: alto * (enApp ? 976.0 / 383 : 1006.0 / 390), height: alto)
            .foregroundStyle(tinta)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Kith")
    }
}
