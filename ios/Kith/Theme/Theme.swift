import SwiftUI

/// Único sitio con la marca Kith.
enum Theme {
    static let appName = "kith"

    // Marca Kith (#57 y #67): azul Nova sobre noche; la otra persona en blanco y cielo.
    /// Noche del kit (tokens.css). Ya no es el fondo de la app: la raíz es azul.
    static let background = noche
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    static let surface = Color(hex: 0x0A2A47)
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    static let surface2 = Color(hex: 0x123C60)
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    static let line = Color(hex: 0x1F4D78)
    static let accent = Color(hex: 0x1193FF)       // azul Nova: tú y la acción. 6,2:1 sobre noche
    static let onAccent = Color(hex: 0x03192E)     // texto sobre azul: 5,6:1 (el blanco no pasa AA)
    /// Segundo lado del encaje ("lo que gana la otra persona"): cielo.
    static let accentAlt = cielo
    static let accentDeep = azul700
    static let noche = Color(hex: 0x03192E)
    static let cielo = Color(hex: 0xAAD8FF)
    // Nombres del tema de Antonio (ronda 3), que usan sus pantallas.
    static let azul = accent
    static let azul700 = Color(hex: 0x066ABD)
    static let hielo = Color(hex: 0xE4F0FB)
    static let niebla = Color(hex: 0xF6F8FB)
    static let pizarra = Color(hex: 0x4A5F75)
    static let bruma = Color(hex: 0xB4C6D9)
    /// Borde de campos sobre blanco (3,37:1).
    static let lineaFuerte = Color(hex: 0x7A8EA3)
    /// Colores de los avatares a ciegas: tonos del mismo azul.
    static let blindPalette: [Color] = [
        accent, Color(hex: 0x5FB4FF), cielo, Color(hex: 0x0B6FC4), Color(hex: 0x2E9BFF), Color(hex: 0x7FC4FF), accentDeep,
    ]
    static let textPrimary = Color.white
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    static let textSecondary = bruma   // 10:1 sobre noche
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    /// Texto terciario: solo sobre noche o surface, nunca sobre surface2 (baja de contraste).
    static let textTertiary = Color(hex: 0x7F93AB)
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    /// Fondo suave del azul (chips "Te aporta").
    static let accentSoft = Color(hex: 0x0B3358)
    /// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.
    static let onAccentSoft = Color(hex: 0x7FC4FF)
    /// Línea decorativa sobre superficies claras (cartas, sobre).
    static let lineaClara = Color(hex: 0xD3E3F3)
    /// Error sobre fondo claro (6,57:1 sobre blanco).
    static let error = Color(hex: 0xB4231B)
    /// Error sobre noche (7,6:1).
    static let errorSobreNoche = Color(hex: 0xFF6B72)

    // MARK: Sobre azul (FondoKith)
    /// Contenido sobre FondoKith (#1193FF). El blanco da ~3,2:1: titulares y texto ≥17 pt semibold.
    static let sobreAzul = Color.white
    /// Texto secundario sobre azul: solo .semibold o más y ≥15 pt.
    static let sobreAzulSuave = Color.white.opacity(0.88)
    /// Relleno de chip o tarjeta de cristal en el fallback sin glassEffect.
    static let cristalSobreAzul = Color.white.opacity(0.16)
    static let cristalSobreAzulFuerte = Color.white.opacity(0.26)
    /// Único borde permitido sobre azul (ya no se usa `line` navy).
    static let lineaSobreAzul = Color.white.opacity(0.32)
    /// Velo para texto pequeño o sombra suave sobre azul.
    static let veloNoche = noche.opacity(0.22)
    /// Pestaña activa y tinta de controles sobre azul.
    static let tintaSobreAzul = Color.white
    /// Relleno sólido cuando se pide Reducir transparencia: azul profundo, 4,9:1 con blanco.
    static let cristalSolido = azul700

    // MARK: Movimiento
    /// Curvas únicas de la app: cada vista las lee de aquí en vez de inventar muelles.
    enum Movimiento {
        /// Hundir y soltar.
        static let pulsar = Animation.spring(duration: 0.28, bounce: 0.25)
        /// Aparecer (escalonado de `escalon` s).
        static let entrar = Animation.spring(duration: 0.5, bounce: 0.15)
        /// Tier B: la tarjeta aterriza, aceptar.
        static let aterriza = Animation.spring(duration: 0.35, bounce: 0.2)
        /// Tier S/A: revelar.
        static let pico = Animation.spring(duration: 0.55, bounce: 0.3)
        /// Sustituto con Reducir movimiento.
        static let fundir = Animation.easeInOut(duration: 0.2)
        /// Paso del escalonado.
        static let escalon: Double = 0.06
    }

    static let margin: CGFloat = 20
    static let buttonHeight: CGFloat = 52
    static let minTouch: CGFloat = 44
    static let cornerRadius: CGFloat = 18
    static let cardRadius: CGFloat = 28
}

