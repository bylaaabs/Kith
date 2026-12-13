import SwiftUI

// Cristal líquido de Kith: un solo sitio para los botones y los círculos de cristal sobre el azul.
// iOS 26: `glassEffect` interactivo del sistema. iOS 17-18: material fino con filo blanco.
// «Reducir transparencia»: noche translúcida sólida con filo blanco (el texto blanco sigue pasando AA).

/// Cristal interactivo (responde al dedo en iOS 26) con filo blanco en las versiones anteriores.
private struct CristalInteractivo<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.accessibilityReduceTransparency) private var solido
    @Environment(\.cristalEnBarra) private var enBarra

    @ViewBuilder func body(content: Content) -> some View {
        if solido {
            content
                .background(Theme.noche.opacity(0.55), in: shape)
                .overlay { shape.strokeBorder(.white.opacity(0.7), lineWidth: 1) }
        } else if enBarra {
            // En la barra de navegación de iOS 26 el `glassEffect` sale cian claro y el símbolo blanco no se lee:
            // ahí el cristal es un velo blanco translúcido con filo blanco, que sobre el azul se ve igual que en las páginas.
            content
                .background(Color.white.opacity(0.16), in: shape)
                .overlay { shape.strokeBorder(.white.opacity(0.4), lineWidth: 1) }
        } else if #available(iOS 26.0, *) {
            content
                .background(Theme.velo, in: shape)
                .glassEffect(.regular.interactive(), in: shape)
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay { shape.strokeBorder(.white.opacity(0.45), lineWidth: 1) }
        }
    }
}

extension EnvironmentValues {
    /// Dentro de la barra de navegación (botones de `barraKith`).
    @Entry var cristalEnBarra = false
}

extension View {
    /// Cristal que responde al toque: para todo lo que se pulsa sobre el azul.
    func kithCristal<S: InsettableShape>(in shape: S) -> some View {
        modifier(CristalInteractivo(shape: shape))
    }
}

/// Botón secundario de página: cápsula de cristal con texto blanco, a todo el ancho.
struct BotonCristalKith: ButtonStyle {
    /// `false`: se ajusta al texto (acciones pequeñas dentro de una tarjeta).
    var ancho = true
    @Environment(\.isEnabled) private var activo
    @Environment(\.accessibilityReduceMotion) private var reducir

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .foregroundStyle(.white)
            .padding(.horizontal, ancho ? 0 : 20)
            .frame(maxWidth: ancho ? .infinity : nil, minHeight: ancho ? Theme.buttonHeight : Theme.minTouch)
            .kithCristal(in: Capsule())
            .opacity(activo ? 1 : 0.5)
            .scaleEffect(configuration.isPressed && !reducir ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}

/// Botón redondo de icono (cerrar, campana, opciones…): círculo de cristal de 44 pt con el símbolo blanco.
struct BotonRedondoKith: ButtonStyle {
    var tamano: CGFloat = Theme.minTouch
    @Environment(\.accessibilityReduceMotion) private var reducir

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline, .semibold))
            .foregroundStyle(.white)
            .frame(width: tamano, height: tamano)
            .kithCristal(in: Circle())
            .scaleEffect(configuration.isPressed && !reducir ? 0.92 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.35), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
            .contentShape(.circle)
    }
}

extension ButtonStyle where Self == BotonCristalKith {
    /// Secundario de página: cristal a todo el ancho.
    static var kithCristal: BotonCristalKith { BotonCristalKith() }
    /// Secundario pequeño: cristal ajustado al texto.
    static var kithCristalCompacto: BotonCristalKith { BotonCristalKith(ancho: false) }
}

extension ButtonStyle where Self == BotonRedondoKith {
    /// Icono en un círculo de cristal.
    static var kithRedondo: BotonRedondoKith { BotonRedondoKith() }
}

/// Sello de Kith sobre el azul: círculo de cristal blanco con el símbolo de las dos gotas en blanco.
/// Sobre fondos claros (`sobreClaro`), disco azul de la marca con el símbolo blanco.
struct SelloCristalKith: View {
    var size: CGFloat = 64
    var sobreClaro = false
    /// Escala del símbolo (0…1), para hacerlo crecer desde el centro.
    var simbolo: CGFloat = 1
    @Environment(\.accessibilityReduceTransparency) private var solido

    var body: some View {
        ZStack {
            disco
            KithArtwork(mark: .symbol)
                .fill(.white)
                .frame(width: size * 0.5, height: size * 0.53)
                .shadow(color: Theme.noche.opacity(sobreClaro ? 0.18 : 0.25), radius: size * 0.04, y: size * 0.02)
                .scaleEffect(max(simbolo, 0.001))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var disco: some View {
        if sobreClaro {
            Circle()
                .fill(LinearGradient(colors: [Theme.accent, Theme.azul700], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay { Circle().strokeBorder(.white.opacity(0.55), lineWidth: max(1, size * 0.03)) }
        } else if solido {
            Circle().fill(Theme.noche.opacity(0.45))
                .overlay { Circle().strokeBorder(.white.opacity(0.8), lineWidth: max(1, size * 0.025)) }
        } else {
            Circle()
                // Cristal azulado (sin material del sistema: en oscuro se veía gris).
                .fill(LinearGradient(colors: [Theme.cielo.opacity(0.62), Theme.accent.opacity(0.38), Theme.azul700.opacity(0.45)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay {
                    // Brillo arriba a la izquierda, como la luz sobre una gota.
                    Ellipse()
                        .fill(LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0)], startPoint: .top, endPoint: .bottom))
                        .frame(width: size * 0.55, height: size * 0.3)
                        .offset(x: -size * 0.12, y: -size * 0.27)
                        .blendMode(.plusLighter)
                }
                .clipShape(Circle())
                .overlay {
                    Circle().strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.95), .white.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: max(1, size * 0.025))
                }
                .shadow(color: Theme.noche.opacity(0.18), radius: size * 0.12, y: size * 0.06)
        }
    }
}

#Preview("Cristal") {
    VStack(spacing: 20) {
        SelloCristalKith(size: 96)
        HStack { SelloCristalKith(size: 64); SelloCristalKith(size: 64, sobreClaro: true) }
        Button("Ver cómo funciona") {}.buttonStyle(.kithCristal)
        Button("Probar") {}.buttonStyle(.kithCristalCompacto)
        Button { } label: { Image(systemName: "xmark") }.buttonStyle(.kithRedondo)
    }
    .padding()
    .kithFondo(.red)
}
