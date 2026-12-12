import SwiftUI

/// La misma carta de bienvenida se guarda, se sella y vuelve a la isla.
struct EnvioView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let modelo: AltaModel
    /// El servidor ha rechazado busca u ofrece: se vuelve a ese paso.
    let volverA: (AltaModel.Paso) -> Void

    @State private var fase = CartaKith.Fase.conCarta
    @State private var salidaIsla = false
    // Texto y cuenta
    @State private var titulo = ""
    @State private var resultado: RespuestaPerfil?
    @State private var valor = 0.0
    @State private var cuentaVisible = false
    @State private var buscandoCafe = false
    @State private var errorEnvio: String?
    @State private var intento = 0
    // Isla
    @State private var islaLatido = false
    @State private var islaGolpe = false
    // Vibraciones (cada una va con algo que se ve)
    @State private var g1 = 0
    @State private var g2 = 0
    @State private var g3 = 0

    var body: some View {
        GeometryReader { fuera in
            escena(arriba: fuera.safeAreaInsets.top).ignoresSafeArea()
        }
        .task(id: intento) { await secuencia() }
        .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
        .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
        .sensoryFeedback(Haptics.sello, trigger: g3)
    }

    private func escena(arriba: CGFloat) -> some View {
        GeometryReader { geo in
            let ancho = max(1, min(350, geo.size.width * 0.81, geo.size.height * 0.48))
            let y0 = geo.size.height * 0.46
            let centro = cuentaVisible ? geo.size.height * 0.31 : y0
            ZStack {
                FondoKith(fondo: .bienvenida)
                titulos(arriba: arriba)
                if cuentaVisible {
                    cuenta.position(x: geo.size.width / 2, y: geo.size.height * 0.63)
                        .transition(.opacity)
                }
                if errorEnvio == nil && !(reduceMotion && cuentaVisible) {
                    CartaKith(ancho: ancho, fase: reduceMotion ? .sellada : fase)
                        .accessibilityHidden(true)
                        .scaleEffect(cuentaVisible ? 0.69 : 1)
                        .modifier(VueloCarta(enVuelo: salidaIsla,
                                              centroGlobal: geo.frame(in: .global).minY + centro,
                                              margen: arriba))
                        .position(x: geo.size.width / 2, y: centro)
                }
                if arriba >= 54 && !reduceMotion { isla(y: max(8, arriba - 48)) }
                if let errorEnvio { error(errorEnvio) }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    // MARK: Piezas

    private func titulos(arriba: CGFloat) -> some View {
        VStack {
            ZStack {
                if !titulo.isEmpty && !cuentaVisible && errorEnvio == nil {
                    Text(titulo)
                        .id(titulo)
                        .font(.kithDisplay(30, .heavy, relativeTo: .title))
                        .tracking(-0.6)
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.margin)
                        .transition(.asymmetric(
                            insertion: .opacity.animation(.easeIn(duration: 0.25).delay(0.2)),
                            removal: .opacity.animation(.easeOut(duration: 0.15))))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .center)
            .padding(.top, arriba + 40)
            Spacer()
        }
    }

    private var cuenta: some View {
        VStack(spacing: 6) {
            if let r = resultado, r.candidatos > 0 {
                Text("Kith está buscando entre")
                    .font(.kithTexto(19, .medium, relativeTo: .title3))
                OdometroView(valor: valor, digitos: String(r.candidatos).count, size: 76, color: Color.white)
                Text("personas.")
                    .font(.kithTexto(19, .medium, relativeTo: .title3))
            } else {
                Text("Kith busca a quien encaje contigo. Te avisamos en cuanto haya alguien.")
                    .font(.kithDisplay(26, .bold, relativeTo: .title2)).multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.margin)
            }
            if buscandoCafe {
                HStack(spacing: 8) {
                    PosoView(size: 22)
                    Text("Preparando tu primer café").font(.kithTexto(15, .medium, relativeTo: .subheadline))
                }
                .padding(.top, 24)
                .transition(.opacity)
            }
        }
        .foregroundStyle(Color.white)
        .frame(maxWidth: .infinity)
    }

    /// La isla de verdad con una cápsula encima: se agranda cuando entra el sobre y late mientras esperamos.
    private func isla(y: CGFloat) -> some View {
        Capsule().fill(Color.black)
            .frame(width: 126, height: 37)
            .scaleEffect((islaGolpe ? 1.25 : 1) * (islaLatido ? 1.035 : 1), anchor: .top)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func error(_ texto: String) -> some View {
        VStack(spacing: 14) {
            Text(texto)
                .font(.kithTexto(17, .medium, relativeTo: .body)).foregroundStyle(Theme.noche).multilineTextAlignment(.center)
            Button("Reintentar") { errorEnvio = nil; prepararIntento() }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            Button("Volver a mis respuestas") { Haptics.confirmarAhora(); volverA(.regla) }
                .font(.kith(.subheadline, .semibold)).foregroundStyle(Theme.noche)
                .frame(minHeight: Theme.minTouch)
                .buttonStyle(.softPlain)
        }
        .padding(24)
        .background(Color.white, in: .rect(cornerRadius: 28))
        .padding(.horizontal, Theme.margin)
    }

    private func prepararIntento() {
        fase = reduceMotion ? .sellada : .conCarta
        islaGolpe = false
        titulo = ""; cuentaVisible = false; valor = 0; buscandoCafe = false; salidaIsla = false; islaLatido = false
        intento += 1
    }

    // MARK: Secuencia

    private func pausa(_ ms: Int) async { try? await Task.sleep(for: .milliseconds(ms)) }

    private func secuencia() async {
        // La petición sale ya: mientras tanto se anima.
        let servicio = app.service
        let peticion = Task {
            try await servicio.perfil(rol: modelo.rolLimpio, ciudad: modelo.ciudadLimpia, busca: modelo.busca, ofrece: modelo.ofrece, regla: modelo.regla)
        }
        if reduceMotion {
            fase = .sellada
            titulo = "Enviando tu carta…"
            await pausa(900)
        } else {
            await plegarYSellar()
        }
        guard !Task.isCancelled else { return }
        let r: RespuestaPerfil
        do {
            r = try await peticion.value
        } catch KithError.servidor(let texto) {
            if let paso = modelo.paso(paraError: texto) {
                modelo.errorPaso[paso] = texto
                volverA(paso)
            } else {
                errorEnvio = texto
            }
            return
        } catch KithError.sesionCaducada {
            // La cuenta ya no está en el servidor: vuelta al inicio con aviso.
            app.cerrarSesion(enServidor: false)
            app.errorMessage = KithError.sesionCaducada.errorDescription
            return
        } catch {
            app.sinServidor = true
            errorEnvio = "No hay conexión con el servidor. Revisa la wifi y vuelve a intentarlo."
            return
        }
        modelo.olvidarBorrador()
        resultado = r
        app.usuario = r.usuario
        await mostrarCuenta(r.candidatos)
        // El sobre espera en la isla (pulso suave) lo que tarde la primera respuesta de propuestas (con motor real, ~13 s).
        guard !Task.isCancelled else { return }
        withAnimation(reduceMotion ? nil : .smooth) { buscandoCafe = true }
        if !reduceMotion { withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) { islaLatido = true } }
        _ = await app.intentar(reintentos: 0, silencioso: true) { try await $0.propuestas() }
        guard !Task.isCancelled else { return }
        app.paso = .listo
    }

    private func plegarYSellar() async {
        await pausa(350)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.42)) { fase = .abierta }
        await pausa(420)
        guard !Task.isCancelled else { return }
        g1 += 1
        withAnimation(.easeIn(duration: 0.20)) { fase = .vertical }
        await pausa(200)
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.20)) { fase = .sinSello }
        await pausa(200)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.32, bounce: 0.22)) { fase = .sellada }
        g3 += 1
        titulo = "Enviando tu carta…"
        await pausa(500)
    }

    /// Sube el sobre, cuenta con vibraciones que se espacian y lo mete en la isla.
    private func mostrarCuenta(_ n: Int) async {
        if reduceMotion {
            cuentaVisible = true; valor = Double(n)
            await pausa(1200)
            return
        }
        withAnimation(.smooth(duration: 0.4)) { cuentaVisible = true }
        await pausa(420)
        guard n > 0 else { await pausa(1200); await entrarEnIsla(); return }
        let duracion = 1.9
        PatronAnillos.shared.contar(duracion: duracion)
        withAnimation(.timingCurve(0.2, 0.7, 0.2, 1, duration: duracion)) { valor = Double(n) }
        await pausa(Int(duracion * 1000) + 500)
        await entrarEnIsla()
    }

    private func entrarEnIsla() async {
        guard !Task.isCancelled else { return }
        withAnimation(VueloCarta.curva) { salidaIsla = true }
        await pausa(650)
        guard !Task.isCancelled else { return }
        g2 += 1
        withAnimation(.spring(duration: 0.3, bounce: 0.4)) { islaGolpe = true }
        await pausa(180)
        withAnimation(.spring(duration: 0.35, bounce: 0.3)) { islaGolpe = false }
        await pausa(200)
    }
}
