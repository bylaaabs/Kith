import SwiftUI

/// El sello y el papel comparten un único destino, disponible desde el primer fotograma.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.scenePhase) private var escena
    @State private var inicio = Date()
    @State private var apertura: Date?
    @State private var pista = false

    var body: some View {
        GeometryReader { geo in
            let ancho = max(1, min(350, geo.size.width * 0.81, geo.size.height * 0.87))
            ZStack {
                FondoKith(fondo: .bienvenida)
                Button(action: abrir) {
                    TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reducir || escena != .active)) { reloj in
                        CartaBienvenida(
                            ancho: ancho,
                            tiempo: reducir ? 0 : max(0, reloj.date.timeIntervalSince(inicio)),
                            apertura: apertura.map { max(0, reloj.date.timeIntervalSince($0)) },
                            pista: pista, reducir: reducir
                        )
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(apertura != nil)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Abrir la carta de Kith")
                .accessibilityHint("Empieza la primera pregunta")
                .accessibilityIdentifier("bienvenida.abrir")
                .offset(y: -geo.size.height * 0.035)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .safeAreaInset(edge: .top, spacing: 0) { KithWordmark(tinta: .white, alto: 46).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, Theme.margin).padding(.vertical, 8) }
        .preferredColorScheme(.light)
        .transition(.opacity)
        .task(id: escena == .active && apertura == nil) {
            guard escena == .active, apertura == nil, !pista else { return }
            #if DEBUG
            if UserDefaults.standard.string(forKey: "kithAutoDemo") == "1" {
                try? await Task.sleep(for: .milliseconds(1500))
                if !Task.isCancelled { abrir() }
                return
            }
            #endif
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, apertura == nil, escena == .active else { return }
            withAnimation(reducir ? nil : .easeOut(duration: 0.45)) { pista = true }
        }
        .task(id: apertura) {
            guard apertura != nil else { return }
            if !reducir { try? await Task.sleep(for: .milliseconds(1120)) }
            guard !Task.isCancelled, app.paso == .bienvenida else { return }
            app.paso = .alta
        }
        .sensoryFeedback(Haptics.golpeSuave, trigger: apertura) { _, nuevo in nuevo != nil }
    }

    private func abrir() {
        guard apertura == nil else { return }
        pista = false
        apertura = Date()
    }
}

/// La solapa gira sobre el borde superior. El papel sale solo cuando queda libre.
private struct CartaBienvenida: View {
    let ancho: CGFloat
    let tiempo: Double
    let apertura: Double?
    let pista: Bool
    let reducir: Bool

    private var alto: CGFloat { ancho * 0.645 }
    private var pulso: Double {
        guard !reducir, apertura == nil else { return 0 }
        let fase = (tiempo + 0.65).truncatingRemainder(dividingBy: 3.8)
        return pow(sin(.pi * min(1, fase / 1.9)), 2)
    }

    private func avance(_ desde: Double, _ hasta: Double) -> Double {
        let x = min(1, max(0, ((apertura ?? 0) - desde) / (hasta - desde)))
        return x * x * (3 - 2 * x)
    }

