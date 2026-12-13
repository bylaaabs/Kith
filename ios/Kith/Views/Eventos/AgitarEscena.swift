import CoreHaptics
import SwiftUI

/// La escena de agitar: el iPhone que tiembla con física (oscilador amortiguado), ondas de cristal que salen
/// mientras se busca, gotas de Kith que saltan con cada agitado y, al haber pareja, dos gotas que se atraen,
/// chocan con un estallido y se funden en el símbolo de Kith («Se funden»). Todo en blanco y cristal sobre el azul.
/// Cada fotograma se calcula a partir del reloj (TimelineView + Canvas): va a 60/120 fps sin estado que animar.
/// Con «Reducir movimiento», el icono quieto y fundidos suaves.
struct AgitarEscena: View {
    enum Fase: Equatable { case reposo, buscando, nadie, match }

    let fase: Fase
    /// Sube con cada agitado: un golpe de física y un chorro de gotas.
    let golpes: Int
    var alto: CGFloat = 230
    /// Tamaño de todo (1 en una tarjeta; más a pantalla completa, donde las ondas salen por los bordes).
    var escala: CGFloat = 1

    @Environment(\.accessibilityReduceMotion) private var reducir
    @State private var tGolpe: Date = .distantPast
    @State private var tFase: Date = .now
    /// La fase que se pinta: cambia a la vez que `tFase`, así el primer fotograma de una fase nueva empieza en 0
    /// (si no, el match saltaba directo a la fusión con el reloj de la fase anterior).
    @State private var vista: Fase?
    @State private var haptica = HapticaAgitar()

    var body: some View {
        Group {
            if reducir { estatica } else { animada }
        }
        .frame(maxWidth: .infinity)
        .frame(height: alto)
        .onChange(of: golpes) { _, _ in tGolpe = .now }
        .onChange(of: fase) { _, nueva in
            tFase = .now
            vista = nueva
            switch nueva {
            case .match: haptica.match(reducir: reducir)
            case .nadie: haptica.nadie()
            default: break
            }
        }
        .onAppear {
            haptica.preparar()
            if golpes > 0 { tGolpe = .now }
        }
        .onDisappear { haptica.parar() }
        .accessibilityHidden(true)
    }

    // MARK: - Con movimiento

    private var actual: Fase { vista ?? fase }

