import SwiftUI

/// Único sitio con la marca. Para rebrandear (o para que Nova lo adopte) se cambia este archivo.
enum Theme {
    static let appName = "kith"

    // Marca Kith (#57 y #67): azul Nova sobre noche; la otra persona en blanco y cielo.
    static let background = Color(hex: 0x03192E)   // noche del kit (tokens.css): más azul que #050B14
    static let surface = Color(hex: 0x0A2A47)
    static let surface2 = Color(hex: 0x123C60)
    static let line = Color(hex: 0x1F4D78)
    static let accent = Color(hex: 0x1193FF)       // azul Nova: tú y la acción. 6,2:1 sobre noche
    static let onAccent = Color(hex: 0x03192E)     // texto sobre azul: 5,6:1 (el blanco no pasa AA)
    /// Segundo lado del encaje ("lo que gana la otra persona"): cielo.
    static let accentAlt = Color(hex: 0xAAD8FF)
    static let accentDeep = Color(hex: 0x066ABD)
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
    static let textSecondary = Color(hex: 0xB4C6D9)   // bruma: 10:1 sobre noche
    /// Texto terciario: solo sobre noche o surface, nunca sobre surface2 (baja de contraste).
    static let textTertiary = Color(hex: 0x7F93AB)
    /// Fondo suave del azul (chips "Te aporta") y su texto.
    static let accentSoft = Color(hex: 0x0B3358)
    static let onAccentSoft = Color(hex: 0x7FC4FF)
    /// Línea decorativa sobre superficies claras (cartas, sobre).
    static let lineaClara = Color(hex: 0xD3E3F3)
    /// Error sobre fondo claro (6,57:1 sobre blanco).
    static let error = Color(hex: 0xB4231B)
    /// Error sobre noche (7,6:1).
    static let errorSobreNoche = Color(hex: 0xFF6B72)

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
    /// Desenfoque de todos los fondos: el texto y las tarjetas van delante, nítidos.
    static let desenfoque: CGFloat = 10
    /// Un vaivén completo (ida y vuelta) del fondo, en segundos.
    static let periodo: Double = 30
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.scenePhase) private var escena
    @Environment(\.colorSchemeContrast) private var contraste

    var body: some View {
        // El vaivén no es una animación de SwiftUI: cada fotograma calcula escala y desplazamiento a partir del
        // reloj. Así el fondo está en su sitio desde el primer fotograma, no hay fase inicial que saltar y
        // ninguna animación (la del vaivén o la de quien lo contiene) puede mover su marco o su recorte.
        // Antes, con `phaseAnimator`, el recorte exterior heredaba la animación de 15 s del vaivén: si el primer
        // tamaño no era el definitivo (la pestaña Kith al abrirse), la imagen entraba despacio desde la izquierda
        // sobre el azul liso.
        let mover = !reducir && contraste != .increased && escena == .active
        TimelineView(.animation(minimumInterval: 1 / 20, paused: !mover)) { linea in
            let t = mover ? Self.fase(linea.date) : 0.5
            Color.clear
                .overlay { imagen }
                .visualEffect { capa, geo in
                    // El margen de escala supera el desplazamiento incluso en un iPhone SE.
                    capa.scaleEffect(1.035 + 0.04 * t)
                        .offset(x: geo.size.width * 0.012 * (2 * t - 1),
                                y: geo.size.height * 0.009 * (1 - 2 * t))
                }
                .clipped()
        }
        // Azul sólido debajo: en las transiciones o al tirar del scroll nunca asoma negro.
        .background(Theme.azul700)
        .ignoresSafeArea()
        // Ninguna animación de fuera (cambio de pestaña, de paso, hojas, `withAnimation`) llega al fondo:
        // su tamaño, su posición y su recorte cambian siempre al instante.
        .transaction { $0.animation = nil; $0.disablesAnimations = true }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// 0…1 con entrada y salida suaves, igual en todas las pantallas (depende solo de la hora).
    nonisolated static func fase(_ fecha: Date) -> Double {
        let vuelta = fecha.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: periodo) / periodo
        return (1 - cos(vuelta * 2 * .pi)) / 2
    }

    /// La imagen, desenfocada una vez y compuesta en una capa opaca; solo su transformación cambia con el vaivén.
    private var imagen: some View {
        Image(fondo.rawValue)
            .resizable().scaledToFill()
            .blur(radius: fondo == .bienvenida ? Self.desenfoque : 14, opaque: true)
            .overlay {
                if fondo != .bienvenida {
                    // Atenúa las zonas de brillo detrás de los textos blancos.
                    Theme.noche.opacity(contraste == .increased ? 0.44 : 0.27)
                } else if contraste == .increased {
                    Theme.cielo.opacity(0.35)
                }
            }
            // Sin `opaque: true`: en el iPhone la capa de Metal puede tardar un fotograma en pintarse al abrir
            // una pantalla (push, hoja) y una capa opaca vacía sale negra. Así deja ver el azul de debajo.
            .drawingGroup()
    }
}

