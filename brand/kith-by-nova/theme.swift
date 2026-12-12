import SwiftUI

/// Kith · tema v1 (12 dic 2026). Sustituye a ios/Kith/Theme/Theme.swift.
/// Dos versiones de la misma marca: cambia `marca` y la app entera cambia.
/// - .propia: Kith en azul (#1193FF) y blanco sobre noche azulada.
/// - .nova:   Kith by Nova, con la base de Nova (negro, grises y teal #0EB0A4).
/// Mismos valores que brand/kith-by-nova/tokens.css. Letra: SF Pro / SF Pro Rounded del sistema en la app (ver direcciones.html).
enum Marca { case propia, nova }

enum Theme {
    static let marca: Marca = .nova
    static let appName = "Kith"

    private static func pick(_ propia: UInt32, _ nova: UInt32) -> Color {
        Color(hex: marca == .nova ? nova : propia)
    }

    // Fondo y superficies
    static var background: Color { pick(0x050B14, 0x000000) }
    static var surface: Color { pick(0x0E1A2B, 0x131C24) }    // tarjetas
    static var surface2: Color { pick(0x16263C, 0x212E38) }   // capas encima, pulsado
    static var line: Color { pick(0x16263C, 0x212E38) }
    static var lineStrong: Color { pick(0x22364F, 0x2F3F4C) }

    // Los dos lados del encaje
    static var accent: Color { pick(0x1193FF, 0x0EB0A4) }      // tú y la acción · 6,2:1 / 7,8:1 sobre el fondo
    static var onAccent: Color { pick(0x021325, 0x000000) }    // texto sobre el acento · 5,9:1 / 7,8:1
    static var accentSoft: Color { pick(0x0B2440, 0x0E2E2B) }  // chips "Te aporta"
    static var accentAlt: Color { pick(0xF2F7FD, 0xF6F8FB) }   // la otra persona, en blanco
    static var accentAltSoft: Color { pick(0x16263C, 0x212E38) } // chips "Le aportas"
    static var encaje: Color { pick(0xF2F7FD, 0xF6F8FB) }      // lo compartido

    /// Faros: el color compartido para encontrarse en el bar.
    static var faro: [Color] {
        (marca == .nova
            ? [0x0EB0A4, 0x57CBC3, 0xF6F8FB, 0x00857B, 0x96DED9]
            : [0x1193FF, 0x7FC4FF, 0xF2F7FD, 0x0B6FC4, 0xB9DCFF]).map { Color(hex: $0) }
    }
    static var blindPalette: [Color] { faro }

    static var textPrimary: Color { pick(0xF2F7FD, 0xF6F8FB) }
    static var textSecondary: Color { pick(0xA9BCD3, 0xB3C1CC) }
    static var textTertiary: Color { pick(0x7F93AB, 0x85939F) }  // no sobre surface2

    // Medidas (iguales en las dos versiones)
    static let margin: CGFloat = 20
    static let buttonHeight: CGFloat = 50
    static let minTouch: CGFloat = 44
    static let controlRadius: CGFloat = 10
    static let cornerRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20

    // Tipografía
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: marca == .propia ? .rounded : .default) }
    static func body(_ size: CGFloat = 17) -> Font { .system(size: size) }
    static func data(_ size: CGFloat) -> Font { .system(size: size, weight: .medium, design: .rounded).monospacedDigit() }

    // Movimiento
    static let encajeMotion = Animation.timingCurve(0.2, 0.9, 0.1, 1, duration: 0.72)
    static let estadoMotion = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.24)
}
