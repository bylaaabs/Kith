import SwiftUI

/// Icono de "a ciegas": antes del tap no hay foto.
struct BlindAvatar: View {
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: "eye.slash")
            .font(.system(size: size * 0.38, weight: .medium))
            .foregroundStyle(Theme.textSecondary)
            .frame(width: size, height: size)
            .background(Theme.surface2, in: .circle)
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
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.accent)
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

struct SponsoredTag: View {
    var body: some View {
        Text("Patrocinado")
            .font(.kith(.caption2, .semibold))
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay(Capsule().strokeBorder(Theme.line))
            .accessibilityLabel("Local patrocinado")
    }
}

struct EmptyStateView: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text(message))
            .foregroundStyle(Theme.textPrimary)
    }
}

/// Lockup de marca: "Kith" con "by Nova" pequeño.
struct KithWordmark: View {
    var tinta: Color = Theme.textPrimary

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(Theme.appName)
                .font(.kithDisplay(26, .heavy, relativeTo: .title2))
            Text("by Nova")
                .font(.kithTexto(12, .medium, relativeTo: .caption))
                .opacity(0.75)
        }
        .foregroundStyle(tinta)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Kith by Nova")
    }
}
