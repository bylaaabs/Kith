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
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(usuario.nombre)
                        .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                        .foregroundStyle(Theme.noche)
                    Text([usuario.puesto, usuario.empresa, usuario.ciudad].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.kithTexto(15))
                        .foregroundStyle(Theme.pizarra)
                    let comunidades = usuario.comunidades.compactMap(ComunidadChip.texto)
                    if !comunidades.isEmpty {
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 6) {
                                ForEach(comunidades, id: \.self) { ComunidadChip(comunidad: $0) }
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(comunidades, id: \.self) { ComunidadChip(comunidad: $0) }
                            }
                        }
                        .padding(.top, 6)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Tus comunidades: \(comunidades.joined(separator: ", "))")
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.bottom, 14)
            .modifier(bloque(0))
            if !usuario.busca.isEmpty {
                fila("Busca", usuario.busca.joined(separator: " · "))
                    .modifier(bloque(iBusca))
            }
            if !usuario.ofrece.isEmpty {
                fila("Ofrece", usuario.ofrece.joined(separator: " · "))
                    .modifier(bloque(iOfrece))
            }
            if let regla = usuario.regla, !regla.isEmpty {
                fila("Cómo escribirte", regla)
                    .modifier(bloque(iRegla))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: .rect(cornerRadius: Theme.cardRadius))
    }

    private func fila(_ etiqueta: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(etiqueta).font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
            Text(texto).font(.kithTexto(16)).foregroundStyle(Theme.noche)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { Rectangle().fill(Theme.hielo).frame(height: 2) }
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