    private var animada: some View {
        TimelineView(.animation) { linea in
            let ahora = linea.date
            let dg = ahora.timeIntervalSince(tGolpe)
            let df = ahora.timeIntervalSince(tFase)
            let reloj = ahora.timeIntervalSinceReferenceDate
            ZStack {
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    // Se dibuja a escala alrededor del centro: vectorial, nítido a cualquier tamaño.
                    ctx.translateBy(x: c.x, y: c.y)
                    ctx.scaleBy(x: escala, y: escala)
                    ctx.translateBy(x: -c.x, y: -c.y)
                    if actual == .buscando { EscenaDibujo.ondas(&ctx, centro: c, t: df) }
                    if actual == .reposo { EscenaDibujo.respirar(&ctx, centro: c, reloj: reloj) }
                    EscenaDibujo.onda(&ctx, centro: c, t: dg, radio0: 58, radio1: 150, dur: 0.7)
                    EscenaDibujo.gotas(&ctx, centro: c, t: dg, semilla: golpes, n: 16, fuerza: 260)
                    if actual == .match {
                        let choque = df - Self.choque
                        EscenaDibujo.destello(&ctx, centro: c, t: choque)
                        EscenaDibujo.onda(&ctx, centro: c, t: choque, radio0: 30, radio1: 190, dur: 0.9)
                        EscenaDibujo.onda(&ctx, centro: c, t: choque - 0.12, radio0: 30, radio1: 150, dur: 0.8)
                        EscenaDibujo.gotas(&ctx, centro: c, t: choque, semilla: 7_919 + golpes, n: 28, fuerza: 330)
                    }
                }
                if actual == .match {
                    fusion(df)
                } else {
                    telefono(dg: dg, df: df, reloj: reloj)
                        .transition(.opacity)
                }
            }
        }
    }

    /// Instante en que las dos gotas chocan (desde que llega el match).
    static let choque: TimeInterval = 0.8

    /// El iPhone en su círculo de cristal: un golpe amortiguado por agitado, un temblor suave mientras busca
    /// y, en reposo, un pequeño «agítame» cada 2,6 s.
    private func telefono(dg: TimeInterval, df: TimeInterval, reloj: TimeInterval) -> some View {
        var angulo = Fisica.golpe(t: dg, amplitud: 22, hz: 6.5, amortiguo: 5.5)
        var dx = Fisica.golpe(t: dg, amplitud: 9, hz: 6.5, amortiguo: 5.5, fase: 0.6)
        switch actual {
        case .buscando:
            angulo += 6 * sin(reloj * 2 * .pi * 3.2) * (0.6 + 0.4 * sin(reloj * 2.1))
        case .reposo:
            let ciclo = reloj.truncatingRemainder(dividingBy: 2.6)
            angulo += Fisica.golpe(t: ciclo, amplitud: 9, hz: 7, amortiguo: 7)
            dx += Fisica.golpe(t: ciclo, amplitud: 3, hz: 7, amortiguo: 7, fase: 0.6)
        case .nadie:
            // Se queda quieto poco a poco: un último balanceo lento.
            angulo += Fisica.golpe(t: df, amplitud: 8, hz: 1.6, amortiguo: 2.6)
        case .match: break
        }
        let latido = actual == .buscando ? 1 + 0.035 * sin(reloj * 2 * .pi * 1.1) : 1
        return Image(systemName: "iphone.gen3")
            .font(.system(size: 58 * escala, weight: .regular))
            .foregroundStyle(.white)
            .rotationEffect(.degrees(angulo), anchor: .bottom)
            .offset(x: dx * escala)
            .frame(width: 124 * escala, height: 124 * escala)
            .kithGlass(in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.55), lineWidth: 1))
            .scaleEffect(latido)
    }

    /// Las dos gotas se atraen (aceleran al acercarse), chocan y se funden en el símbolo de Kith.
    private func fusion(_ t: TimeInterval) -> some View {
        let p = min(max(t / Self.choque, 0), 1)
        let atraccion = p * p * p // cada vez más deprisa, como dos imanes
        let separacion = (128 * (1 - atraccion) + 16) * escala
        let arco = -26 * sin(p * .pi) * escala
        let tras = t - Self.choque
        let simbolo = Fisica.muelle(t: tras, rigidez: 170, amortiguo: 11)
        let flota = tras > 0 ? 4 * sin(tras * 2.2) : 0
        return ZStack {
            if tras < 0.25 {
                ForEach([-1.0, 1.0], id: \.self) { lado in
                    GotaCristal(tamano: 58 * escala)
                        .rotationEffect(.degrees(lado * 25 * (1 - p)))
                        .offset(x: lado * separacion, y: arco)
                        .opacity(tras > 0 ? max(0, 1 - tras / 0.25) : 1)
                }
            }
            if tras > 0 {
                Image("SimboloCristal")
                    .resizable().scaledToFit()
                    .frame(height: 150 * escala)
                    .rotationEffect(.degrees(-38 + 8 * (1 - simbolo)))
                    .scaleEffect(0.35 + 0.65 * simbolo)
                    .opacity(min(1, tras / 0.18))
                    .shadow(color: Theme.cielo.opacity(0.8), radius: (18 + 8 * sin(tras * 3)) * escala, y: 0)
                    .offset(y: flota * escala)
            }
        }
    }

    // MARK: - Sin movimiento

    @ViewBuilder
    private var estatica: some View {
        if actual == .match {
            Image("SimboloCristal")
                .resizable().scaledToFit()
                .frame(height: 140 * escala)
                .rotationEffect(.degrees(-38))
                .transition(.opacity)
        } else {
            Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                .font(.system(size: 58 * escala))
                .foregroundStyle(.white)
                .frame(width: 124 * escala, height: 124 * escala)
                .kithGlass(in: Circle())
                .opacity(actual == .buscando ? 0.85 : 1)
                .transition(.opacity)
        }
    }
}

/// Una gota de cristal de Kith (las dos mitades del símbolo antes de fundirse).
private struct GotaCristal: View {
    let tamano: CGFloat

    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [.white, Theme.cielo, Theme.accent, Theme.azul700],
                                 center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: tamano * 0.7))
            .overlay(Circle().strokeBorder(.white.opacity(0.7), lineWidth: 1.2))
            .overlay(alignment: .topLeading) {
                Ellipse().fill(.white.opacity(0.85))
                    .frame(width: tamano * 0.28, height: tamano * 0.16)
                    .rotationEffect(.degrees(-30))
                    .offset(x: tamano * 0.16, y: tamano * 0.14)
            }
            .frame(width: tamano, height: tamano)
            .shadow(color: Theme.noche.opacity(0.35), radius: 8, y: 4)
    }
}

