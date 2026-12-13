import SwiftUI

/// Kith sin kith todavía: en vez de una pantalla vacía, tú en el centro y alrededor tus sobres de esta semana
/// (los mismos de Home), unidos con líneas discontinuas: son tus posibles conexiones. Tocar uno lleva a Home.
struct SobresEnGrafo: View {
    let sobres: [Propuesta]
    let abrir: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visto = false

    var body: some View {
        GeometryReader { geo in
            let centro = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.45)
            let radio = min(geo.size.width, geo.size.height) * 0.33
            let n = max(sobres.count, 1)
            let puntos = (0..<sobres.count).map { i -> CGPoint in
                let a = -Double.pi / 2 + 2 * .pi * Double(i) / Double(n)
                return CGPoint(x: centro.x + radio * CGFloat(cos(a)), y: centro.y + radio * CGFloat(sin(a)))
            }
            ZStack {
                Canvas { ctx, _ in
                    for p in puntos {
                        var l = Path(); l.move(to: centro); l.addLine(to: p)
                        ctx.stroke(l, with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                }
                .accessibilityHidden(true)
                ForEach(Array(sobres.enumerated()), id: \.element.id) { i, p in
                    Button(action: abrir) {
                        CartaKith(ancho: 78, fase: .sellada)
                            .rotationEffect(.degrees(Double(i % 2 == 0 ? -6 : 5)))
                            .shadow(color: Theme.noche.opacity(0.25), radius: 10, y: 5)
                            .frame(width: 96, height: 72)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.softPlain)
                    .position(puntos[i])
                    .scaleEffect(visto || reduceMotion ? 1 : 0.6)
                    .opacity(visto ? 1 : 0)
                    .animation(reduceMotion ? .easeInOut(duration: 0.2)
                               : .spring(duration: 0.5, bounce: 0.3).delay(0.1 + 0.08 * Double(i)), value: visto)
                    .accessibilityLabel("Sobre de esta semana")
                    .accessibilityHint("Abre Home para verlo")
                }
                Text("Tú")
                    .font(.kithDisplay(18, .heavy))
                    .foregroundStyle(Theme.noche)
                    .frame(width: 64, height: 64)
                    .background(Color.white, in: Circle())
                    .shadow(color: Theme.noche.opacity(0.25), radius: 12, y: 4)
                    .position(centro)
                Text(sobres.isEmpty ? "Tus próximos cafés aparecerán aquí" : "Tus posibles conexiones de esta semana")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .position(x: centro.x, y: min(geo.size.height - 24, centro.y + radio + 80))
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .task { visto = true }
    }
}
