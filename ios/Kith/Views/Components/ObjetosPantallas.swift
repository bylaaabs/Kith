import SwiftUI

// Objetos de la marca para las pantallas de después del alta (`brand/kith/objetos.css`).
// El sobre y Poso del alta viven en `Onboarding/ObjetosMarca.swift`; aquí solo lo que faltaba.

/// Lo que aún no se sabe, tapado: una barra noche, nunca un nombre. VoiceOver dice cuándo se sabe.
struct BarraTapada: View {
    var fraccion: CGFloat = 0.62
    var alto: CGFloat = 14
    var color: Color = Theme.noche
    var etiqueta = "Tapado. Se sabe al acabar el café"

    var body: some View {
        Color.clear
            .frame(height: alto)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(color).frame(width: geo.size.width * fraccion, height: alto)
                }
            }
            .accessibilityElement()
            .accessibilityLabel(etiqueta)
    }
}

/// "Con:" seguido de la barra. Una sola fila, para el ticket y para la carta.
/// Directamente sobre `FondoKith`, `tinta` tiene que ser `.white`.
struct ConTapado: View {
    var tinta: Color = Theme.pizarra
    var fraccion: CGFloat = 0.62
    /// `true`: cinco interrogaciones en vez de la barra.
    var signos: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            Text("Con:").font(.kithTexto(14, .medium)).foregroundStyle(tinta)
            if signos { SignosTapados() } else { BarraTapada(fraccion: fraccion) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(signos ? "Con: persona sin desvelar" : "Con: se sabe al acabar el café")
    }
}

/// Cinco interrogaciones: quién es se sabe al acabar el café.
struct SignosTapados: View {
    var color: Color = Theme.noche

    var body: some View {
        Text("?????")
            .font(.kithDato(16, .semibold, relativeTo: .body))
            .tracking(3)
            .foregroundStyle(color)
            .lineLimit(1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Persona sin desvelar")
    }
}

/// Los dos sellos de Kith: se acercan, se rozan y vuelven a separarse despacio, como dos gotas que se funden.
/// Con «Reducir movimiento» se quedan quietos (juntos o separados según `juntas`).
struct DosTazas: View {
    var size: CGFloat = 96
    var juntas = true
    @Environment(\.accessibilityReduceMotion) private var reducir

    var body: some View {
        Group {
            if reducir {
                pareja(cerca: juntas)
            } else {
                PhaseAnimator([false, true]) { cerca in
                    pareja(cerca: cerca)
                        .offset(y: cerca ? -size * 0.05 : size * 0.02)
                } animation: { _ in .easeInOut(duration: 2.6) }
            }
        }
        .frame(width: size * 2, height: size)
        .accessibilityHidden(true)
    }

    private func pareja(cerca: Bool) -> some View {
        ZStack {
            PosoView(size: size).rotationEffect(.degrees(juntas ? -5 : 0)).offset(x: separacion(cerca) * -1)
            PosoView(size: size).rotationEffect(.degrees(juntas ? 5 : 0)).offset(x: separacion(cerca))
        }
    }

    private func separacion(_ cerca: Bool) -> CGFloat {
        juntas ? size * (cerca ? 0.26 : 0.3) : size * (cerca ? 0.8 : 0.9)
    }
}

/// Un trozo del ticket: esquinas redondas por fuera y un cuarto de círculo recortado en las esquinas del corte.
/// Dos trozos pegados (`arriba` y `abajo`) forman las muescas laterales.
nonisolated struct TrozoTicket: Shape {
    var arriba: Bool
    var radio: CGFloat = 28  // Theme.cardRadius (aquí no se puede leer: la forma es nonisolated)
    var muesca: CGFloat = 12

    func path(in r: CGRect) -> Path {
        let base = UnevenRoundedRectangle(
            topLeadingRadius: arriba ? radio : 0, bottomLeadingRadius: arriba ? 0 : radio,
            bottomTrailingRadius: arriba ? 0 : radio, topTrailingRadius: arriba ? radio : 0,
            style: .continuous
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

/// La misma silueta para la ruta y el encuentro, centrada sobre el eje de giro.
nonisolated struct Aguja: Shape {
    func path(in r: CGRect) -> Path {
        let s = min(r.width, r.height) / 64
        func punto(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.midX + (x - 32) * s, y: r.midY + (y - 32) * s)
        }
        var p = Path()
        p.move(to: punto(27, 11))
        p.addQuadCurve(to: punto(37, 11), control: punto(32, -1))
        p.addLine(to: punto(52, 48))
        p.addCurve(to: punto(45, 55), control1: punto(55, 55), control2: punto(51, 58))
        p.addLine(to: punto(36, 50))
        p.addQuadCurve(to: punto(28, 50), control: punto(32, 48))
        p.addLine(to: punto(19, 55))
        p.addCurve(to: punto(12, 48), control1: punto(13, 58), control2: punto(9, 55))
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
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, pulsado in pulsado }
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
            CartaKith(ancho: 220, fase: .sellada)
                .scaleEffect(respira ? 1.02 : 1)
                .animation(reduceMotion ? nil : .easeInOut(duration: 2).repeatForever(autoreverses: true), value: respira)
            Text(texto).font(.kithTexto(16, .medium)).foregroundStyle(tinta)
        }
        .onAppear { respira = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(texto)
    }
}

/// Cerrar sobre el azul: una x blanca en un círculo de cristal.
struct BotonCerrarCristal: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.kith(.headline))
                .foregroundStyle(.white)
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .kithCristal(in: Circle())
        }
        .buttonStyle(.softPlain)
        .accessibilityLabel("Cerrar")
    }
}

