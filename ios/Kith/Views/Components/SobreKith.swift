import SwiftUI

/// El sobre de la bienvenida (`CartaKith`) para Home, la elección y la carga: papel cielo, bolsillo blanco y sello Kith.
/// `abre` 0 = cerrado y sellado, 1 = solapa abierta hacia arriba. Animable: solo transformaciones y opacidad.
/// Todas las medidas son proporcionales al ancho, así se ve igual a 80 pt que a 300 pt.
struct SobreKith: View, Animatable {
    var ancho: CGFloat
    var abre: Double = 0
    var inclinacion: Double = -2

    var animatableData: Double {
        get { abre }
        set { abre = newValue }
    }

    private var alto: CGFloat { ancho * SobresMedidas.proporcion }
    private var radio: CGFloat { ancho * 0.058 }
    /// Solapa de fuera: baja de 1 a 0 en la primera mitad.
    private var cierra: Double { max(0, 1 - abre * 2) }
    /// Solapa de dentro: sube de 0 a 1 en la segunda mitad.
    private var levanta: Double { max(0, min(1, abre * 2 - 1)) }

    var body: some View {
        let papel = RoundedRectangle(cornerRadius: radio, style: .continuous)
        ZStack {
            papel.fill(Theme.cielo)
            solapa(interior: true)
            RoundedRectangle(cornerRadius: radio * 0.75, style: .continuous)
                .fill(.white)
                .overlay(alignment: .top) {
                    if ancho >= 120 {
                        KithWordmark(tinta: Theme.noche, alto: ancho * 0.094)
                            .padding(.top, ancho * 0.105)
                    }
                }
                .frame(width: ancho * 0.88, height: alto * 0.86)
                .compositingGroup()
                .shadow(color: Theme.noche.opacity(0.12), radius: ancho * 0.015)
            BolsilloKith()
                .fill(LinearGradient(colors: [.white, Theme.hielo], startPoint: .leading, endPoint: .trailing))
                .overlay {
                    PliegueKith()
                        .fill(LinearGradient(colors: [Theme.hielo, .white], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Theme.noche.opacity(0.13), radius: ancho * 0.009, y: -1)
                }
                .clipShape(papel)
            solapa(interior: false)
            sello
        }
        .frame(width: ancho, height: alto)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.16), radius: ancho * 0.054, y: ancho * 0.048)
        .shadow(color: Theme.noche.opacity(0.07), radius: 3, y: 4)
        .rotationEffect(.degrees(inclinacion * (1 - abre)))
        .accessibilityHidden(true)
    }

    private func solapa(interior: Bool) -> some View {
        let tono = interior ? Theme.cielo : Color.white
        return SolapaKith()
            .fill(LinearGradient(colors: [tono, interior ? Theme.azul700 : Theme.niebla], startPoint: .top, endPoint: .bottom))
            .overlay { SolapaKith().stroke(Color.white.opacity(0.85), lineWidth: max(0.8, ancho * 0.0034)) }
            .frame(width: ancho, height: alto)
            .shadow(color: Theme.noche.opacity(interior ? 0 : 0.20), radius: ancho * 0.014, y: ancho * 0.011)
            .scaleEffect(x: 1, y: interior ? -levanta : cierra, anchor: .top)
    }

    private var sello: some View {
        let d = ancho * 0.29
        return ZStack {
            Circle().fill(LinearGradient(colors: [.white, Theme.cielo, Theme.azul700, .white],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().fill(RadialGradient(colors: [Theme.azul, Theme.azul700, Theme.noche],
                                         center: UnitPoint(x: 0.4, y: 0.26), startRadius: 1, endRadius: d * 0.93))
                .padding(d * 0.03)
            Circle().strokeBorder(.white.opacity(0.42), lineWidth: 1).padding(d * 0.07)
            Circle().trim(from: 0.57, to: 0.80)
                .stroke(.white.opacity(0.82), style: StrokeStyle(lineWidth: max(1, d * 0.018), lineCap: .round))
                .padding(d * 0.045)
            KithWordmark(tinta: .white, alto: d * 0.265)
        }
        .frame(width: d, height: d)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.24), radius: d * 0.06, y: d * 0.045)
        .scaleEffect(1 + 0.22 * (1 - cierra))
        .opacity(cierra)
    }
}

/// Altura que asoma la solapa abierta por encima del sobre: hay que dejarle sitio arriba.
extension SobreKith {
    static func asomaAbierta(ancho: CGFloat) -> CGFloat { ancho * SobresMedidas.proporcion * 0.62 }
}

private nonisolated struct SolapaKith: Shape {
    func path(in r: CGRect) -> Path {
        let radio = r.width * 0.058
        let pico = r.width * 0.037
        var p = Path()
        p.move(to: CGPoint(x: 0, y: radio))
        p.addQuadCurve(to: CGPoint(x: radio, y: 0), control: .zero)
        p.addLine(to: CGPoint(x: r.width - radio, y: 0))
        p.addQuadCurve(to: CGPoint(x: r.width, y: radio), control: CGPoint(x: r.width, y: 0))
        p.addLine(to: CGPoint(x: r.midX + pico, y: r.midY + r.height * 0.07))
        p.addQuadCurve(to: CGPoint(x: r.midX - pico, y: r.midY + r.height * 0.07),
                       control: CGPoint(x: r.midX, y: r.midY + r.height * 0.12))
        p.closeSubpath()
        return p
    }
}

private nonisolated struct BolsilloKith: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: .zero)
        p.addLine(to: CGPoint(x: r.midX, y: r.midY))
        p.addLine(to: CGPoint(x: r.width, y: 0))
        p.addLine(to: CGPoint(x: r.width, y: r.height))
        p.addLine(to: CGPoint(x: 0, y: r.height))
        p.closeSubpath()
        return p
    }
}

private nonisolated struct PliegueKith: Shape {
    func path(in r: CGRect) -> Path {
        let fuera = r.width * 0.03
        var p = Path()
        p.move(to: CGPoint(x: -fuera, y: r.height))
        p.addLine(to: CGPoint(x: r.midX, y: r.midY - r.height * 0.02))
        p.addLine(to: CGPoint(x: r.maxX + fuera, y: r.height))
        p.closeSubpath()
        return p
    }
}