/// Física de la escena: solo funciones del tiempo, para que cada fotograma sea independiente.
nonisolated enum Fisica {
    /// Oscilador amortiguado tras un impulso: 0 antes del golpe y tras ~1,5 s.
    static func golpe(t: TimeInterval, amplitud: Double, hz: Double, amortiguo: Double, fase: Double = 0) -> Double {
        guard t >= 0, t < 1.6 else { return 0 }
        return amplitud * exp(-amortiguo * t) * sin(2 * .pi * hz * t + fase)
    }

    /// Respuesta de un muelle de 0 a 1 (con rebote), 0 antes de empezar.
    static func muelle(t: TimeInterval, rigidez: Double, amortiguo: Double) -> Double {
        guard t > 0 else { return 0 }
        let w0 = sqrt(rigidez), z = amortiguo / (2 * w0)
        guard z < 1 else { return 1 - exp(-w0 * t) * (1 + w0 * t) }
        let wd = w0 * sqrt(1 - z * z)
        return 1 - exp(-z * w0 * t) * (cos(wd * t) + (z * w0 / wd) * sin(wd * t))
    }

    /// Aleatorio estable a partir de una semilla (las gotas de un golpe salen igual en cada fotograma).
    static func azar(_ semilla: Int, _ i: Int) -> Double {
        var x = UInt64(bitPattern: Int64(semilla &* 73_856_093 ^ i &* 19_349_663)) &+ 0x9E37_79B9_7F4A_7C15
        x = (x ^ (x >> 30)) &* 0xBF58_476D_1CE4_E5B9
        x = (x ^ (x >> 27)) &* 0x94D0_49BB_1331_11EB
        x ^= x >> 31
        return Double(x % 10_000) / 10_000
    }
}

/// Lo que se pinta en el Canvas: ondas, gotas y destello, en blanco y cristal.
private enum EscenaDibujo {
    /// Tres ondas de cristal concéntricas que salen sin parar mientras se busca.
    static func ondas(_ ctx: inout GraphicsContext, centro c: CGPoint, t: TimeInterval) {
        let periodo = 1.8
        let entrada = min(1, t / 0.4)
        for k in 0..<3 {
            let p = ((t + Double(k) * periodo / 3).truncatingRemainder(dividingBy: periodo)) / periodo
            let e = 1 - pow(1 - p, 2.2)
            let r = 64 + 110 * e
            let alfa = pow(1 - p, 1.6) * entrada
            let rect = CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)
            ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.07 * alfa)))
            ctx.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.55 * alfa)), lineWidth: 1.5 + 2 * (1 - p))
            // Brillo de cristal arriba a la izquierda de cada onda.
            var arco = Path()
            arco.addArc(center: c, radius: r - 3, startAngle: .degrees(200), endAngle: .degrees(250), clockwise: false)
            ctx.stroke(arco, with: .color(Theme.cielo.opacity(0.7 * alfa)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
    }

    /// En reposo, un halo que respira despacio: invita a agitar.
    static func respirar(_ ctx: inout GraphicsContext, centro c: CGPoint, reloj: TimeInterval) {
        let s = (sin(reloj * 2 * .pi / 2.6) + 1) / 2
        let r = 70 + 10 * s
        ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                   with: .color(.white.opacity(0.18 + 0.12 * s)), lineWidth: 1.5)
    }

    /// Una onda de choque única (un golpe, el choque del match).
    static func onda(_ ctx: inout GraphicsContext, centro c: CGPoint, t: TimeInterval, radio0: Double, radio1: Double, dur: Double) {
        guard t >= 0, t < dur else { return }
        let p = t / dur
        let e = 1 - pow(1 - p, 3)
        let r = radio0 + (radio1 - radio0) * e
        ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                   with: .color(.white.opacity(0.8 * (1 - p))), lineWidth: 3 * (1 - p) + 0.5)
    }

    /// Gotas de cristal que saltan desde el centro con gravedad y se desvanecen.
    static func gotas(_ ctx: inout GraphicsContext, centro c: CGPoint, t: TimeInterval, semilla: Int, n: Int, fuerza: Double) {
        let vida = 1.15
        guard t >= 0, t < vida else { return }
        let g = 520.0
        for i in 0..<n {
            let a = 2 * .pi * (Double(i) + Fisica.azar(semilla, i)) / Double(n)
            let v = fuerza * (0.55 + 0.45 * Fisica.azar(semilla, i + 97))
            let x = c.x + cos(a) * v * t
            let y = c.y + sin(a) * v * t + 0.5 * g * t * t
            let tam = 5 + 7 * Fisica.azar(semilla, i + 211)
            let alfa = pow(1 - t / vida, 1.4)
            let rect = CGRect(x: x - tam / 2, y: y - tam / 2, width: tam, height: tam)
            ctx.fill(Path(ellipseIn: rect), with: .radialGradient(
                Gradient(colors: [.white.opacity(alfa), Theme.cielo.opacity(0.9 * alfa), Theme.accent.opacity(0.6 * alfa)]),
                center: CGPoint(x: rect.minX + tam * 0.35, y: rect.minY + tam * 0.3), startRadius: 0, endRadius: tam * 0.7))
        }
    }

    /// Destello blanco del choque.
    static func destello(_ ctx: inout GraphicsContext, centro c: CGPoint, t: TimeInterval) {
        guard t >= 0, t < 0.5 else { return }
        let a = 1 - t / 0.5
        let r = 40 + 120 * t
        ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                 with: .radialGradient(Gradient(colors: [.white.opacity(0.85 * a), .white.opacity(0)]),
                                       center: c, startRadius: 0, endRadius: r))
    }
}