/// Fondos con la marca (kit de Antonio, #57). Rellenan la pantalla y quedan detrás del contenido.
enum KithFondo: String {
    case bienvenida = "FondoBienvenida"
    case datos = "FondoDatos"
    case propuestas = "FondoPropuestas"
    case match = "FondoMatch"
    case faro = "FondoFaro"
    case red = "FondoRed"
}

/// Mantiene la imagen fuera del cálculo de tamaño del contenido y de los gestos.
struct FondoKith: View {
    let fondo: KithFondo
    /// Desenfoque por fondo: poco, para que se vean las burbujas; algo más en formularios.
    static func desenfoque(_ f: KithFondo) -> CGFloat { f == .datos ? 7 : 5 }
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.scenePhase) private var escena
    @Environment(\.colorSchemeContrast) private var contraste

    var body: some View {
        GeometryReader { geo in
            if reducir || contraste == .increased {
                Image(fondo.rawValue)
                    .resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .blur(radius: Self.desenfoque(fondo), opaque: true)
                    .clipped()
                    // Más contraste: oscurece el azul (el blanco sube a ~5:1).
                    .overlay { if contraste == .increased { Theme.noche.opacity(0.35) } }
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: escena != .active)) { tick in
                    let seconds = tick.date.timeIntervalSinceReferenceDate
                    let ciclo = 60.0
                    let phase = Float(seconds.truncatingRemainder(dividingBy: ciclo) / ciclo) * 2 * .pi
                    Theme.accent.colorEffect(ShaderLibrary.cristalKith(
                        .float2(geo.size), .float(phase), .float(indice)))
                        .blur(radius: Self.desenfoque(fondo), opaque: true)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var indice: Float {
        switch fondo {
        case .bienvenida: 0
        case .propuestas: 1
        case .match: 2
        case .faro: 3
        case .red: 4
        case .datos: 5
        }
    }
}

/// Entrada única con profundidad para las tarjetas. No se repite al editar el contenido.
private struct EntradaKith: ViewModifier {
    @Environment(\.accessibilityReduceMotion) var reducir
    @State private var visible = false
    let demora: Double

    func body(content: Content) -> some View {
        content
            .opacity(visible || reducir ? 1 : 0)
            .rotation3DEffect(.degrees(visible || reducir ? 0 : -3), axis: (x: 1, y: 0, z: 0))
            .offset(y: visible || reducir ? 0 : 9)
            .onAppear {
                if reducir { visible = true }
                else { withAnimation(Theme.Movimiento.entrar.delay(demora)) { visible = true } }
            }
    }
}

extension Animation {
    /// Con Reducir movimiento, cualquier muelle se convierte en un fundido de 0,2 s.
    static func kith(_ a: Animation, reducir: Bool) -> Animation { reducir ? Theme.Movimiento.fundir : a }
}

extension View {
    func entradaKith(_ demora: Double = 0) -> some View {
        modifier(EntradaKith(demora: demora))
    }

    func kithFondo(_ fondo: KithFondo) -> some View {
        background { FondoKith(fondo: fondo) }
    }
}

/// Allo (Josh Puckett, OFL) en toda la app, con Dynamic Type.
extension Font {
    static func kith(_ style: Font.TextStyle, _ peso: Font.Weight? = nil) -> Font {
        let (size, weight): (CGFloat, Font.Weight) = switch style {
        case .largeTitle: (34, .heavy)
        case .title: (28, .heavy)
        case .title2: (22, .bold)
        case .title3: (20, .bold)
        case .headline: (17, .semibold)
        case .subheadline: (15, .regular)
        case .callout: (16, .regular)
        case .footnote: (13, .regular)
        case .caption: (12, .regular)
        case .caption2: (11, .regular)
        default: (17, .regular)
        }
        return .custom("Allo", size: size, relativeTo: style).weight(peso ?? weight)
    }

    /// API de las pantallas de Antonio: titulares, texto y datos, todo en Allo (sin monoespaciada).
    static func kithDisplay(_ size: CGFloat, _ weight: Font.Weight = .heavy, relativeTo: Font.TextStyle = .title) -> Font {
        .custom("Allo", size: size, relativeTo: relativeTo).weight(weight)
    }
    static func kithTexto(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo: Font.TextStyle = .body) -> Font {
        .custom("Allo", size: size, relativeTo: relativeTo).weight(weight)
    }
    /// Cifras y datos: Allo con cifras tabulares (antes Martian Mono).
    static func kithDato(_ size: CGFloat, _ weight: Font.Weight = .medium, relativeTo: Font.TextStyle = .body) -> Font {
        .custom("Allo", size: size, relativeTo: relativeTo).weight(weight).monospacedDigit()
    }

    static func kith(size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("Allo", size: size, relativeTo: style).weight(weight)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

/// Botón principal de la marca. Tres variantes según lo que haya debajo.
struct PrimaryButtonStyle: ButtonStyle {
    enum Variante {
        /// Blanco con texto noche (~16:1): la acción principal sobre FondoKith.
        case blanco
        /// Noche con texto blanco: sobre hielo o superficies blancas.
        case noche
        /// Azul con texto noche: solo sobre hojas noche (encuentro).
        case azul
    }

    var variante: Variante = .blanco
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reducir

    init(variante: Variante = .blanco) { self.variante = variante }

    /// Compatibilidad: `sobreClaro: true` es la variante noche.
    init(sobreClaro: Bool) { self.variante = sobreClaro ? .noche : .blanco }

    private var relleno: Color {
        switch variante {
        case .blanco: Color.white
        case .noche: Theme.noche
        case .azul: Theme.accent
        }
    }

    private var texto: Color {
        switch variante {
        case .blanco, .azul: Theme.noche
        case .noche: Color.white
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .padding(.horizontal, 20)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(texto)
            .background(relleno, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed && !reducir ? 0.97 : 1)
            .animation(Theme.Movimiento.pulsar, value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in pulsado }
    }
}

/// Botón secundario: cristal sobre el azul con texto blanco, sin borde navy.
struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reducir

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .padding(.horizontal, 20)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.sobreAzul)
            .kithGlass(in: Capsule())
            .contentShape(.capsule)
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed && !reducir ? 0.97 : 1)
            .animation(Theme.Movimiento.pulsar, value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in pulsado }
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    /// Acción principal sobre FondoKith: cápsula blanca con texto noche.
    static var kithPrimary: PrimaryButtonStyle { PrimaryButtonStyle(variante: .blanco) }
    /// Botón principal sobre hielo o fondo blanco: noche con texto blanco.
    static var kithPrimarySobreClaro: PrimaryButtonStyle { PrimaryButtonStyle(variante: .noche) }
    /// Botón principal sobre hojas noche (encuentro): azul con texto noche.
    static var kithPrimarySobreNoche: PrimaryButtonStyle { PrimaryButtonStyle(variante: .azul) }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var kithSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

/// Tarjeta de cristal sobre el azul: sin relleno oscuro ni bordes navy.
struct CardModifier: ViewModifier {
    var highlighted = false

    func body(content: Content) -> some View {
        content
            .padding(18)
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .overlay {
                if highlighted {
                    RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                        .strokeBorder(Theme.sobreAzul.opacity(0.9), lineWidth: 1.5)
                }
            }
            .foregroundStyle(Theme.sobreAzul)
    }
}

extension View {
    func kithCard(highlighted: Bool = false) -> some View {
        modifier(CardModifier(highlighted: highlighted))
    }

    func sectionLabel() -> some View {
        font(.kith(.footnote, .bold))
            .foregroundStyle(Theme.sobreAzulSuave)
    }

    /// Cristal líquido del sistema en iOS 26; material en iOS 17-18; azul profundo sólido si se pide reducir transparencia.
    /// `tinte`: pásale `Theme.veloNoche` cuando encima va texto de menos de 17 pt.
    func kithGlass<S: Shape>(in shape: S, tinte: Color? = nil) -> some View {
        modifier(KithGlass(shape: shape, tinte: tinte))
    }
}

private struct KithGlass<S: Shape>: ViewModifier {
    let shape: S
    var tinte: Color?
    @Environment(\.accessibilityReduceTransparency) private var solid

    @ViewBuilder func body(content: Content) -> some View {
        if solid {
            content.background(Theme.cristalSolido, in: shape)
        } else if #available(iOS 26.0, *) {
            if let tinte {
                content.glassEffect(.regular.tint(tinte).interactive(false), in: shape)
            } else {
                content.glassEffect(.regular.interactive(false), in: shape)
            }
        } else {
            content
                .background { if let tinte { shape.fill(tinte) } }
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.stroke(Theme.lineaSobreAzul, lineWidth: 0.5))
        }
    }
}

