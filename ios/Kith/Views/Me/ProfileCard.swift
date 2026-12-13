import SwiftUI

/// La identidad y la actividad quedan fuera de la carta que se usa en los cafés.
struct IdentidadPerfil: View {
    let usuario: Usuario

    var body: some View {
        VStack(spacing: 8) {
            PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 92)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .padding(4)
                .overlay {
                    Circle().strokeBorder(
                        LinearGradient(colors: [.white, .white.opacity(0.35), .white],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 2
                    )
                }
                .shadow(color: Theme.noche.opacity(0.12), radius: 12, y: 6)
                .padding(.bottom, 4)
            Text(usuario.nombre)
                .font(.kithDisplay(30, .heavy, relativeTo: .title))
                .accessibilityAddTraits(.isHeader)
            let rol = [usuario.puesto, usuario.empresa].filter { !$0.isEmpty }.joined(separator: " · ")
            if !rol.isEmpty {
                Text(rol).font(.kithTexto(17, .semibold))
            }
            if !usuario.ciudad.isEmpty {
                Label(usuario.ciudad, systemImage: "mappin")
                    .font(.kith(.subheadline, .medium))
                    .foregroundStyle(Theme.blancoSuave)
            }
            let comunidades = usuario.comunidades.compactMap(ComunidadChip.texto)
            if !comunidades.isEmpty {
                FlujoChips(espacio: 6) {
                    ForEach(comunidades, id: \.self) { ComunidadChip(comunidad: $0, sobreAzul: true) }
                }
                .padding(.top, 4)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Tus comunidades: \(comunidades.joined(separator: ", "))")
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

/// Resumen legible también con respuestas largas o texto de accesibilidad.
struct ProfileCard: View {
    let usuario: Usuario

    private struct Apartado: Identifiable {
        let titulo: LocalizedStringKey
        let icono: String
        let textos: [String]
        var id: String { icono }
    }

    private var apartados: [Apartado] {
        let regla = usuario.regla?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return [
            Apartado(titulo: "Busco", icono: "magnifyingglass", textos: usuario.busca),
            Apartado(titulo: "Puedo ayudar con", icono: "hand.raised", textos: usuario.ofrece),
            Apartado(titulo: "Cómo escribirme", icono: "bubble.left", textos: regla.isEmpty ? [] : [regla])
        ].filter { !$0.textos.isEmpty }
    }

    var body: some View {
        let bloques = apartados
        if !bloques.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(bloques) { bloque in
                    if bloque.id != bloques.first?.id {
                        Divider().overlay(Color.white.opacity(0.22))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Label(bloque.titulo, systemImage: bloque.icono)
                            .font(.kith(.headline, .bold))
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array(bloque.textos.enumerated()), id: \.offset) { _, texto in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                if bloque.textos.count > 1 {
                                    Text("•").accessibilityHidden(true)
                                }
                                Text(texto)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .font(.kithTexto(16, .medium))
                            .foregroundStyle(Theme.blancoSuave)
                        }
                    }
                }
            }
            .kithFila(padding: 20)
        }
    }
}