/// El estallido de la marca en el pico del revelado: 12 gotas blancas que salen del centro y se apagan.
/// Sin confeti de colores. Con «Reducir movimiento» no se dibuja.
struct EstalloGotas: View {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let gotas = 12

    var body: some View {
        if reduceMotion {
            EmptyView()
        } else {
            ZStack {
                ForEach(0..<Self.gotas, id: \.self) { i in
                    gota(i)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func gota(_ i: Int) -> some View {
        let angulo = Double(i) * 30 + 8
        let tamano = CGFloat(8 + (i * 5) % 9)
        let distancia = 90 + Double((i * 37) % 61)
        let rad = angulo * .pi / 180
        let dx = cos(rad) * distancia
        let dy = sin(rad) * distancia
        // En reposo el progreso vale 1: invisible. Al dispararse va de 0 a 1 con salida suave.
        return KithArtwork(mark: .drop)
            .fill(.white)
            .frame(width: tamano, height: tamano * 1.25)
            .rotationEffect(.degrees(angulo + 90))
            .keyframeAnimator(initialValue: 1.0, trigger: trigger) { vista, progreso in
                let t = 1 - pow(1 - progreso, 3)
                vista
                    .scaleEffect(0.4 + 0.6 * t)
                    .opacity(progreso >= 1 ? 0 : 0.9 * (1 - t))
                    .offset(x: dx * t, y: dy * t)
            } keyframes: { _ in
                LinearKeyframe(0, duration: 0)
                LinearKeyframe(1, duration: 0.9)
            }
    }
}

/// Onda expansiva del pico: un aro blanco que crece y se apaga en 0,6 s. Sin «Reducir movimiento» no sale.
struct OndaExpansiva: View {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Onda {
        var escala = 0.3
        var opacidad = 0.0
    }

    var body: some View {
        if reduceMotion {
            EmptyView()
        } else {
            Circle()
                .strokeBorder(.white, lineWidth: 3)
                .frame(width: 120, height: 120)
                .keyframeAnimator(initialValue: Onda(), trigger: trigger) { aro, onda in
                    aro.scaleEffect(onda.escala).opacity(onda.opacidad)
                } keyframes: { _ in
                    KeyframeTrack(\.escala) {
                        LinearKeyframe(0.3, duration: 0)
                        CubicKeyframe(3, duration: 0.6)
                    }
                    KeyframeTrack(\.opacidad) {
                        LinearKeyframe(1, duration: 0)
                        CubicKeyframe(0, duration: 0.6)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Estado vacío de Kith sobre el azul: los dos sellos que se funden, un título cálido, una línea y una sola acción.
/// La acción vibra al pulsar y, si es asíncrona, enseña que está trabajando sin cambiar de tamaño.
struct EstadoVacioKith<Accion: View>: View {
    let titulo: String
    let texto: String
    var juntas = true
    @ViewBuilder var accion: () -> Accion
    @State private var aterrizo = false

    var body: some View {
        VStack(spacing: 22) {
            DosTazas(size: 84, juntas: juntas)
                .padding(.bottom, 4)
                .entradaKith(0.05)
            VStack(spacing: 8) {
                Text(titulo)
                    .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(texto)
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .entradaKith(0.15)
            accion()
                .frame(maxWidth: 300)
                .padding(.top, 4)
                .entradaKith(0.28)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity)
        .sensoryFeedback(Haptics.golpeSuave, trigger: aterrizo) { _, ya in ya }
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            aterrizo = true
        }
    }
}

extension EstadoVacioKith where Accion == EmptyView {
    init(titulo: String, texto: String, juntas: Bool = true) {
        self.init(titulo: titulo, texto: texto, juntas: juntas) { EmptyView() }
    }
}
