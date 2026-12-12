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
            .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.accent.gradient)
    }
}

struct Chip: View {
    let text: String
    var selected = false

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 16)
            .frame(minHeight: Theme.minTouch)
            .foregroundStyle(selected ? Color.black : Theme.textPrimary)
            .background(selected ? Color.white : Theme.surface, in: .capsule)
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
        .font(.footnote.weight(.medium))
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.accent.opacity(0.14), in: .capsule)
    }
}

struct SponsoredTag: View {
    var body: some View {
        Text("Patrocinado")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay(Capsule().strokeBorder(Theme.line))
            .accessibilityLabel("Local patrocinado")
    }
}

/// Aviso fijo cuando la app funciona con datos de ejemplo.
struct DemoBanner: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if app.demoMode {
            Label(app.demoAutomatico ? "Sin servidor: modo demo con datos de ejemplo" : "Modo demo",
                  systemImage: "theatermasks")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.surface, in: .rect(cornerRadius: 12))
        }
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

struct KithWordmark: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "circle.circle")
                .foregroundStyle(Theme.accent)
            Text(Theme.appName)
                .font(.title3.weight(.bold))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Kith")
    }
}
