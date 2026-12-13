import AuthenticationServices
import SwiftUI

/// El sello y el papel comparten un único destino y un único gesto.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.scenePhase) private var escena
    @State private var abriendo = false
    @State private var fase = CartaKith.Fase.sellada
    @State private var vuelo = false
    @State private var pista = false
    // Entrada desde la Dynamic Island: la isla crece, la carta sale de dentro y baja a su sitio.
    @State private var aparecer: CGFloat = 0
    /// La carta se esconde tras la isla hasta que empieza a salir. Es un interruptor sin animar:
    /// un fundido de opacidad la dejaba a medias y se veía la carta de dentro a través de la solapa.
    @State private var cartaFuera = false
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
                    CartaKith(ancho: ancho, fase: fase, pista: pista)
                        .contentShape(Rectangle())
                }
                // El estilo plain de iOS atenúa el contenido al deshabilitarlo.
                .buttonStyle(EstiloCarta())
                .allowsHitTesting(!abriendo && !firmando && (!tieneIsla || aparecer == 1))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Abrir la carta de Kith")
                .accessibilityHint("Empieza la primera pregunta")
                .accessibilityIdentifier("bienvenida.abrir")
                .scaleEffect(tieneIsla ? 0.2 + 0.8 * aparecer : 1, anchor: .top)
                .offset(y: tieneIsla ? (1 - aparecer) * desdeIsla : 0)
                .opacity(tieneIsla && !cartaFuera ? 0 : 1)
                .modifier(VueloCarta(enVuelo: vuelo, centroGlobal: origen + centroY, margen: arribaReal))
                .offset(y: -geo.size.height * 0.035)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .task { await entrarDesdeIsla() }
        }
        // Otro iPhone o la app reinstalada: se entra con Apple y, si la carta ya estaba enviada, directo a la app.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            yaTengoCuenta
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 8)
                .opacity(aparecer >= 1 && !abriendo ? 1 : 0)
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
        .task(id: escena == .active && !abriendo) {
            guard escena == .active, !abriendo, !pista else { return }
            #if DEBUG
            if UserDefaults.standard.string(forKey: "kithAutoDemo") == "1" {
                try? await Task.sleep(for: .milliseconds(1500))
                if !Task.isCancelled { abrir() }
                return
            }
            #endif
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, !abriendo, escena == .active else { return }
            withAnimation(reducir ? nil : .easeOut(duration: 0.45)) { pista = true }
        }
        .task(id: abriendo) {
            guard abriendo else { return }
            if !reducir {
                do {
                    withAnimation(.easeOut(duration: 0.16)) { fase = .sinSello }
                    try await Task.sleep(for: .milliseconds(90))
                    withAnimation(.easeIn(duration: 0.18)) { fase = .vertical }
                    try await Task.sleep(for: .milliseconds(180))
                    withAnimation(.easeOut(duration: 0.22)) { fase = .abierta }
                    try await Task.sleep(for: .milliseconds(150))
                    withAnimation(.spring(duration: 0.36, bounce: 0.12)) { fase = .conCarta }
                    try await Task.sleep(for: .milliseconds(330))
                    withAnimation(VueloCarta.curva) { vuelo = true }
                    try await Task.sleep(for: .milliseconds(520))
                    withAnimation(.spring(duration: 0.22, bounce: 0.2)) { islaGrande = true }
                    try await Task.sleep(for: .milliseconds(130))
                    golpeIsla += 1
                    withAnimation(.smooth(duration: 0.2)) { islaGrande = false }
                    try await Task.sleep(for: .milliseconds(190))
                } catch { return }
            }
            guard !Task.isCancelled, app.paso == .bienvenida else { return }
            app.paso = .alta
        }
        .sensoryFeedback(Haptics.golpeSuave, trigger: abriendo)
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
        guard arribaReal >= 54, !reducir else { aparecer = 1; cartaFuera = true; return }
        // Espera a que la pantalla esté de verdad a la vista (el arranque tapa los primeros fotogramas).
        try? await Task.sleep(for: .milliseconds(700))
        guard !abriendo, !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.55, bounce: 0.3)) { islaGrande = true }
        golpeIsla += 1
        try? await Task.sleep(for: .milliseconds(450))
        cartaFuera = true
        withAnimation(.spring(duration: 1.4, bounce: 0.2)) { aparecer = 1 }
        try? await Task.sleep(for: .milliseconds(1000))
        guard !Task.isCancelled else { return }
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
            .disabled(firmando || abriendo)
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
            .disabled(aparecer < 1 || abriendo)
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
        guard !abriendo, !firmando, arribaReal < 54 || reducir || aparecer == 1 else { return }
        pista = false
        abriendo = true
    }
}

private struct EstiloCarta: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

/// El desplazamiento se aplica después de escalar. La carta acaba cubierta por
/// la cápsula, o sale por el borde superior si el dispositivo no tiene isla.
struct VueloCarta: ViewModifier {
    let enVuelo: Bool
    let centroGlobal: CGFloat
    let margen: CGFloat
    static let curva = Animation.timingCurve(0.52, 0, 0.76, 0.52, duration: 0.65)

