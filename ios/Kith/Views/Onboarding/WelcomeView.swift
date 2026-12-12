import AuthenticationServices
import SwiftUI

/// 01 Bienvenida. El sobre de la marca sale "impreso" por debajo de la Dynamic Island, cae al centro con muelle y se revela.
/// Al pulsar "Escribir mi carta" la solapa se abre y entra la primera pregunta.
struct WelcomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var loading = false
    @State private var aparecido = false
    @State private var salida = false
    @State private var hueco: CGRect = .zero
    @State private var arrancado = false
    /// "Ya tengo cuenta": enseña el botón de Apple para volver a la cuenta sin repetir la carta.
    @State private var conCuenta = false
    @State private var firmando = false

    // Movimiento del sobre
    @State private var abre = 0.0
    @State private var detalle = 0.0
    @State private var escala: CGFloat = 0.45
    @State private var desplaza: CGFloat = -400
    @State private var sobreVisible = false
    @State private var recorte = true
    @State private var islaGrande = false
    @State private var g1 = 0
    @State private var g2 = 0

    private let ancho: CGFloat = 290
    private var alto: CGFloat { ancho * 9 / 14 }

    var body: some View {
        // Los márgenes seguros se leen fuera; el contenido ocupa toda la pantalla para que el sobre salga de la isla.
        GeometryReader { fuera in cuerpo(arriba: fuera.safeAreaInsets.top, abajo: fuera.safeAreaInsets.bottom).ignoresSafeArea() }
            .preferredColorScheme(.light)
            .transition(.opacity)
            .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
            .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
            .sensoryFeedback(.error, trigger: app.errorMessage) { antes, ahora in antes == nil && ahora != nil }
    }

    private func cuerpo(arriba: CGFloat, abajo: CGFloat) -> some View {
        GeometryReader { geo in
            let islaY = max(8, arriba - 48)
            let islaAbajo = islaY + 37 * 1.3 + 2
            ZStack {
                FondoKith(fondo: .bienvenida)
                contenido
                    .padding(.horizontal, Theme.margin)
                    .padding(.top, arriba)
                    .padding(.bottom, abajo + 8)
                    .opacity(salida ? 0 : 1)
                    .animation(.smooth(duration: 0.3), value: salida)
                capaSobre(islaAbajo: islaAbajo)
                if !reduceMotion { isla(y: islaY) }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .task(id: hueco) { await entrada(islaAbajo: islaAbajo) }
        }
    }

    // MARK: Piezas

    private var contenido: some View {
        VStack(alignment: .leading, spacing: 0) {
            KithWordmark(tinta: Color.white, alto: 40)
                .padding(.top, 8)
                .entradaSuave(aparecido, orden: 0)
            Spacer(minLength: 12)
            // Reserva el sitio del sobre, que se pinta en otra capa para poder salir de la isla.
            Color.clear
                .frame(width: ancho, height: alto)
                .frame(maxWidth: .infinity)
                .padding(.top, 36)
                .background(GeometryReader { g in
                    Color.clear.onAppear { fijarHueco(g) }.onChange(of: g.frame(in: .global)) { _, _ in fijarHueco(g) }
                })
            Spacer(minLength: 20)
            Text("No sabrás con quién. Sabrás por qué.")
                .font(.kithDisplay(36, .heavy, relativeTo: .largeTitle))
                .tracking(-0.9)
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
                .entradaSuave(aparecido, orden: 1)
            Text("Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar.")
                .font(.kithTexto(17, .regular, relativeTo: .body))
                .foregroundStyle(Color.white)
                .padding(.top, 10)
                .entradaSuave(aparecido, orden: 2)
            Spacer(minLength: 20)
            Button {
                Haptics.confirmarAhora()
                Task { await abrirYContinuar { app.paso = .alta } }
            } label: {
                Text("Escribir mi carta")
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(!aparecido)
            .entradaSuave(aparecido, orden: 3)

            Text("Unas preguntas rápidas. Casi todo, de un toque.")
                .font(.kithDato(13, .medium, relativeTo: .footnote))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
                .entradaSuave(aparecido, orden: 4)

            yaTengoCuenta
                .padding(.top, 6)
                .entradaSuave(aparecido, orden: 5)
        }
    }

    /// Otro iPhone o la app reinstalada: se entra con Apple y, si la carta ya estaba enviada, directo a la app.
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
            .disabled(firmando || salida)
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
            .disabled(!aparecido)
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
            if FirmaApple.perfilCompleto(sesion.usuario) {
                BorradorAlta.borrar()
                await abrirYContinuar { app.paso = .listo }
            } else {
                // Cuenta sin carta todavía: las preguntas, ya con la sesión (al final, "Enviar mi carta").
                await abrirYContinuar { app.paso = .alta }
            }
        case .faltaNombre:
            app.errorMessage = "Aún no tienes cuenta en Kith con este Apple ID. Escribe tu carta y fírmala para crearla."
            withAnimation(.smooth(duration: 0.3)) { conCuenta = false }
        case .nada:
            break
        }
    }

    /// El sobre, en una capa a pantalla completa: recortado por debajo de la isla mientras se imprime.
    private func capaSobre(islaAbajo: CGFloat) -> some View {
        ZStack {
            SobreView(ancho: ancho, abre: abre, detalle: detalle)
            .scaleEffect(escala, anchor: .top)
            .position(x: hueco.midX, y: hueco.minY + alto / 2 + desplaza)
            .opacity(sobreVisible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .mask(alignment: .top) {
            Rectangle().padding(.top, recorte && !reduceMotion ? islaAbajo : 0)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Cápsula negra exacta sobre la Dynamic Island (126×37): se agranda con muelle y vuelve a su tamaño.
    private func isla(y: CGFloat) -> some View {
        Capsule().fill(Color.black)
            .frame(width: 126, height: 37)
            .scaleEffect(islaGrande ? 1.3 : 1, anchor: .top)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func fijarHueco(_ g: GeometryProxy) {
        let f = g.frame(in: .global)
        if abs(f.minY - hueco.minY) > 0.5 || abs(f.midX - hueco.midX) > 0.5 { hueco = f }
    }

    // MARK: Secuencia de entrada

    private func entrada(islaAbajo: CGFloat) async {
        guard hueco != .zero, !arrancado else { return }
        arrancado = true
        let islaDesplaza = islaAbajo - hueco.minY - alto * 0.45 - 4
        if reduceMotion {
            escala = 1; desplaza = 0; detalle = 1; recorte = false
            withAnimation(.easeOut(duration: 0.4)) { sobreVisible = true; aparecido = true }
            return
        }
        desplaza = islaDesplaza
        try? await Task.sleep(for: .milliseconds(250))
        // 1. La isla se agranda.
        withAnimation(.easeInOut(duration: 0.65)) { islaGrande = true }
        g1 += 1
        try? await Task.sleep(for: .milliseconds(380))
        // 2. El sobre se imprime hacia abajo.
        sobreVisible = true
        PatronAnillos.shared.imprimir(duracion: 1.1)
        withAnimation(.easeInOut(duration: 1.1)) { desplaza = islaDesplaza + alto * 0.45 + 24 }
        try? await Task.sleep(for: .milliseconds(1200))
        // 3. El sobre se posa suavemente en el centro.
        recorte = false
        withAnimation(.easeInOut(duration: 1.65)) { desplaza = 0; escala = 1 }
        try? await Task.sleep(for: .milliseconds(820))
        g2 += 1
        withAnimation(.easeInOut(duration: 0.7)) { islaGrande = false }
        try? await Task.sleep(for: .milliseconds(500))
        // 4. Se revela: de lavado a nítido, y entran titular y botones.
        withAnimation(.easeOut(duration: 0.8)) { detalle = 1 }
        try? await Task.sleep(for: .milliseconds(450))
        aparecido = true
        #if DEBUG
        // Solo para capturas: `-kithAutoDemo 1` pulsa "Escribir mi carta" a los 1,5 s.
        if UserDefaults.standard.string(forKey: "kithAutoDemo") == "1" {
            try? await Task.sleep(for: .milliseconds(1500))
            await abrirYContinuar { app.paso = .alta }
        }
        #endif
    }

    /// La solapa se abre del todo (forro noche y pliegues, pegada al cuerpo) y el sobre se va; entra la primera pregunta.
    private func abrirYContinuar(_ ir: @escaping () -> Void) async {
        guard !salida else { return }
        salida = true
        g1 += 1
        if reduceMotion { ir(); return }
        withAnimation(.spring(duration: 0.55, bounce: 0.25)) { abre = 0.5 }
        try? await Task.sleep(for: .milliseconds(450))
        g2 += 1
        withAnimation(.easeIn(duration: 0.3)) { desplaza = -40; sobreVisible = false }
        try? await Task.sleep(for: .milliseconds(320))
        ir()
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
