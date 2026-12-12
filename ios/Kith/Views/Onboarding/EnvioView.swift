import SwiftUI

/// Cierre del alta (~6 s): la carta se pliega, entra en el sobre, la solapa se cierra y Poso lo sella.
/// Un odómetro cuenta hasta el `candidatos` del servidor y el sobre sube a la isla y entra en ella. Es la vuelta de la bienvenida.
/// Si `/api/propuestas` aún no ha respondido, el sobre espera en la isla con un pulso suave.
struct EnvioView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let modelo: AltaModel
    /// El servidor ha rechazado busca u ofrece: se vuelve a ese paso.
    let volverA: (AltaModel.Paso) -> Void

    // Sobre
    @State private var abre = 0.5
    @State private var sobreVisible = false
    @State private var selloEscala: CGFloat = 2.4
    @State private var selloOpacidad = 0.0
    @State private var sobreY: CGFloat = 0
    @State private var sobreEscala: CGFloat = 1
    @State private var sobreOpacidad = 1.0
    // Carta
    @State private var plegado = 0.0
    @State private var cartaY: CGFloat = 0
    @State private var cartaVisible = true
    @State private var cartaPuesta = false
    @State private var cartaMascara = false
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

    private let anchoSobre: CGFloat = 280
    private var altoSobre: CGFloat { anchoSobre * 9 / 14 }
    private var cartaAncho: CGFloat { anchoSobre * 0.86 }
    private var cartaAlto: CGFloat { altoSobre * 0.58 / 0.36 }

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
            let y0 = geo.size.height * 0.42
            let islaY = max(8, arriba - 48)
            let islaCentro = islaY + 18.5
            ZStack {
                FondoKith(fondo: .bienvenida)
                titulos(arriba: arriba)
                if cuentaVisible { cuenta.position(x: geo.size.width / 2, y: y0 + altoSobre / 2 + 120).transition(.opacity.combined(with: .offset(y: 20))) }
                sobre
                    .scaleEffect(sobreEscala)
                    .offset(y: sobreY)
                    .opacity(sobreVisible ? sobreOpacidad : 0)
                    .position(x: geo.size.width / 2, y: y0)
                cartaGrande
                    .position(x: geo.size.width / 2, y: y0 - 150 + cartaY)
                    .mask(alignment: .top) { Rectangle().frame(height: cartaMascara ? y0 - altoSobre / 2 + 2 : 4000) }
                    .opacity(cartaVisible ? 1 : 0)
                if !reduceMotion { isla(y: islaY) }
                if let errorEnvio { error(errorEnvio).position(x: geo.size.width / 2, y: y0 + altoSobre / 2 + 150) }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .onChange(of: salidaIsla) { _, v in
                guard v else { return }
                let destino = islaCentro - y0
                withAnimation(.timingCurve(0.5, 0, 0.9, 0.6, duration: 0.7)) {
                    sobreY = destino; sobreEscala = 0.1
                }
                withAnimation(.easeIn(duration: 0.2).delay(0.5)) { sobreOpacidad = 0 }
            }
        }
        .padding(.horizontal, 0)
    }

    @State private var salidaIsla = false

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

    private var sobre: some View {
        SobreView(ancho: anchoSobre, abre: abre, selloEscala: selloEscala, selloOpacidad: selloOpacidad) {
            Color.white.opacity(cartaPuesta ? 1 : 0)
        }
    }

    /// La carta de la marca con tus respuestas: se pliega en tres hasta quedar del tamaño de la carta del sobre.
    private var cartaGrande: some View {
        ResumenCarta(modelo: modelo, compacta: true)
            .opacity(max(0, 1 - plegado * 2.2))
            .padding(10)
            .frame(width: cartaAncho, height: cartaAlto, alignment: .top)
            .background(Color.white, in: .rect(cornerRadius: 14))
            .scaleEffect(x: 1, y: 1 - 0.64 * plegado, anchor: .center)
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
        abre = 0.5; sobreVisible = false; selloEscala = 2.4; selloOpacidad = 0; sobreY = 0; sobreEscala = 1; sobreOpacidad = 1
        plegado = 0; cartaY = 0; cartaVisible = true; cartaPuesta = false; cartaMascara = false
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
            cartaVisible = false; cartaPuesta = true; abre = 0; selloEscala = 1; selloOpacidad = 1
            withAnimation(.easeOut(duration: 0.3)) { sobreVisible = true; titulo = "Tu carta ya va de camino." }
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
        withAnimation(.smooth) { buscandoCafe = true }
        if !reduceMotion { withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) { islaLatido = true } }
        _ = await app.intentar(reintentos: 0, silencioso: true) { try await $0.propuestas() }
        guard !Task.isCancelled else { return }
        app.paso = .listo
    }

    /// 0 a ~2,7 s: tres pliegues, la carta entra, se cierra la solapa y cae el sello.
    private func plegarYSellar() async {
        await pausa(350)
        for i in 1...3 {
            withAnimation(.spring(duration: 0.24, bounce: 0.15)) { plegado = Double(i) / 3 }
            g1 += 1
            await pausa(260)
        }
        withAnimation(.smooth(duration: 0.3)) { sobreVisible = true }
        await pausa(120)
        cartaMascara = true
        withAnimation(.easeIn(duration: 0.5)) { cartaY = 150 + 20 }
        await pausa(500)
        cartaVisible = false; cartaPuesta = true
        await pausa(100)
        withAnimation(.easeInOut(duration: 0.5)) { abre = 0 }
        await pausa(520)
        // El sello cae sobre la solapa: golpe rígido.
        withAnimation(.spring(duration: 0.38, bounce: 0.25)) { selloEscala = 1; selloOpacidad = 1 }
        await pausa(170)
        g3 += 1
        g2 += 1
        withAnimation(.smooth(duration: 0.3)) { titulo = "Tu carta ya va de camino." }
        await pausa(650)
    }

    /// Sube el sobre, cuenta con vibraciones que se espacian y lo mete en la isla.
    private func mostrarCuenta(_ n: Int) async {
        if reduceMotion {
            sobreOpacidad = 0; cuentaVisible = true; valor = Double(n)
            await pausa(1200)
            return
        }
        withAnimation(.spring(duration: 0.55, bounce: 0.2)) { sobreY = -80; sobreEscala = 0.74 }
        await pausa(300)
        withAnimation(.smooth(duration: 0.4)) { cuentaVisible = true }
        guard n > 0 else { await pausa(1200); await entrarEnIsla(); return }
        let duracion = 1.9
        PatronAnillos.shared.contar(duracion: duracion)
        withAnimation(.timingCurve(0.2, 0.7, 0.2, 1, duration: duracion)) { valor = Double(n) }
        await pausa(Int(duracion * 1000) + 500)
        await entrarEnIsla()
    }

    private func entrarEnIsla() async {
        salidaIsla = true
        await pausa(560)
        g2 += 1
        withAnimation(.spring(duration: 0.3, bounce: 0.4)) { islaGolpe = true }
        await pausa(180)
        withAnimation(.spring(duration: 0.35, bounce: 0.3)) { islaGolpe = false }
        await pausa(200)
    }
}