    func body(content: Content) -> some View {
        let destino = margen >= 54 ? max(8, margen - 48) + 18.5 : -30
        content
            .scaleEffect(enVuelo ? 0.045 : 1)
            .offset(y: enVuelo ? destino - centroGlobal : 0)
    }
}

/// La única carta y sobre de Kith: se usa en todas las pantallas (bienvenida, alta, envío, emparejamiento,
/// sobres de Home y elección). No crear otro sobre: el antiguo `SobreView` se quitó el 13 dic.
/// Las dos caras de la solapa se encuentran de canto. Solo cambian
/// transformaciones de las piezas, sin reloj de renderizado. Regla: el sobre nunca se anima con opacidad
/// (ni aquí ni donde se use). Si se funde, cada pieza se transparenta por separado y se ve la carta de dentro
/// a través de la solapa. Para que aparezca o se vaya, escala o desplazamiento.
struct CartaKith: View {
    enum Fase { case sellada, sinSello, vertical, abierta, conCarta }
    let ancho: CGFloat
    let fase: Fase
    var pista = false
    private var alto: CGFloat { ancho * 0.645 }
    private var cerrada: Bool { fase == .sellada || fase == .sinSello }
    private var abierta: Bool { fase == .abierta || fase == .conCarta }

    var body: some View {
        let papel = RoundedRectangle(cornerRadius: ancho * 0.058, style: .continuous)
        ZStack {
            papel.fill(Theme.cielo)
            solapa(interior: true)
            RoundedRectangle(cornerRadius: 13)
                .fill(.white)
                .overlay(alignment: .top) {
                    KithWordmark(tinta: Theme.noche, alto: ancho * 0.094)
                        .padding(.top, ancho * 0.105)
                }
                .frame(width: ancho * 0.88, height: alto * 0.86)
                .compositingGroup()
                .shadow(color: Theme.noche.opacity(0.12), radius: 5)
                .offset(y: fase == .conCarta ? -ancho * 0.49 : 0)
            Bolsillo()
                .fill(LinearGradient(colors: [.white, Theme.hielo], startPoint: .leading, endPoint: .trailing))
                .overlay {
                    PliegueInferior()
                        .fill(LinearGradient(colors: [Theme.hielo, .white], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Theme.noche.opacity(0.13), radius: 3, y: -1)
                }
                .clipShape(papel)
            solapa(interior: false)
            sello
        }
        .frame(width: ancho, height: alto)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.16), radius: 19, y: 17)
        .shadow(color: Theme.noche.opacity(0.07), radius: 3, y: 4)
        .rotationEffect(.degrees(fase == .sellada ? -2 : 0))
        .offset(y: abierta ? ancho * 0.16 : 0)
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

    private func solapa(interior: Bool) -> some View {
        let tono = interior ? Theme.cielo : Color.white
        return Tapa()
            .fill(LinearGradient(colors: [tono, interior ? Theme.azul700 : Theme.niebla],
                                 startPoint: .top, endPoint: .bottom))
            .overlay { Tapa().stroke(Color.white.opacity(0.85), lineWidth: 1.2) }
            .frame(width: ancho, height: alto)
            .shadow(color: Theme.noche.opacity(interior ? 0 : 0.20), radius: 5, y: 4)
            .scaleEffect(x: 1, y: interior ? (abierta ? -1 : 0) : (cerrada ? 1 : 0), anchor: .top)
    }

    private var sello: some View {
        let d = ancho * 0.29
        return ZStack {
            Circle().fill(LinearGradient(colors: [.white, Theme.cielo, Theme.azul700, .white],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().fill(RadialGradient(colors: [Theme.azul, Theme.azul700, Theme.noche],
                                         center: UnitPoint(x: 0.4, y: 0.26), startRadius: 1, endRadius: d * 0.93))
                .padding(2.5)
            Circle().strokeBorder(.white.opacity(0.42), lineWidth: 1).padding(6)
            Circle().trim(from: 0.57, to: 0.80)
                .stroke(.white.opacity(0.82), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                .padding(4)
            KithWordmark(tinta: .white, alto: d * 0.265)
        }
        .frame(width: d, height: d)
        .compositingGroup()
        .shadow(color: Theme.noche.opacity(0.24), radius: 5, y: 4)
        // Al romperse se encoge hasta desaparecer, siempre opaco: sin fundidos en ninguna pieza del sobre.
        .scaleEffect(fase == .sellada ? 1 : 0.001)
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

/// En iOS 26 el blanco lleno también es cristal líquido: responde al dedo como los botones del sistema.
private struct CristalBlanco: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var solido
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *), !solido {
            content.glassEffect(.regular.tint(.white).interactive(), in: .capsule)
        } else {
            content
        }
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
            .modifier(CristalBlanco())
            .shadow(color: Theme.noche.opacity(0.18), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .medium, intensity: 0.7), trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}
