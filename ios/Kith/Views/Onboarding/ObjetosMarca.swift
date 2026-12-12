import SwiftUI

/// Poso, la taza vista desde arriba (`k-poso` de marca.html): plato y taza en trazo noche, taza blanca, café noche y cara azul.
struct PosoView: View {
    var size: CGFloat = 120
    var cafe: CGFloat = 1

    var body: some View {
        let k = size / 120
        ZStack {
            Circle().stroke(Theme.noche, lineWidth: 5 * k).frame(width: 110 * k, height: 110 * k)
            Capsule().fill(Theme.noche).frame(width: 18 * k, height: 12 * k).offset(x: 39 * k)
            Circle().fill(Color.white).frame(width: 72 * k, height: 72 * k)
            Circle().stroke(Theme.noche, lineWidth: 6 * k).frame(width: 72 * k, height: 72 * k)
            Circle().fill(Theme.noche).frame(width: 54 * k, height: 54 * k).scaleEffect(max(cafe, 0.001))
            Brillo().stroke(Color.white.opacity(0.35), style: StrokeStyle(lineWidth: 3 * k, lineCap: .round))
                .frame(width: size, height: size)
                .scaleEffect(max(cafe, 0.001))
                .opacity(cafe)
            Cara().stroke(Theme.azul, style: StrokeStyle(lineWidth: 4 * k, lineCap: .round)).frame(width: size, height: size)
                .opacity(cafe)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    nonisolated private struct Cara: Shape {
        func path(in rect: CGRect) -> Path {
            let k = rect.width / 120
            var p = Path()
            p.move(to: CGPoint(x: 51 * k, y: 53 * k)); p.addLine(to: CGPoint(x: 51 * k, y: 57 * k))
            p.move(to: CGPoint(x: 69 * k, y: 53 * k)); p.addLine(to: CGPoint(x: 69 * k, y: 57 * k))
            p.move(to: CGPoint(x: 51 * k, y: 65 * k))
            p.addCurve(to: CGPoint(x: 69 * k, y: 65 * k), control1: CGPoint(x: 56 * k, y: 70 * k), control2: CGPoint(x: 64 * k, y: 70 * k))
            return p
        }
    }

    nonisolated private struct Brillo: Shape {
        func path(in rect: CGRect) -> Path {
            let k = rect.width / 120
            var p = Path()
            p.addArc(center: CGPoint(x: 60 * k, y: 60 * k), radius: 19 * k,
                     startAngle: .degrees(-155), endAngle: .degrees(-105), clockwise: false)
            return p
        }
    }
}

/// El sobre de la marca (`objetos.css`). `abre` 0 = cerrado, 0,5 = solapa abierta, 1 = abierta y con la carta fuera.
/// Animable: con `withAnimation` la solapa, el sello y la carta siguen la misma curva. Solo transform y opacidad.
struct SobreView<Carta: View>: View, Animatable {
    var ancho: CGFloat
    var abre: Double
    var selloEscala: CGFloat = 1
    var selloOpacidad: Double = 1
    /// 0 = lavado (sin wordmark, pliegues ni sello), 1 = nítido.
    var detalle: Double = 1
    @ViewBuilder var carta: () -> Carta

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(abre, detalle) }
        set { abre = newValue.first; detalle = newValue.second }
    }

