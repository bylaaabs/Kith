import AuthenticationServices
import SwiftUI

/// El sello y el papel comparten un único destino, disponible desde el primer fotograma.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.scenePhase) private var escena
    @State private var inicio = Date()
    @State private var apertura: Date?
    @State private var pista = false
    // Entrada desde la Dynamic Island: la isla crece, la carta sale de dentro y baja a su sitio.
    @State private var aparecer: CGFloat = 0
    @State private var islaGrande = false
    @State private var golpeIsla = 0
    /// Margen superior real del dispositivo (sin la cabecera del logo): dice si hay isla y dónde está.
    @State private var arribaReal: CGFloat = 0
    /// "Ya tengo cuenta": enseña el botón de Apple para volver a la cuenta sin repetir la carta.
    @State private var conCuenta = false
    @State private var firmando = false

    var body: some View {
        GeometryReader { geo in
            let ancho = max(1, min(350, geo.size.width * 0.81, geo.size.height * 0.87))
            let tieneIsla = arribaReal >= 54 && !reducir
            let islaY = max(8, arribaReal - 48)
            // Distancia (en coordenadas de esta vista) desde el borde superior de la carta en su sitio hasta la isla.
            let origen = geo.frame(in: .global).minY
            let centroY = geo.size.height / 2 - geo.size.height * 0.035
            let desdeIsla = (islaY - origen) - (centroY - ancho * 0.645 / 2)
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
                .scaleEffect(tieneIsla ? 0.2 + 0.8 * aparecer : 1, anchor: .top)
                .offset(y: tieneIsla ? (1 - aparecer) * desdeIsla : 0)
                .opacity(tieneIsla ? min(1, Double(aparecer) * 4) : 1)
                .disabled(tieneIsla && aparecer < 1)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .task { await entrarDesdeIsla() }
        }
        // Otro iPhone o la app reinstalada: se entra con Apple y, si la carta ya estaba enviada, directo a la app.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            yaTengoCuenta
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 8)
                .opacity(aparecer >= 1 && apertura == nil ? 1 : 0)
                .animation(.smooth(duration: 0.4), value: aparecer)
        }
        .safeAreaInset(edge: .top, spacing: 0) { KithWordmark(tinta: .white, alto: 46).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, Theme.margin).padding(.vertical, 8) }
        // Mide el margen real del dispositivo: aquí fuera la cabecera del logo ya no cuenta.
        .background {
            GeometryReader { g in
                Color.clear
                    .onAppear { medir(Self.margenVentana()) }
                    .onChange(of: g.size) { _, _ in medir(Self.margenVentana()) }
            }
        }
        .overlay(alignment: .top) {
            // Cápsula negra exacta sobre la isla (126×37), en coordenadas de pantalla: crece mientras sale la carta.
            GeometryReader { g in
                let arriba = arribaReal
                if arriba >= 54 && !reducir {
                    Capsule().fill(Color.black)
                        .frame(width: 126, height: 37)
                        .scaleEffect(islaGrande ? 1.3 : 1, anchor: .top)
                        .position(x: g.size.width / 2, y: max(8, arriba - 48) + 37 / 2)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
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
        .sensoryFeedback(Haptics.golpeMedio, trigger: golpeIsla)
    }

    /// Margen superior de la ventana (isla o notch), sin las cabeceras de SwiftUI.
    private static func margenVentana() -> CGFloat {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.safeAreaInsets.top ?? 0
    }

    /// Solo vale la primera medida real (mayor que 0): la de antes de colocar la vista llega a 0.
    private func medir(_ arriba: CGFloat) {
        if arribaReal == 0, arriba > 0 { arribaReal = arriba }
    }

    /// La isla se agranda, la carta sale de dentro con muelle y la isla vuelve a su tamaño.
    private func entrarDesdeIsla() async {
        guard aparecer == 0 else { return }
        // La ventana tarda unos fotogramas en existir: se pregunta hasta tener el margen real.
        for _ in 0..<40 where arribaReal == 0 {
            medir(Self.margenVentana())
            if arribaReal == 0 { try? await Task.sleep(for: .milliseconds(50)) }
        }
        guard arribaReal >= 54, !reducir else { aparecer = 1; return }
        // Espera a que la pantalla esté de verdad a la vista (el arranque tapa los primeros fotogramas).
        try? await Task.sleep(for: .milliseconds(700))
        withAnimation(.spring(duration: 0.55, bounce: 0.3)) { islaGrande = true }
        golpeIsla += 1
        try? await Task.sleep(for: .milliseconds(450))
        withAnimation(.spring(duration: 1.4, bounce: 0.2)) { aparecer = 1 }
        try? await Task.sleep(for: .milliseconds(1000))
        golpeIsla += 1
        withAnimation(.spring(duration: 0.5, bounce: 0.2)) { islaGrande = false }
    }

    @ViewBuilder private var yaTengoCuenta: some View {
        if conCuenta {
            ZStack {
                BotonApple(etiqueta: .signIn) { result in Task { await entrarConApple(result) } }
                    .opacity(firmando ? 0 : 1)
                if firmando {
                    ProgressView().tint(Theme.noche)
                        .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                        .background(Color.white, in: .capsule)
                }
            }
            .disabled(firmando || apertura != nil)
            .transition(.opacity.combined(with: .offset(y: 8)))
        } else {
            Button {
                Haptics.confirmarAhora()
                withAnimation(.smooth(duration: 0.3)) { conCuenta = true }
            } label: {
                Text("Ya tengo cuenta")
                    .font(.kith(.subheadline, .semibold))
                    .underline()
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            }
            .buttonStyle(.softPlain)
            .disabled(aparecer < 1 || apertura != nil)
        }
    }

    private func entrarConApple(_ result: Result<ASAuthorization, any Error>) async {
        guard let c = FirmaApple.credencial(result, app: app) else { return }
        firmando = true
        defer { firmando = false }
        switch await FirmaApple.alta(c, app: app) {
        case .sesion(let sesion):
            Haptics.confirmarAhora()
            app.guardarSesion(sesion)
            // Con la carta ya enviada, directo a la app; si no, las preguntas ya con la sesión.
            app.paso = FirmaApple.perfilCompleto(sesion.usuario) ? .listo : .alta
        case .faltaNombre:
            app.errorMessage = "Aún no tienes cuenta en Kith con este Apple ID. Toca la carta para escribir la tuya."
            withAnimation(.smooth(duration: 0.3)) { conCuenta = false }
        case .nada:
            break
        }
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
