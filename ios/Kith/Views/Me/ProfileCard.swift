import SwiftUI

/// Tu carta: documento blanco sobre el azul, con lo que buscas y ofreces en chips.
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
                PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 60)
                    .padding(3).overlay(Circle().strokeBorder(Theme.cielo, lineWidth: 2))
                VStack(alignment: .leading, spacing: 2) {
                    Text(usuario.nombre)
                        .font(.kithDisplay(26, .heavy, relativeTo: .title2))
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
            .padding(.bottom, 16)
            .overlay(alignment: .bottom) { Divider() }
            .modifier(bloque(0))
            if !usuario.busca.isEmpty {
                filaChips("Buscas", usuario.busca, fondo: Theme.hielo)
                    .modifier(bloque(iBusca))
            }
            if !usuario.ofrece.isEmpty {
                filaChips("Ofreces", usuario.ofrece, fondo: Theme.cieloSuave)
                    .modifier(bloque(iOfrece))
            }
            if let regla = usuario.regla, !regla.isEmpty {
                fila("Cómo escribirte", regla)
                    .modifier(bloque(iRegla))
            }
        }
        .kithTarjeta(padding: 18)
    }

    private func rotulo(_ texto: String) -> some View {
        Text(texto)
            .font(.kithTexto(13, .semibold, relativeTo: .caption))
            .foregroundStyle(Theme.azul700)
            .tracking(0.15)
            .accessibilityAddTraits(.isHeader)
    }

    private func fila(_ etiqueta: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            rotulo(etiqueta)
            Text(texto).font(.kithTexto(16)).foregroundStyle(Theme.noche)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { separador }
    }

    private func filaChips(_ etiqueta: String, _ textos: [String], fondo: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            rotulo(etiqueta)
            FlujoChips(espacio: 8) {
                ForEach(Array(textos.enumerated()), id: \.offset) { _, texto in
                    Text(texto)
                        .font(.kithTexto(15, .medium))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(fondo, in: .capsule)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { separador }
        .accessibilityElement(children: .combine)
    }

    private var separador: some View {
        Rectangle().fill(Theme.lineaClara).frame(height: 1)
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

