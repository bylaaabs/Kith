import SwiftUI

// La taza triste de la pantalla vacía de Quedadas y el botón "Ver mis sobres".
// Las formas se dibujan en una caja de 100 y se escalan, como `Aguja` y `TrozoTicket`.

nonisolated private func punto(_ r: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: r.minX + x * r.width / 100, y: r.minY + y * r.height / 100)
}

/// Cuerpo de la taza: boca ancha arriba, fondo redondeado.
nonisolated private struct CuerpoTaza: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: punto(r, 20, 32))
        p.addLine(to: punto(r, 74, 32))
        p.addCurve(to: punto(r, 60, 80), control1: punto(r, 74, 58), control2: punto(r, 70, 80))
        p.addLine(to: punto(r, 34, 80))
        p.addCurve(to: punto(r, 20, 32), control1: punto(r, 24, 80), control2: punto(r, 20, 58))
        p.closeSubpath()
        return p
    }
}

nonisolated private struct AsaTaza: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: punto(r, 73, 41))
        p.addCurve(to: punto(r, 69, 64), control1: punto(r, 92, 37), control2: punto(r, 90, 66))
        return p
    }
}

nonisolated private struct BocaTriste: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: punto(r, 40, 71))
        p.addQuadCurve(to: punto(r, 56, 71), control: punto(r, 48, 63))
        return p
    }
}

nonisolated private struct Lagrima: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: punto(r, 33, 56))
        p.addCurve(to: punto(r, 33, 65), control1: punto(r, 29, 60), control2: punto(r, 29, 65))
        p.addCurve(to: punto(r, 33, 56), control1: punto(r, 37, 65), control2: punto(r, 37, 60))
        return p
    }
}

nonisolated private struct HiloVapor: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: punto(r, 50, 100))
        p.addCurve(to: punto(r, 50, 50), control1: punto(r, 20, 80), control2: punto(r, 80, 70))
        p.addCurve(to: punto(r, 50, 0), control1: punto(r, 20, 30), control2: punto(r, 80, 20))
        return p
    }
}

/// Una taza de café triste: aún no te puedes tomar uno con nadie. Quieta con «Reducir movimiento».
struct TazaTriste: View {
    var size: CGFloat = 120
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { contexto in
            let t = reduceMotion ? 0 : contexto.date.timeIntervalSinceReferenceDate
            dibujo(t: t)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func dibujo(t: Double) -> some View {
        let k = size / 100
        let filo = 4.5 * k
        let balanceo = reduceMotion ? 0 : 2 * sin(t * 2 * .pi / 6.4)
        let resto = t.truncatingRemainder(dividingBy: 4)
        let parpadeo: CGFloat = !reduceMotion && resto > 3.88 ? 0.1 : 1

        return ZStack {
            vapor(t: t, k: k, x: 33, retraso: 0)
            vapor(t: t, k: k, x: 53, retraso: 1.4)
            // Platillo
            Capsule().fill(Color.white).frame(width: 82 * k, height: 11 * k).offset(y: 40 * k)
            Capsule().stroke(Theme.noche, lineWidth: filo).frame(width: 82 * k, height: 11 * k).offset(y: 40 * k)
            AsaTaza().stroke(Theme.noche, style: StrokeStyle(lineWidth: filo, lineCap: .round)).frame(width: size, height: size)
            CuerpoTaza().fill(Color.white).frame(width: size, height: size)
            CuerpoTaza().stroke(Theme.noche, style: StrokeStyle(lineWidth: filo, lineJoin: .round)).frame(width: size, height: size)
            // Café
            Ellipse().fill(Theme.noche).frame(width: 54 * k, height: 9 * k).offset(x: (47 - 50) * k, y: (33 - 50) * k)
            // Cara
            Lagrima().fill(Theme.cielo).frame(width: size, height: size)
            Lagrima().stroke(Theme.noche, lineWidth: 2 * k).frame(width: size, height: size)
            BocaTriste().stroke(Theme.noche, style: StrokeStyle(lineWidth: 3.6 * k, lineCap: .round)).frame(width: size, height: size)
            ojo(k: k, x: 39, parpadeo: parpadeo)
            ojo(k: k, x: 58, parpadeo: parpadeo)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(balanceo), anchor: .bottom)
    }

    private func ojo(k: CGFloat, x: CGFloat, parpadeo: CGFloat) -> some View {
        Circle().fill(Theme.noche)
            .frame(width: 7.5 * k, height: 7.5 * k)
            .scaleEffect(y: parpadeo)
            .offset(x: (x - 50) * k, y: (52 - 50) * k)
    }

    /// Un hilo de vapor que sube y se desvanece (2,8 s, easeOut). Fijo y a medio camino con «Reducir movimiento».
    private func vapor(t: Double, k: CGFloat, x: CGFloat, retraso: Double) -> some View {
        let fase = reduceMotion ? 0.45 : ((t + retraso).truncatingRemainder(dividingBy: 2.8)) / 2.8
        let sube = 1 - pow(1 - fase, 2)
        let opacidad = reduceMotion ? 0.8 : sin(.pi * fase)
        return HiloVapor()
            .stroke(Theme.cielo, style: StrokeStyle(lineWidth: 3.6 * k, lineCap: .round))
            .frame(width: 11 * k, height: 24 * k)
            .offset(x: (x - 50) * k, y: (14 - sube * 9 - 50) * k)
            .opacity(opacidad)
    }
}

/// Sobre pequeño para el final de un botón: cuerpo, solapa en V y filo noche.
struct SobreMini: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Color.white)
            Solapa().stroke(Theme.noche, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            RoundedRectangle(cornerRadius: 3, style: .continuous).stroke(Theme.noche, lineWidth: 1.5)
        }
        .frame(width: 20, height: 14)
        .accessibilityHidden(true)
    }

    nonisolated private struct Solapa: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX + 1.5, y: r.minY + 2))
            p.addLine(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.58))
            p.addLine(to: CGPoint(x: r.maxX - 1.5, y: r.minY + 2))
            return p
        }
    }
}

/// «Ver mis sobres»: el botón blanco de siempre con un halo blanco que late para que sea lo primero que se ve.
struct BotonVerSobres: View {
    var accion: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var late = false

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                Text("Ver mis sobres")
                SobreMini()
            }
        }
        .buttonStyle(BotonBlancoKith())
        .shadow(color: .white.opacity(reduceMotion ? 0.3 : (late ? 0.45 : 0.18)), radius: reduceMotion ? 16 : (late ? 22 : 10))
        .task {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(1200))
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { late = true }
        }
    }
}

#Preview("Taza triste") {
    ZStack {
        Theme.azul.ignoresSafeArea()
        VStack(spacing: 24) {
            TazaTriste()
            BotonVerSobres {}.padding(.horizontal, 24)
        }
    }
}
