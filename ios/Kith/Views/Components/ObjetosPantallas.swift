import SwiftUI

// Objetos de la marca para las pantallas de después del alta (`brand/kith/objetos.css`).
// El sobre y Poso del alta viven en `Onboarding/ObjetosMarca.swift`; aquí solo lo que faltaba.

/// Lo que aún no se sabe, tapado: una barra noche, nunca un nombre. VoiceOver dice cuándo se sabe.
struct BarraTapada: View {
    var fraccion: CGFloat = 0.62
    var alto: CGFloat = 14
    var color: Color = Theme.noche

    var body: some View {
        Color.clear
            .frame(height: alto)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(color).frame(width: geo.size.width * fraccion, height: alto)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Tapado. Se sabe al acabar el café")
    }
}

/// "Con:" seguido de la barra. Una sola fila, para el ticket y para la carta.
struct ConTapado: View {
    var tinta: Color = Theme.pizarra
    var fraccion: CGFloat = 0.62

    var body: some View {
        HStack(spacing: 10) {
            Text("Con:").font(.kithTexto(14, .medium)).foregroundStyle(tinta)
            BarraTapada(fraccion: fraccion)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Con: se sabe al acabar el café")
    }
}

/// Las dos tazas de Poso: se acercan y brindan (±5°). Con «Reducir movimiento» salen ya juntas.
struct DosTazas: View {
    var size: CGFloat = 96
    var juntas = true

    var body: some View {
        ZStack {
            PosoView(size: size).rotationEffect(.degrees(juntas ? -5 : 0)).offset(x: juntas ? -size * 0.3 : -size * 0.9)
            PosoView(size: size).rotationEffect(.degrees(juntas ? 5 : 0)).offset(x: juntas ? size * 0.3 : size * 0.9)
        }
        .frame(width: size * 2, height: size)
        .accessibilityHidden(true)
    }
}

/// Un trozo del ticket: esquinas redondas por fuera y un cuarto de círculo recortado en las esquinas del corte.
/// Dos trozos pegados (`arriba` y `abajo`) forman las muescas laterales.
nonisolated struct TrozoTicket: Shape {
    var arriba: Bool
    var radio: CGFloat = 20
    var muesca: CGFloat = 12

    func path(in r: CGRect) -> Path {
        let base = UnevenRoundedRectangle(
            topLeadingRadius: arriba ? radio : 0, bottomLeadingRadius: arriba ? 0 : radio,
            bottomTrailingRadius: arriba ? 0 : radio, topTrailingRadius: arriba ? radio : 0
        ).path(in: r)
        let y = arriba ? r.maxY : r.minY
        let izquierda = Path(ellipseIn: CGRect(x: r.minX - muesca, y: y - muesca, width: muesca * 2, height: muesca * 2))
        let derecha = Path(ellipseIn: CGRect(x: r.maxX - muesca, y: y - muesca, width: muesca * 2, height: muesca * 2))
        return base.subtracting(izquierda).subtracting(derecha)
    }
}

/// Ticket de la cita: parte de arriba, línea discontinua entre las muescas y parte de abajo.
struct TicketView<Arriba: View, Abajo: View>: View {
    @ViewBuilder var arriba: () -> Arriba
    @ViewBuilder var abajo: () -> Abajo

    var body: some View {
        VStack(spacing: 0) {
            arriba()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white, in: TrozoTicket(arriba: true))
                .overlay(alignment: .bottom) {
                    Line()
                        .stroke(Theme.bruma, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 7]))
                        .frame(height: 2)
                        .padding(.horizontal, 22)
                }
            abajo()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white, in: TrozoTicket(arriba: false))
        }
    }

    nonisolated private struct Line: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
            return p
        }
    }
}

/// Fila de ticket: etiqueta pequeña a la izquierda, dato a la derecha, divisor `hielo` arriba.
struct FilaTicket<Dato: View>: View {
    let etiqueta: String
    var divisor = true
    @ViewBuilder var dato: () -> Dato

    var body: some View {
        HStack(spacing: 12) {
            Text(etiqueta).font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
            Spacer(minLength: 8)
            dato()
        }
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .overlay(alignment: .top) {
            if divisor { Rectangle().fill(Theme.hielo).frame(height: 2) }
        }
        .accessibilityElement(children: .combine)
    }
}

/// La aguja de la brújula (`objetos.js`): punta arriba, muesca abajo. Se dibuja en un cuadrado de 64.
nonisolated struct Aguja: Shape {
    func path(in r: CGRect) -> Path {
        let s = min(r.width, r.height) / 64
        var p = Path()
        p.move(to: CGPoint(x: r.minX + 32 * s, y: r.minY + 6 * s))
        p.addLine(to: CGPoint(x: r.minX + 50 * s, y: r.minY + 54 * s))
        p.addLine(to: CGPoint(x: r.minX + 32 * s, y: r.minY + 44 * s))
        p.addLine(to: CGPoint(x: r.minX + 14 * s, y: r.minY + 54 * s))
        p.closeSubpath()
        return p
    }
}

/// Botón secundario sobre superficie blanca o azul: hielo con texto noche, sin contorno.
struct SecundarioSobreClaro: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.noche)
            .background(Theme.hielo, in: .capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(.capsule)
    }
}

extension ButtonStyle where Self == SecundarioSobreClaro {
    static var kithSecundarioClaro: SecundarioSobreClaro { SecundarioSobreClaro() }
}

/// Carga: el sobre cerrado respira (escala 1 a 1,02, 4 s) con una línea debajo.
struct CargandoSobre: View {
    var texto = "Preparando tu café"
    var tinta: Color = Theme.noche
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var respira = false

    var body: some View {
        VStack(spacing: 20) {
            SobreView(ancho: 220, abre: 0)
                .scaleEffect(respira ? 1.02 : 1)
                .animation(reduceMotion ? nil : .easeInOut(duration: 2).repeatForever(autoreverses: true), value: respira)
            Text(texto).font(.kithTexto(16, .medium)).foregroundStyle(tinta)
        }
        .onAppear { respira = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(texto)
    }
}