/// Hápticos de agitar con Core Haptics: al haber pareja, un zumbido que sube mientras las gotas se atraen,
/// el golpe del choque y dos ecos; si no hay nadie, dos toques suaves. Sin hápticos en el dispositivo, nada.
@MainActor
final class HapticaAgitar {
    private let soportado = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private var motor: CHHapticEngine?

    func preparar() {
        guard soportado, motor == nil else { return }
        motor = try? CHHapticEngine()
        motor?.playsHapticsOnly = true
        motor?.resetHandler = { @Sendable [weak self] in
            Task { @MainActor in try? self?.motor?.start() }
        }
        try? motor?.start()
    }

    func parar() {
        motor?.stop()
        motor = nil
    }

    func match(reducir: Bool) {
        let choque = AgitarEscena.choque
        if reducir { reproducir([golpe(0.9, 0.5, en: 0)]); return }
        let subida = CHHapticEvent(eventType: .hapticContinuous, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2),
        ], relativeTime: 0, duration: choque)
        let curva = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
            .init(relativeTime: 0, value: 0.15), .init(relativeTime: choque * 0.7, value: 0.6), .init(relativeTime: choque, value: 1),
        ], relativeTime: 0)
        reproducir([subida, golpe(1, 0.9, en: choque), golpe(0.55, 0.5, en: choque + 0.14), golpe(0.3, 0.3, en: choque + 0.3)],
                   curvas: [curva])
    }

    /// Mientras busca: un latido suave (dos toques), como un corazón.
    func latido(_ fuerza: Float) {
        reproducir([golpe(0.35 * fuerza + 0.15, 0.25, en: 0), golpe(0.22 * fuerza + 0.1, 0.2, en: 0.14)])
    }

    /// Al empezar: el golpe del agitado con un pequeño eco.
    func agitado() {
        reproducir([golpe(1, 0.8, en: 0), golpe(0.45, 0.4, en: 0.09)])
    }

    func nadie() {
        reproducir([golpe(0.4, 0.2, en: 0), golpe(0.25, 0.15, en: 0.16)])
    }

    private func golpe(_ intensidad: Float, _ nitidez: Float, en t: TimeInterval) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensidad),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: nitidez),
        ], relativeTime: t)
    }

    private func reproducir(_ eventos: [CHHapticEvent], curvas: [CHHapticParameterCurve] = []) {
        guard soportado else { return }
        if motor == nil { preparar() }
        guard let motor else { return }
        do {
            try motor.start()
            let player = try motor.makePlayer(with: CHHapticPattern(events: eventos, parameterCurves: curvas))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {}
    }
}