    private let giro = 156.0
    private let canto = 0.2885
    private var alto: CGFloat { ancho * 9 / 14 }
    private var altoSolapa: CGFloat { ancho * 0.27 }
    private var s: Double { min(1, abre * 2) }
    private var c: Double { max(0, abre * 2 - 1) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            solapa(dentro: true)
                .opacity(abre >= canto ? 1 : 0)
            carta()
                .frame(width: ancho * 0.86, height: alto * 0.58)
                .background(Color.white, in: .rect(cornerRadius: 14))
                .offset(x: ancho * 0.07, y: 8 - CGFloat(c) * ancho * 0.16)
            frente
            solapa(dentro: false)
                .opacity(abre < canto ? 1 : 0)
            PosoView(size: max(56, ancho * 0.21))
                .scaleEffect(selloEscala)
                .opacity(detalle * selloOpacidad * max(0, min(1, (0.55 - abre) / 0.25)))
                .rotationEffect(.degrees(s * 14))
                .position(x: ancho / 2, y: altoSolapa * CGFloat(cos(s * giro * .pi / 180)))
        }
        .frame(width: ancho, height: alto, alignment: .topLeading)
        .rotationEffect(.degrees(-2 * (1 - abre)))
    }

    /// Cuerpo blanco con el wordmark impreso en noche (sin ventanilla: el titular va fuera del sobre).
    private var frente: some View {
        RoundedRectangle(cornerRadius: 20).fill(Color.white)
            .frame(width: ancho, height: alto)
            .overlay(alignment: .bottom) {
                KithLogoForma()
                    .stroke(Theme.noche, style: StrokeStyle(lineWidth: 16 * ancho * 0.3 / 198, lineCap: .round, lineJoin: .round))
                    .overlay(KithLogoPunto().fill(Theme.noche))
                    .overlay(KithLogoTaza().stroke(Theme.noche, style: StrokeStyle(lineWidth: 3.5 * ancho * 0.3 / 198, lineCap: .round)))
                    .frame(width: ancho * 0.3, height: ancho * 0.3 * 94 / 198)
                    .padding(.bottom, ancho * 0.09)
                    .opacity(detalle)
                    .accessibilityHidden(true)
            }
    }

    private func solapa(dentro: Bool) -> some View {
        SolapaForma()
            .fill(dentro ? Theme.noche : Color.white)
            .overlay {
                if dentro {
                    Pliegue().stroke(Color.white.opacity(0.4), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                } else {
                    Pliegue().stroke(Theme.cielo, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)).opacity(detalle)
                }
            }
            .frame(width: ancho, height: altoSolapa)
            .rotation3DEffect(.degrees(s * giro), axis: (x: 1, y: 0, z: 0), anchor: .top, perspective: 0.35)
    }

    nonisolated private struct SolapaForma: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.width * 0.02, y: 0))
            p.addLine(to: CGPoint(x: r.width * 0.98, y: 0))
            p.addLine(to: CGPoint(x: r.width * 0.5, y: r.height))
            p.closeSubpath()
            return p
        }
    }

    nonisolated private struct Pliegue: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.width * 0.05, y: r.height * 0.04))
            p.addLine(to: CGPoint(x: r.width * 0.5, y: r.height * 0.94))
            p.addLine(to: CGPoint(x: r.width * 0.95, y: r.height * 0.04))
            return p
        }
    }
}

extension SobreView where Carta == CartaVacia {
    init(ancho: CGFloat, abre: Double, selloEscala: CGFloat = 1, selloOpacidad: Double = 1, detalle: Double = 1) {
        self.init(ancho: ancho, abre: abre, selloEscala: selloEscala, selloOpacidad: selloOpacidad, detalle: detalle) {
            CartaVacia()
        }
    }
}

/// La carta con el nombre tapado: una barra y una raya, nunca un nombre.
struct CartaVacia: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Capsule().fill(Theme.noche).frame(height: 12).frame(maxWidth: .infinity, alignment: .leading).scaleEffect(x: 1, anchor: .leading)
            Capsule().fill(Color(hex: 0xD3E3F3)).frame(width: 90, height: 6)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
    }
}

/// Odómetro en Martian Mono: cada columna rueda con el valor (transform, sin redibujar nada grande).
struct OdometroView: View, Animatable {
    var valor: Double
    var digitos: Int
    var size: CGFloat = 72
    var color: Color = Theme.noche

    var animatableData: Double {
        get { valor }
        set { valor = newValue }
    }

    /// Dónde está la tira de una columna (0 a 10). Las unidades ruedan siempre; las demás solo mientras la
    /// parte de su derecha pasa de 9…9 a 0…0, como un odómetro de verdad. Con un valor entero, cada columna
    /// queda en su cifra exacta (antes las decenas empezaban a rodar al 70 % y se quedaban a medias al acabar).
    nonisolated static func posicion(valor: Double, potencia: Double) -> Double {
        let v = max(valor, 0)
        guard potencia > 1 else { return v.truncatingRemainder(dividingBy: 10) }
        let cifra = (v / potencia).rounded(.down).truncatingRemainder(dividingBy: 10)
        let resto = v.truncatingRemainder(dividingBy: potencia)
        return cifra + max(0, resto - (potencia - 1))
    }