// MARK: - Tarjetas y filas sobre el azul (Tus kith, Presentaciones y Yo)

extension Theme {
    /// Velo bajo el cristal para que el texto blanco pequeño llegue a AA sobre el azul.
    static let velo = noche.opacity(0.22)
    /// Texto secundario sobre azul o cristal (usar siempre en semibold).
    static let blancoSuave = Color.white.opacity(0.88)
    /// Relleno suave de "lo que ofreces" en tarjetas blancas.
    static let cieloSuave = cielo.opacity(0.45)
}

extension View {
    /// Documento sobre el azul: blanco 0,94, esquinas continuas, sombra de marca y sin trazo.
    func kithTarjeta(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))
            .shadow(color: Theme.noche.opacity(0.10), radius: 16, y: 6)
    }

    /// Fila de lista sobre el azul: velo + cristal, texto blanco.
    func kithFila(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.velo, in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}

// MARK: - Movimiento (Quedadas)

/// Curvas de la marca: B para lo que aterriza, A (pico) solo para el momento cumbre.
enum Movimiento {
    /// Tier B: aterriza una tarjeta.
    static let llegada = Animation.spring(duration: 0.35, bounce: 0.2)
    /// Tier A: sello de confirmada.
    static let pico = Animation.spring(duration: 0.45, bounce: 0.3)
    /// Con «Reducir movimiento».
    static let fundido = Animation.easeInOut(duration: 0.2)
    static let cambio = Animation.snappy(duration: 0.3)
}
