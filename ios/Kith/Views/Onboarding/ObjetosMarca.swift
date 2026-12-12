import SwiftUI

/// Sello de Kith (antes Poso, la taza): disco blanco con filo noche y el símbolo de las dos gotas, en una sola tinta.
/// Mantiene la API (`size`, `cafe`): con `cafe` el símbolo crece desde el centro, como antes el café.
struct PosoView: View {
    var size: CGFloat = 120
    var cafe: CGFloat = 1

    var body: some View {
        let k = size / 120
        ZStack {
            Circle().fill(Color.white).frame(width: 110 * k, height: 110 * k)
            Circle().stroke(Theme.noche, lineWidth: 5 * k).frame(width: 110 * k, height: 110 * k)
            KithArtwork(mark: .symbol)
                .fill(Theme.noche)
                .frame(width: 62 * k, height: 66 * k)
                .scaleEffect(max(cafe, 0.001))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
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
    /// Giro en reposo (grados). 0 mientras sale de la isla: el canto queda plano contra ella, sin cuña azul.
    var inclinacion: Double = -2
    @ViewBuilder var carta: () -> Carta

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, Double> {
        get { AnimatablePair(AnimatablePair(abre, detalle), inclinacion) }
        set { abre = newValue.first.first; detalle = newValue.first.second; inclinacion = newValue.second }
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
                .background(Color.white, in: .rect(cornerRadius: 12, style: .continuous))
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
        .rotationEffect(.degrees(inclinacion * (1 - abre)))
    }

    /// Cuerpo blanco con el wordmark impreso en noche (sin ventanilla: el titular va fuera del sobre).
    private var frente: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.white)
            .frame(width: ancho, height: alto)
            .overlay(alignment: .bottom) {
                ZStack {
                    KithArtwork(mark: .wordmark).fill(Theme.noche)
                    KithArtwork(mark: .drop).fill(Theme.noche)
                }
                    .frame(width: ancho * 0.3, height: ancho * 0.3 * 383 / 976)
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
    init(ancho: CGFloat, abre: Double, selloEscala: CGFloat = 1, selloOpacidad: Double = 1, detalle: Double = 1, inclinacion: Double = -2) {
        self.init(ancho: ancho, abre: abre, selloEscala: selloEscala, selloOpacidad: selloOpacidad, detalle: detalle, inclinacion: inclinacion) {
            CartaVacia()
        }
    }
}

/// La carta con el nombre tapado: una barra y una raya, nunca un nombre.
struct CartaVacia: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Capsule().fill(Theme.noche).frame(height: 12).frame(maxWidth: .infinity, alignment: .leading).scaleEffect(x: 1, anchor: .leading)
            Capsule().fill(Theme.lineaClara).frame(width: 90, height: 6)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
    }
}

/// Odómetro en Allo (`kithDato`): cada columna rueda con el valor (transform, sin redibujar nada grande).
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
