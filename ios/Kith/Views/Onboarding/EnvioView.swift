import SwiftUI

/// Momento final: la carta entra en el sobre, Poso la sella, el sobre se va y un odómetro cuenta entre cuántas personas busca Kith.
/// El número es el `candidatos` del servidor; la pantalla aguanta lo que tarde la primera respuesta (mínimo ~2,5 s).
struct EnvioView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let modelo: AltaModel
    /// El servidor ha rechazado busca u ofrece: se vuelve a ese paso.
    let volverA: (AltaModel.Paso) -> Void

    @State private var abre = 0.0
    @State private var sobreVisible = false
    @State private var cartaY: CGFloat = -205
    @State private var cartaOpacidad = 0.0
    @State private var cartaPuesta = false
    @State private var selloEscala: CGFloat = 1
    @State private var sobreFuera = false
    @State private var titulo = "Tu carta, al sobre."
    @State private var resultado: RespuestaPerfil?
    @State private var valor = 0.0
    @State private var cuentaVisible = false
    @State private var buscandoCafe = false
    @State private var errorEnvio: String?
    @State private var intento = 0
    @State private var g1 = 0
    @State private var g2 = 0
    @State private var g3 = 0

    private let anchoSobre: CGFloat = 300

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Text(titulo)
                    .id(titulo)
                    .transition(.opacity)
                    .font(.kithDisplay(30, .heavy, relativeTo: .title))
                    .tracking(-0.6)
                    .foregroundStyle(Theme.noche)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Theme.margin).padding(.top, 40)
                    .opacity(cuentaVisible || errorEnvio != nil ? 0 : 1)
                    .animation(.smooth(duration: 0.3), value: titulo)
                Spacer()
            }
            sobre.opacity(sobreVisible ? 1 : 0)
                .offset(y: sobreFuera ? -520 : 20)
                .scaleEffect(sobreFuera ? 0.55 : 1)
                .rotationEffect(.degrees(sobreFuera ? 10 : 0))
                .opacity(sobreFuera ? 0 : 1)
            resumenCarta
                .frame(width: anchoSobre * 0.86, height: anchoSobre * 9 / 14 * 0.58)
                .background(Color.white, in: .rect(cornerRadius: 14))
                .offset(y: cartaY)
                .opacity(cartaOpacidad)
            if cuentaVisible { cuenta.transition(.opacity.combined(with: .offset(y: 24))) }
            if let errorEnvio { error(errorEnvio) }
        }
        .padding(.horizontal, Theme.margin)
        .task(id: intento) { await secuencia() }
        .sensoryFeedback(Haptics.golpeSuave, trigger: g1)
        .sensoryFeedback(Haptics.golpeMedio, trigger: g2)
        .sensoryFeedback(Haptics.sello, trigger: g3)
    }

    // MARK: Piezas

    private var sobre: some View {
        SobreView(ancho: anchoSobre, abre: abre, selloEscala: selloEscala) {
            // La carta de dentro es la misma que baja del cielo: hasta que llega, el hueco está vacío.
            resumenCarta.opacity(cartaPuesta ? 1 : 0)
        }
    }

    private var resumenCarta: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(modelo.importado?.nombre ?? app.usuario?.nombre ?? modelo.nombre)
                .font(.kithDisplay(17, .bold, relativeTo: .headline)).foregroundStyle(Theme.noche).lineLimit(1)
            Text("\(modelo.rolLimpio) · \(modelo.ciudadLimpia)")
                .font(.kithTexto(12, .regular, relativeTo: .caption)).foregroundStyle(Theme.pizarra).lineLimit(1)
            Text("Busca: \(modelo.busca.first ?? "")").lineLimit(2)
            Text("Aporta: \(modelo.ofrece.first ?? "")").lineLimit(2)
        }
        .font(.kithTexto(12, .medium, relativeTo: .caption))
        .foregroundStyle(Theme.noche)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, 16).padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private var cuenta: some View {
        VStack(spacing: 6) {
            if let r = resultado, r.candidatos > 0 {
                Text("Kith está buscando entre")
                    .font(.kithTexto(19, .medium, relativeTo: .title3))
                OdometroView(valor: valor, digitos: String(r.candidatos).count, size: 76)
                Text("personas.")
                    .font(.kithTexto(19, .medium, relativeTo: .title3))
            } else {
                Text("Kith busca a quien encaje contigo. Te avisamos en cuanto haya alguien.")
                    .font(.kithDisplay(26, .bold, relativeTo: .title2)).multilineTextAlignment(.center)
            }
            if buscandoCafe {
                HStack(spacing: 8) {
                    PosoView(size: 22, cafe: 0.6)
                    Text("Preparando tu primer café").font(.kithTexto(15, .medium, relativeTo: .subheadline))
                }
                .padding(.top, 28)
                .transition(.opacity)
            }
        }
        .foregroundStyle(Theme.noche)
        .frame(maxWidth: .infinity)
    }

    private func error(_ texto: String) -> some View {
        VStack(spacing: 14) {
            Text(texto)
                .font(.kithTexto(17, .medium, relativeTo: .body)).foregroundStyle(Theme.noche).multilineTextAlignment(.center)
            Button("Reintentar") { errorEnvio = nil; prepararIntento() }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            Button("Volver a mis respuestas") { volverA(.regla) }
                .font(.kith(.subheadline, .semibold)).foregroundStyle(Theme.noche)
                .frame(minHeight: Theme.minTouch)
        }
        .padding(24)
        .background(Color.white, in: .rect(cornerRadius: 28))
        .offset(y: 190)
    }

    private func prepararIntento() {
        abre = 0; sobreFuera = false; cartaPuesta = false; cartaOpacidad = 0; cartaY = -205
        sobreVisible = false; cuentaVisible = false; valor = 0; selloEscala = 1
        titulo = "Tu carta, al sobre."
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
            sobreVisible = true; cartaPuesta = true; abre = 0
            await pausa(900)
        } else {
            abre = 1
            withAnimation(.smooth(duration: 0.45)) { sobreVisible = true; cartaOpacidad = 1 }
            cartaY = -205
            await pausa(500)
            withAnimation(.easeInOut(duration: 0.7)) { cartaY = -anchoSobre * 0.27 - 18 }
            await pausa(720)
            guard !Task.isCancelled else { return }
            cartaPuesta = true; cartaOpacidad = 0; g1 += 1
            await pausa(250)
            withAnimation(.easeInOut(duration: 0.4)) { abre = 0.5 }
            await pausa(420)
            withAnimation(.easeInOut(duration: 0.55)) { abre = 0 }
            await pausa(560)
            g2 += 1
            selloEscala = 1.5
            withAnimation(.spring(duration: 0.4, bounce: 0.3)) { selloEscala = 1 }
            g3 += 1
            withAnimation(.smooth(duration: 0.3)) { titulo = "Tu carta ya va de camino." }
            await pausa(700)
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
        } catch {
            app.sinServidor = true
            errorEnvio = "No hay conexión con el servidor. Revisa la wifi y vuelve a intentarlo."
            return
        }
        resultado = r
        app.usuario = r.usuario
        await mostrarCuenta(r.candidatos)
        // El odómetro aguanta lo que tarde la primera respuesta de propuestas (con motor real, ~13 s).
        withAnimation(.smooth) { buscandoCafe = true }
        _ = await app.intentar(reintentos: 0, silencioso: true) { try await $0.propuestas() }
        guard !Task.isCancelled else { return }
        app.paso = .listo
    }

    private func mostrarCuenta(_ n: Int) async {
        if reduceMotion {
            sobreFuera = true; cuentaVisible = true; valor = Double(n)
            await pausa(1200)
            return
        }
        withAnimation(.easeIn(duration: 0.55)) { sobreFuera = true }
        await pausa(450)
        withAnimation(.smooth(duration: 0.4)) { cuentaVisible = true }
        guard n > 0 else { await pausa(1500); return }
        let duracion = 1.9
        PatronAnillos.shared.crecer(duracion: duracion)
        withAnimation(.timingCurve(0.2, 0.7, 0.2, 1, duration: duracion)) { valor = Double(n) }
        await pausa(Int(duracion * 1000) + 700)
    }
}
