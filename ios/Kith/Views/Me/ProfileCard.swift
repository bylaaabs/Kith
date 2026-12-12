import SwiftUI

/// Tarjeta del perfil (Nova) con busca / ofrece.
struct ProfileCard: View {
    let usuario: Usuario
    /// Cuántos bloques se ven (cabecera, busca, ofrece, cómo escribirte). Por defecto, todos.
    var revelados = Int.max
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func numeroBloques(_ u: Usuario) -> Int {
        1 + (u.busca.isEmpty ? 0 : 1) + (u.ofrece.isEmpty ? 0 : 1) + ((u.regla ?? "").isEmpty ? 0 : 1)
    }

    var body: some View {
        let iBusca = 1
        let iOfrece = iBusca + (usuario.busca.isEmpty ? 0 : 1)
        let iRegla = iOfrece + (usuario.ofrece.isEmpty ? 0 : 1)
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(usuario.nombre).font(.kith(.headline))
                    Text([usuario.puesto, usuario.empresa, usuario.ciudad].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.kith(.subheadline))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                if usuario.novaImportado {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Theme.accent)
                        .accessibilityLabel("Importado de Nova")
                }
            }
            .modifier(bloque(0))
            if !usuario.busca.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Busca").sectionLabel()
                    Text(usuario.busca.joined(separator: " · ")).font(.kith(.callout))
                }
                .modifier(bloque(iBusca))
            }
            if !usuario.ofrece.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ofrece").sectionLabel()
                    Text(usuario.ofrece.joined(separator: " · ")).font(.kith(.callout))
                }
                .modifier(bloque(iOfrece))
            }
            if let regla = usuario.regla, !regla.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cómo escribirte").sectionLabel()
                    Text(regla).font(.kith(.callout))
                }
                .modifier(bloque(iRegla))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCard()
    }

    /// Oculto sin cambiar el alto de la tarjeta, para que la cascada no la haga saltar.
    private func bloque(_ indice: Int) -> BloqueRevelado {
        BloqueRevelado(visible: indice < revelados, desplaza: !reduceMotion)
    }
}

private struct BloqueRevelado: ViewModifier {
    let visible: Bool
    let desplaza: Bool

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || !desplaza ? 0 : 6)
    }
}

