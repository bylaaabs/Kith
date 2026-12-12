import SwiftUI

/// Avatar de "a ciegas" del pack de marca: antes del tap no hay foto.
struct BlindAvatar: View {
    var size: CGFloat = 44

    var body: some View {
        Image("AvatarCiego")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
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
            .background(Theme.accent)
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
            .foregroundStyle(selected ? Theme.onAccent : Theme.textPrimary)
            .background(selected ? Theme.accent : Theme.surface, in: .capsule)
            .overlay(Capsule().strokeBorder(selected ? .clear : Theme.lineStrong))
            .animation(Theme.muelle, value: selected)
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
        .background(Theme.accentSoft, in: .capsule)
    }
}

struct SponsoredTag: View {
    var body: some View {
        Text("Patrocinado")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay(Capsule().strokeBorder(Theme.lineStrong))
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

/// Firma de Kith dibujada con el contorno del pack, con la gota de la "i" en el azul de acción.
struct KithWordmark: View {
    var height: CGFloat = 34

    var body: some View {
        ZStack {
            KithArtwork(mark: .wordmark).fill(Theme.textPrimary)
            KithArtwork(mark: .drop).fill(Theme.accent)
        }
        .aspectRatio(976.0 / 383.0, contentMode: .fit)
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Kith")
    }
}

/// Fondo del pack (Bienvenida, Propuestas, Match, Faro, Red): rellena el espacio con recorte centrado.
struct FondoKith: View {
    enum Fondo: String { case bienvenida = "FondoBienvenida", propuestas = "FondoPropuestas", match = "FondoMatch", faro = "FondoFaro", red = "FondoRed" }
    let fondo: Fondo

    init(_ fondo: Fondo) { self.fondo = fondo }

    var body: some View {
        Color.clear
            .overlay { Image(fondo.rawValue).resizable().scaledToFill() }
            .clipped()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}