    var body: some View {
        let giro = avance(0.10, 0.76)
        let salida = avance(0.56, 1.12)
        let papel = RoundedRectangle(cornerRadius: ancho * 0.058, style: .continuous)
        ZStack {
            papel.fill(Theme.cielo)
            if giro > 0.5 {
                solapa(giro, interior: true)
            }
            if giro > 0 {
                RoundedRectangle(cornerRadius: 13)
                    .fill(.white)
                    .overlay(alignment: .top) {
                        KithWordmark(tinta: Theme.noche, alto: ancho * 0.094)
                            .padding(.top, ancho * 0.105)
                    }
                    .frame(width: ancho * 0.88, height: alto * 0.86)
                    .compositingGroup()
                    .shadow(color: Theme.noche.opacity(0.12), radius: 5)
                    .offset(y: -ancho * 0.49 * salida)
            }
            Bolsillo()
                .fill(LinearGradient(colors: [.white, Theme.hielo], startPoint: .leading, endPoint: .trailing))
                .overlay {
                    PliegueInferior()
                        .fill(LinearGradient(colors: [Theme.hielo, .white], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Theme.noche.opacity(0.13), radius: 3, y: -1)
                }
                .clipShape(papel)
            if giro <= 0.5 {
                solapa(giro, interior: false)
            }
            sello
        }
        .frame(width: ancho, height: alto)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.16), radius: 19, y: 17)
        .shadow(color: Theme.noche.opacity(0.07), radius: 3, y: 4)
        .rotationEffect(.degrees(reducir ? 0 : -2 * (1 - giro)))
        .offset(y: (reducir ? 0 : 2 * sin(tiempo * .pi / 3.8)) + ancho * 0.18 * giro)
        .opacity(1 - avance(0.91, 1.12))
        .overlay(alignment: .top) {
            if pista {
                VStack(spacing: 7) {
                    Image(systemName: "chevron.up").font(.system(size: 14, weight: .semibold))
                    Text("Toca el sello para abrir").font(.kithTexto(17, .semibold))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Color.white)
                .shadow(color: Theme.azul700, radius: 3, y: 1)
                .fixedSize(horizontal: false, vertical: true)
                .offset(y: alto + 32)
                .transition(.opacity)
                .allowsHitTesting(false)
            }
        }
    }

    private func solapa(_ giro: Double, interior: Bool) -> some View {
        let tono = interior ? Theme.cielo : Color.white
        return Tapa()
            .fill(LinearGradient(colors: [tono, interior ? Theme.azul700 : Theme.niebla],
                                 startPoint: .top, endPoint: .bottom))
            .overlay { Tapa().stroke(Color.white.opacity(0.85), lineWidth: 1.2) }
            .frame(width: ancho, height: alto)
            .scaleEffect(x: 1 + 0.035 * sin(.pi * giro), y: cos(.pi * giro), anchor: .top)
            .shadow(color: Theme.noche.opacity(interior ? 0 : 0.20), radius: 5, y: 4)
    }

    private var sello: some View {
        let d = ancho * 0.29
        let toque = avance(0, 0.09)
        let suelta = avance(0.09, 0.30)
        return ZStack {
            Circle().stroke(Theme.azul.opacity(0.30 * pulso), lineWidth: 1.5)
                .scaleEffect(1.09 + 0.16 * pulso)
            Circle().fill(LinearGradient(colors: [.white, Theme.cielo, Theme.azul700, .white],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().fill(RadialGradient(colors: [Theme.azul, Theme.azul700, Theme.noche],
                                         center: UnitPoint(x: 0.4, y: 0.26), startRadius: 1, endRadius: d * 0.93))
                .padding(2.5)
            Circle().strokeBorder(.white.opacity(0.42), lineWidth: 1).padding(6)
            Circle().trim(from: 0.57, to: 0.80)
                .stroke(.white.opacity(0.82), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                .padding(4).rotationEffect(.degrees(14 * pulso))
            KithWordmark(tinta: .white, alto: d * 0.265)
        }
        .frame(width: d, height: d)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.24), radius: 5, y: 4)
        .scaleEffect(1 + 0.05 * pulso - 0.08 * toque + 0.2 * suelta)
        .rotationEffect(.degrees(1.35 * pulso * sin(tiempo * 15)))
        .opacity(1 - suelta)
    }
}

private nonisolated struct Tapa: Shape {
    func path(in r: CGRect) -> Path {
        let radio = r.width * 0.058
        var p = Path()
        p.move(to: CGPoint(x: 0, y: radio))
        p.addQuadCurve(to: CGPoint(x: radio, y: 0), control: .zero)
        p.addLine(to: CGPoint(x: r.width - radio, y: 0))
        p.addQuadCurve(to: CGPoint(x: r.width, y: radio), control: CGPoint(x: r.width, y: 0))
        p.addLine(to: CGPoint(x: r.midX + 13, y: r.midY + 9))
        p.addQuadCurve(to: CGPoint(x: r.midX - 13, y: r.midY + 9),
                       control: CGPoint(x: r.midX, y: r.midY + 18))
        p.closeSubpath()
        return p
    }
}

private nonisolated struct Bolsillo: Shape {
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

private nonisolated struct PliegueInferior: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: -10, y: r.height))
        p.addLine(to: CGPoint(x: r.midX, y: r.midY - 5))
        p.addLine(to: CGPoint(x: r.maxX + 10, y: r.height))
        p.closeSubpath()
        return p
    }
}

/// Botón principal sobre el azul: blanco lleno con texto noche, muelle y háptico al pulsar.
struct BotonBlancoKith: ButtonStyle {
    @Environment(\.isEnabled) private var activo
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.noche)
            .background(Color.white.opacity(activo ? 1 : 0.5), in: .capsule)
            .shadow(color: Theme.noche.opacity(0.18), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .medium, intensity: 0.7), trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}