/// Entrada única con profundidad para las tarjetas. No se repite al editar el contenido.
private struct EntradaKith: ViewModifier {
    @Environment(\.accessibilityReduceMotion) var reducir
    private var estado = State(initialValue: false)
    private var visible: Bool {
        get { estado.wrappedValue }
        nonmutating set { estado.wrappedValue = newValue }
    }
    let demora: Double
    /// Para contenido con sobres: solo desplazamiento, sin opacidad (regla de CartaKith).
    let sinFundido: Bool

    func body(content: Content) -> some View {
        content
            .opacity(visible || reducir || sinFundido ? 1 : 0)
            .rotation3DEffect(.degrees(visible || reducir ? 0 : -3), axis: (x: 1, y: 0, z: 0))
            .offset(y: visible || reducir ? 0 : 9)
            .onAppear {
                if reducir { visible = true }
                else { withAnimation(.easeInOut(duration: 1.15).delay(demora)) { visible = true } }
            }
    }
}

extension View {
    func entradaKith(_ demora: Double = 0, sinFundido: Bool = false) -> some View {
        modifier(EntradaKith(demora: demora, sinFundido: sinFundido))
    }

    func kithFondo(_ fondo: KithFondo) -> some View {
        background { FondoKith(fondo: fondo) }
    }

    /// Pantalla completa (fullScreenCover) sobre el azul de Kith: el fondo de la presentación nunca es el negro
    /// del sistema, ni en el primer fotograma ni si el contenido aún no está.
    func cubiertaKith() -> some View {
        presentationBackground(Theme.azul700)
    }

    /// Alturas de una hoja. En iOS 26 una hoja más baja que la pantalla flota separada de los bordes y deja ver
    /// a los lados lo de detrás (franjas azul oscuro): ahí todas van a pantalla completa, de borde a borde.
    @ViewBuilder
    func detentesKith(_ alturas: Set<PresentationDetent>) -> some View {
        if #available(iOS 26, *) { presentationDetents([.large]) } else { presentationDetents(alturas) }
    }

    /// Hoja con el azul de Kith detrás (nunca el gris o el blanco del sistema), esquinas de la marca y asa visible.
    func kithHoja(_ fondo: KithFondo = .datos) -> some View {
        self.scrollContentBackground(.hidden)
            .presentationBackground { FondoKith(fondo: fondo) }
            .presentationCornerRadius(Theme.cardRadius)
            .presentationDragIndicator(.visible)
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

struct PrimaryButtonStyle: ButtonStyle {
    /// Sobre fondos claros (cartas, tickets) el botón es el azul de la marca con texto blanco (5,5:1);
    /// sobre noche, azul Nova con texto noche. Nada oscuro sobre lo claro.
    var sobreClaro = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(sobreClaro ? Color.white : Theme.onAccent)
            .background((sobreClaro ? Theme.azul700 : Theme.accent).opacity(isEnabled ? 1 : 0.4), in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .medium, intensity: 0.7), trigger: configuration.isPressed) { _, pulsado in pulsado }
            .contentShape(.capsule)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.textPrimary)
            .kithCristal(in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: configuration.isPressed) { _, pulsado in pulsado }
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var kithPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
    /// Botón principal sobre azul o fondo claro: noche con texto blanco.
    static var kithPrimarySobreClaro: PrimaryButtonStyle { PrimaryButtonStyle(sobreClaro: true) }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var kithSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

struct CardModifier: ViewModifier {
    var highlighted = false

    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(Theme.noche.opacity(0.72), in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius)
                    .strokeBorder(highlighted ? Theme.accent : Theme.line, lineWidth: highlighted ? 1.5 : 1)
            )
    }
}

extension View {
    func kithCard(highlighted: Bool = false) -> some View {
        modifier(CardModifier(highlighted: highlighted))
    }

    func sectionLabel() -> some View {
        font(.kith(.caption).weight(.semibold))
            .foregroundStyle(Theme.cielo)
    }

    /// Cristal líquido del sistema en iOS 26; material en iOS 17-18; sólido si se pide reducir transparencia.
    func kithGlass<S: Shape>(in shape: S) -> some View {
        modifier(KithGlass(shape: shape))
    }
}

private struct KithGlass<S: Shape>: ViewModifier {
    let shape: S
    @Environment(\.accessibilityReduceTransparency) private var solid

    @ViewBuilder func body(content: Content) -> some View {
        if solid {
            content.background(Theme.surface2, in: shape)
        } else if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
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