    var body: some View {
        let alto = size * 1.25
        HStack(spacing: 2) {
            ForEach(0..<digitos, id: \.self) { i in
                let pos = Self.posicion(valor: valor, potencia: pow(10, Double(digitos - 1 - i)))
                ZStack {
                    Text("0").hidden()
                    VStack(spacing: 0) {
                        ForEach(0..<11, id: \.self) { n in
                            Text("\(n % 10)").frame(height: alto)
                        }
                    }
                    .offset(y: -CGFloat(pos) * alto + alto * 5)
                }
                .frame(height: alto)
                .clipped()
            }
        }
        .font(.kithDato(size, .medium))
        .foregroundStyle(color)
        .accessibilityElement()
        .accessibilityLabel("\(Int(valor.rounded())) personas")
    }
}

/// Filas de chips que saltan de línea.
struct FlujoChips: Layout {
    var espacio: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        medir(proposal.width ?? 300, subviews).tamano
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let m = medir(bounds.width, subviews)
        for (i, p) in m.puntos.enumerated() {
            subviews[i].place(at: CGPoint(x: bounds.minX + p.x, y: bounds.minY + p.y), proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }

    private func medir(_ ancho: CGFloat, _ subviews: Subviews) -> (tamano: CGSize, puntos: [CGPoint]) {
        var x: CGFloat = 0, y: CGFloat = 0, fila: CGFloat = 0, maxX: CGFloat = 0
        var puntos: [CGPoint] = []
        for v in subviews {
            let t = v.sizeThatFits(ProposedViewSize(width: ancho, height: nil))
            if x > 0, x + t.width > ancho { x = 0; y += fila + espacio; fila = 0 }
            puntos.append(CGPoint(x: x, y: y))
            x += t.width + espacio
            fila = max(fila, t.height)
            maxX = max(maxX, x - espacio)
        }
        return (CGSize(width: maxX, height: y + fila), puntos)
    }
}

// MARK: - Wordmark (logo.svg, viewBox 0 6 198 94)

nonisolated private func logoPunto(_ r: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: (x) * r.width / 198, y: (y - 6) * r.height / 94)
}

/// Las letras K, t, h y n (el trazo monolínea de la marca; la i va aparte).
nonisolated struct KithLogoForma: Shape {
    func path(in r: CGRect) -> Path {
        func q(_ x: CGFloat, _ y: CGFloat) -> CGPoint { logoPunto(r, x, y) }
        var p = Path()
        p.move(to: q(8, 28)); p.addLine(to: q(8, 92))
        p.move(to: q(46, 28)); p.addLine(to: q(15, 59)); p.addLine(to: q(48, 92))
        p.move(to: q(75, 52)); p.addLine(to: q(75, 92))
        p.move(to: q(114, 28)); p.addLine(to: q(114, 75))
        p.addCurve(to: q(129, 92), control1: q(114, 86), control2: q(119, 92))
        p.move(to: q(101, 52)); p.addLine(to: q(129, 52))
        p.move(to: q(156, 28)); p.addLine(to: q(156, 92))
        p.move(to: q(156, 69))
        p.addCurve(to: q(173, 52), control1: q(156, 58), control2: q(163, 52))
        p.addCurve(to: q(190, 69), control1: q(183, 52), control2: q(190, 58))
        p.addLine(to: q(190, 92))
        return p
    }
}

/// El café del punto de la i.
nonisolated struct KithLogoPunto: Shape {
    func path(in r: CGRect) -> Path {
        let c = logoPunto(r, 75, 22), k = r.width / 198
        return Path(ellipseIn: CGRect(x: c.x - 8 * k, y: c.y - 8 * k, width: 16 * k, height: 16 * k))
    }
}

/// El borde y el asa de la taza del punto.
nonisolated struct KithLogoTaza: Shape {
    func path(in r: CGRect) -> Path {
        let c = logoPunto(r, 75, 22), k = r.width / 198
        var p = Path(ellipseIn: CGRect(x: c.x - 12.25 * k, y: c.y - 12.25 * k, width: 24.5 * k, height: 24.5 * k))
        p.move(to: logoPunto(r, 88, 22)); p.addLine(to: logoPunto(r, 92, 22))
        return p
    }
}
