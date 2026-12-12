import SwiftUI

/// Tokens que la guía visual pide y que `Theme.swift` aún no tiene (la rama de Ángel los añade).
/// Mientras tanto viven aquí, con los mismos nombres que en su `theme.swift`, para sustituirlos por `Theme.*`
/// con un buscar y reemplazar cuando entre. Lo que ya existe en Theme se lee de Theme.
enum Red {
    // Existentes en Theme: se siguen leyendo de ahí (cambian solos con el rebrand).
    static let fondo = Theme.background
    static let tarjeta = Theme.surface
    static let capa = Theme.surface2
    static let accion = Theme.accent
    static let sobreAccion = Theme.onAccent
    static let texto = Theme.textPrimary
    static let textoSecundario = Theme.textSecondary

    // Pendientes de Theme (valores de la guía de Ángel, issue #57).
    /// Chip "Te aporta": fondo y texto.
    static let accentSoft = Color(hex: 0x0B2440)
    static let sobreAccentSoft = Color(hex: 0x7FC4FF)
    /// La otra persona y lo compartido, en blanco.
    static let otro = Color(hex: 0xF2F7FD)
    /// Chip "Le aportas": fondo y texto.
    static let otroSoft = Color(hex: 0x16263C)
    static let textoTerciario = Color(hex: 0x7F93AB)

    // Tipografía con estilos de texto para que escale con Dynamic Type.
    // Cuando entre Allo se cambia solo aquí.
    static let titular = Font.system(.title2, design: .rounded, weight: .bold)
    static let titularPantalla = Font.system(.title, design: .rounded, weight: .bold)
    static let cuerpo = Font.system(.body)
    static let secundario = Font.system(.subheadline)
    static let rotulo = Font.system(.footnote, weight: .semibold)
}

/// Aparición escalonada: opacidad y subida de 16 pt, 50 ms entre elementos. Con Reducir movimiento, solo fundido.
struct AparicionEscalonada: ViewModifier {
    let indice: Int
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || reducirMovimiento ? 0 : 16)
            .onAppear {
                withAnimation(reducirMovimiento
                    ? .easeIn(duration: 0.2)
                    : .smooth(duration: 0.5).delay(0.05 * Double(indice))) {
                    visible = true
                }
            }
    }
}

extension View {
    func aparicion(_ indice: Int) -> some View { modifier(AparicionEscalonada(indice: indice)) }
}
