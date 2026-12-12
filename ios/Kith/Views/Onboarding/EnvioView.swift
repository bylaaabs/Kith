import SwiftUI
import UIKit

/// Cierre del alta (~6 s, sin toques). Firmar es enviar: la carta se pliega, entra en el sobre, cae el sello y el sobre
/// sube a la isla dinámica. La isla se abre en una píldora ("Enviada") y Kith te lee en cuatro pasos con tus datos de verdad:
/// tu carta, tu perfil, tu comunidad (con su número real de personas) y la elección. `/api/propuestas` sale en cuanto
/// vuelve `/api/perfil`, así que Hoy abre con la propuesta ya cargada (`AppModel.semanaInicial`). Si hay alguien, un sobre
/// cerrado vuelve a salir de la isla. Tope: 25 s; nunca acaba en error ni en la pantalla sin servidor.
struct EnvioView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    let modelo: AltaModel
    /// El servidor ha rechazado busca u ofrece: se vuelve a ese paso.
    let volverA: (AltaModel.Paso) -> Void

    enum Fase: Equatable { case carta, vuelo, enviada, investigando, final(exito: Bool), error(String?) }
    enum Paso: Int, CaseIterable, Hashable { case carta, perfil, comunidad, eleccion }
    /// Disparador de la vibración de cada paso: `n` marca la intensidad, `k` que cambie siempre.
    struct PulsoPaso: Equatable { var n = 0; var k = 0 }

    // Escena
    @State private var fase: Fase = .carta
    @State private var titular = ""
    @State private var subtitulo: String?
    @State private var marco = CGRect(x: 0, y: 0, width: 393, height: 852)
    @State private var centroHueco = CGPoint(x: 196, y: 420)
    @State private var huecoMedido = false
    @State private var isla = IslaDinamica.medir(arriba: 59, ancho: 393)
    @State private var abajo: CGFloat = 34
    @State private var intento = 0
    @State private var prisa = false
    @State private var falloTemprano: (any Error)?
    @State private var enviadaEn: ContinuousClock.Instant?

    // Pasos de "Kith te está leyendo"
    @State private var listaVisible = false
    @State private var pasoActual: Paso?
    @State private var hechos: Set<Paso> = []
    @State private var detalle: [Paso: String] = [:]
    @State private var resultado: RespuestaPerfil?
    @State private var valor = 0.0

    // Píldora de la isla
    @State private var islaAbierta = false
    @State private var progresoIsla = 0.0
    @State private var textoIsla = ""
    @State private var checkIsla = false

    // Carta
    @State private var textoCarta = 1.0
    @State private var plegado = 0.0
    @State private var cartaY: CGFloat = 0
    @State private var cartaVisible = true
    @State private var cartaMascara = false
    @State private var altoCarta: CGFloat = 240

    // Sobre
    @State private var sobreVisible = false
    @State private var cartaPuesta = false
    @State private var abre = 0.5
    @State private var selloEscala: CGFloat = 2.4
    @State private var selloOpacidad = 0.0
    @State private var sobreY: CGFloat = 0
    @State private var sobreEscala: CGFloat = 1
    @State private var sobreOpacidad = 1.0
    @State private var succion = CGSize(width: 1, height: 1)
    // El sobre que vuelve de la isla con tu café
    @State private var entregaVisible = false
    @State private var entregada = false

    // Vibraciones (cada una va con algo que se ve, nunca al empezar una animación)
    @State private var tGolpe = 0
    @State private var tSello = 0
    @State private var tLlega = 0
    @State private var tEnviada = 0
    @State private var tPaso = PulsoPaso()
    @State private var tListo = 0
    @State private var tMedio = 0
    @State private var tAviso = 0

    // MARK: Medidas

    private var anchoSobre: CGFloat { marco.width <= 375 ? 240 : min(280, marco.width - 2 * Theme.margin - 20) }
    private var altoSobre: CGFloat { anchoSobre * 9 / 14 }
    private var anchoCarta: CGFloat { min(marco.width - 2 * Theme.margin, 340) }
    /// La isla en coordenadas de esta vista (se mide en la ventana: los avisos de arriba no la mueven).
    private var islaLocal: CGRect { isla.rect.offsetBy(dx: -marco.minX, dy: -marco.minY) }
    private var conIsla: Bool { isla.tipo == .isla }
    /// Alto de la píldora abierta: con isla de verdad el contenido va debajo de la cámara.
    private var altoPildora: CGFloat { conIsla ? islaLocal.height + 46 : 52 }
    private var enLectura: Bool {
        switch fase { case .investigando, .final: true; default: false }
    }
    private var exito: Bool { fase == .final(exito: true) }

    var body: some View {
        escena
            .ignoresSafeArea()
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .task(id: intento) { await secuencia() }
            .sensoryFeedback(Haptics.golpeSuave, trigger: tGolpe)
            .sensoryFeedback(Haptics.sello, trigger: tSello)
            .sensoryFeedback(Haptics.llega, trigger: tLlega)
            .sensoryFeedback(.success, trigger: tEnviada)
            .sensoryFeedback(trigger: tPaso) { _, nuevo in Haptics.paso(nuevo.n) }
            .sensoryFeedback(.success, trigger: tListo)
            .sensoryFeedback(Haptics.golpeMedio, trigger: tMedio)
            .sensoryFeedback(.warning, trigger: tAviso)
    }

    private var escena: some View {
        ZStack {
            // El fondo de la bienvenida ya está debajo (AltaView): aquí solo entra el del faro al leerte.
            if enLectura { FondoKith(fondo: .faro).transition(.opacity) }

            VStack(spacing: 0) {
                Color.clear.frame(height: islaLocal.minY + altoPildora + 20)
                cabecera
                Spacer(minLength: 12)
                Color.clear
                    .frame(width: anchoSobre, height: enLectura ? altoSobre * 0.6 : altoSobre)
                    .onGeometryChange(for: CGPoint.self) { p in
                        let f = p.frame(in: .named("envio"))
                        return CGPoint(x: f.midX, y: f.midY)
                    } action: { nuevo in
                        if huecoMedido { withAnimation(Theme.Motion.paso) { centroHueco = nuevo } }
                        else { centroHueco = nuevo; huecoMedido = true }
                    }
                Spacer(minLength: 12)
                zonaInferior
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, abajo + 16)

            carta
            sobre
            if entregaVisible { entrega.transition(.opacity) }
            pildora
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .coordinateSpace(.named("envio"))
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { marco = $0 }
        .contentShape(.rect)
        // Un toque acorta las pausas mínimas, nunca las esperas de verdad.
        .onTapGesture { prisa = true }
    }

    // MARK: Piezas

    private var cabecera: some View {
        VStack(spacing: 8) {
            ZStack {
                if !titular.isEmpty {
                    Text(titular)
                        .id(titular)
                        .font(.kithDisplay(exito ? 34 : 30, .heavy, relativeTo: .title))
                        .tracking(-0.6)
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .transition(.opacity)
                }
            }
            if let subtitulo {
                Text(subtitulo)
                    .font(.kithTexto(19, .semibold, relativeTo: .title3))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .offset(y: 8)))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40)
    }

    @ViewBuilder private var zonaInferior: some View {
        if case .error(let texto) = fase {
            tarjetaError(texto).transition(.opacity.combined(with: .offset(y: 16)))
        } else if listaVisible {
            listaPasos
        }
    }

    /// La carta de papel, plegada en blanco (el texto se va antes de doblar: nada se aplasta).
    private var carta: some View {
        let objX = anchoSobre * 0.86 / anchoCarta
        let objY = altoSobre * 0.58 / max(altoCarta, 1)
        return CartaPapel(modelo: modelo, opacidadTexto: textoCarta)
            .frame(width: anchoCarta)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { altoCarta = $0 }
            .scaleEffect(x: 1 + (objX - 1) * plegado, y: 1 + (objY - 1) * plegado)
            .position(x: centroHueco.x, y: centroHueco.y + cartaY)
            .mask(alignment: .top) {
                Rectangle().frame(height: cartaMascara ? max(0, centroHueco.y - altoSobre / 2 + 2) : 4000)
            }
            .opacity(cartaVisible ? 1 : 0)
            .allowsHitTesting(false)
    }

    private var sobre: some View {
        SobreView(ancho: anchoSobre, abre: abre, selloEscala: selloEscala, selloOpacidad: selloOpacidad) {
            Color.white.opacity(cartaPuesta ? 1 : 0)
        }
        .scaleEffect(x: succion.width, y: succion.height)
        .scaleEffect(sobreEscala)
        .offset(y: sobreY)
        .opacity(sobreVisible ? sobreOpacidad : 0)
        .position(centroHueco)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Tu café vuelve por donde salió la carta: un sobre cerrado cae de la isla.
    private var entrega: some View {
        let escalaIsla = 126 / anchoSobre * 0.6
        let escalaFinal = min(1, 120 / anchoSobre)
        return SobreView(ancho: anchoSobre, abre: 0)
            .scaleEffect(entregada ? escalaFinal : escalaIsla)
            .opacity(entregada ? 1 : 0)
            .position(entregada ? centroHueco : CGPoint(x: islaLocal.midX, y: islaLocal.midY))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// La isla de verdad con una píldora encima: se abre cuando llega el sobre y cuenta los pasos.
    private var pildora: some View {
        let r = islaLocal
        let ancho = islaAbierta ? min(marco.width - 24, 340) : r.width
        let alto = islaAbierta ? altoPildora : r.height
        let radio = islaAbierta ? (conIsla ? 34 : 26) : r.height / 2
        let forma = RoundedRectangle(cornerRadius: radio, style: .continuous)
        let visible: Double = reduceMotion ? (islaAbierta ? 1 : 0) : (conIsla || islaAbierta ? 1 : 0)
        return ZStack(alignment: .bottom) {
            forma.fill(conIsla ? Theme.isla : Theme.noche.opacity(0.9))
            if !conIsla { forma.strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5) }
            if islaAbierta { contenidoIsla.transition(.opacity) }
        }
        .frame(width: ancho, height: alto)
        .clipShape(forma)
        .position(x: r.midX, y: r.minY + alto / 2)
        // Con "Reducir movimiento" la píldora no crece: aparece ya abierta con un fundido.
        .transaction { if reduceMotion { $0.animation = nil } }
        .opacity(visible)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var contenidoIsla: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                KithArtwork(mark: .symbol).fill(Color.white).frame(width: 18, height: 19)
                ZStack(alignment: .leading) {
                    Text(textoIsla)
                        .id(textoIsla)
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 8)),
                                                removal: .opacity.combined(with: .offset(y: -8))))
                }
                .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
                if checkIsla {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .symbolEffect(.bounce, value: tEnviada)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 40)
            Capsule().fill(Color.white.opacity(0.22))
                .overlay(alignment: .leading) {
                    Capsule().fill(Color.white).scaleEffect(x: max(progresoIsla, 0.001), anchor: .leading)
                }
                .frame(height: 3)
                .padding(.horizontal, 22)
                .opacity(enLectura ? 1 : 0)
            Color.clear.frame(height: 9)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var listaPasos: some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 14) {
            ForEach(Paso.allCases, id: \.self) { p in
                fila(p).entradaSuave(listaVisible, orden: p.rawValue)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.veloTexto, in: forma)
        .kithGlass(in: forma)
    }

    private func fila(_ p: Paso) -> some View {
        let hecho = hechos.contains(p)
        let activo = pasoActual == p && !hecho
        return HStack(alignment: .top, spacing: 12) {
            Group {
                if activo {
                    ProgressView().tint(Color.white)
                } else {
                    Image(systemName: hecho ? (p == .eleccion && !exito ? "clock" : "checkmark.circle.fill") : "circle.dashed")
                        .font(.system(size: 22, weight: hecho ? .semibold : .regular))
                        .foregroundStyle(Color.white.opacity(hecho ? 1 : 0.6))
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo(p))
                    .font(.kithTexto(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(Color.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                if hecho || activo { lineaDetalle(p) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(hecho ? "hecho" : activo ? "en curso" : "pendiente")
    }

    @ViewBuilder private func lineaDetalle(_ p: Paso) -> some View {
        if p == .comunidad, let r = resultado, r.candidatos > 0 {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                OdometroView(valor: valor, digitos: String(r.candidatos).count, size: 20, color: Color.white)
                Text("personas")
                    .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .accessibilityHidden(true)
            }
            .transition(.opacity)
        } else if let d = detalle[p], !d.isEmpty {
            Text(d)
                .id(d)
                .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.white.opacity(0.85))
                .lineLimit(1)
                .transition(.opacity)
        }
    }

    private func titulo(_ p: Paso) -> String {
        switch p {
        case .carta: "Leyendo tu carta"
        case .perfil: resultado?.usuario.novaImportado == true ? "Mirando tu perfil en Nova" : "Entendiendo qué buscas"
        case .comunidad: "Buscando en \(resultado?.usuario.comunidades.first ?? "tu comunidad")"
        case .eleccion: "Eligiendo a una persona para ti"
        }
    }

    private func tarjetaError(_ texto: String?) -> some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        return VStack(spacing: 14) {
            VStack(spacing: 6) {
                Text("Tu carta no ha podido salir.")
                    .font(.kithTexto(19, .bold, relativeTo: .title3))
                    .accessibilityAddTraits(.isHeader)
                Text(texto ?? "Revisa la conexión y la mandamos otra vez.")
                    .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
            }
            .foregroundStyle(Color.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Button("Enviar otra vez") { reintentar() }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            Button("Volver a mis respuestas") { volverA(.regla) }
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(Color.white)
                .frame(minHeight: Theme.minTouch)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Theme.veloTexto, in: forma)
        .kithGlass(in: forma)
    }

    // MARK: Secuencia

    private func pausa(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }

    /// Con "Reducir movimiento" cualquier animación es un fundido corto (mismos tiempos, mismas vibraciones).
    private func anim(_ a: Animation) -> Animation { reduceMotion ? Theme.Motion.fundido : a }

    /// Espera mínima de un paso: un toque la acorta a 0,15 s; con VoiceOver siempre 1,5 s para que dé tiempo a oírlo.
    private func minimo(desde inicio: ContinuousClock.Instant, _ segundos: Double) async {
        while !Task.isCancelled {
            let objetivo = voiceOver ? 1.5 : (prisa ? 0.15 : segundos)
            if ContinuousClock.now - inicio >= .seconds(objetivo) { return }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    private func anunciar(_ texto: String) {
        guard voiceOver else { return }
        AccessibilityNotification.Announcement(texto).post()
    }

    private func secuencia() async {
        isla = IslaDinamica.actual()
        abajo = IslaDinamica.ventana()?.safeAreaInsets.bottom ?? 0
        falloTemprano = nil
        // La carta sale ya (con un reintento silencioso); mientras tanto se anima.
        let servicio = app.service
        let rol = modelo.rolLimpio, ciudad = modelo.ciudadLimpia
        let busca = modelo.busca, ofrece = modelo.ofrece, regla = modelo.regla
        let peticion = Task {
            try await Self.enviar(servicio, rol: rol, ciudad: ciudad, busca: busca, ofrece: ofrece, regla: regla)
        }
        let actual = intento
        Task {
            if case .failure(let e) = await peticion.result, intento == actual { falloTemprano = e }
        }

        withAnimation(.easeOut(duration: 0.2)) { titular = "Enviando tu carta…" }
        if intento == 0 { await plegarYSellar() } else { await pausa(0.15) }
        guard !Task.isCancelled else { return }
        // Si la carta ya ha fallado, el sobre no despega.
        if let e = falloTemprano { manejarError(e); return }

        await volar()
        guard !Task.isCancelled else { return }
        await investigar(peticion)
    }

    /// 0 a 1,75 s: el texto se va, dos pliegues, la carta entra en el sobre, se cierra la solapa y cae el sello.
    private func plegarYSellar() async {
        if reduceMotion {
            await pausa(1.4)
            withAnimation(Theme.Motion.fundido) {
                cartaVisible = false; sobreVisible = true; cartaPuesta = true
                abre = 0; selloEscala = 1; selloOpacidad = 1
            }
            await pausa(0.15)
            tSello += 1
            await pausa(0.2)
            return
        }
        await pausa(0.15)
        withAnimation(.easeOut(duration: 0.12)) { textoCarta = 0 }
        await pausa(0.1)
        // Pliegue 1 (0,25 s)
        withAnimation(Theme.Motion.pliegue) { plegado = 0.5 }
        await pausa(0.25)
        tGolpe += 1
        // Pliegue 2 (0,5 s): aparece el sobre abierto detrás y la carta sube sobre él.
        withAnimation(Theme.Motion.pliegue) {
            plegado = 1
            cartaY = -(altoSobre / 2 + altoSobre * 0.29 + 14)
        }
        withAnimation(.smooth(duration: 0.25)) { sobreVisible = true }
        await pausa(0.25)
        tGolpe += 1
        // La carta entra (0,75 s)
        cartaMascara = true
        withAnimation(.easeIn(duration: 0.3)) { cartaY = -altoSobre / 2 + 8 + altoSobre * 0.29 }
        await pausa(0.3)
        cartaVisible = false; cartaPuesta = true
        await pausa(0.05)
        // Se cierra la solapa (1,1 s)
        withAnimation(.easeInOut(duration: 0.3)) { abre = 0 }
        await pausa(0.3)
        // Cae el sello (1,4 s): el golpe rígido va cuando toca, no cuando empieza a caer.
        withAnimation(.spring(duration: 0.3, bounce: 0.25)) { selloEscala = 1; selloOpacidad = 1 }
        await pausa(0.15)
        tSello += 1
        await pausa(0.2)
    }

    /// 1,75 a 2,9 s: succión, vuelo a la isla, la isla se abre al tocarla y dice "Enviada".
    private func volar() async {
        withAnimation(anim(.easeInOut(duration: 0.2))) { fase = .vuelo }
        if reduceMotion {
            await pausa(0.6)
            textoIsla = "Enviada"; checkIsla = true
            withAnimation(Theme.Motion.fundido) { sobreOpacidad = 0; islaAbierta = true }
            tLlega += 1
        } else {
            withAnimation(.easeIn(duration: 0.12)) { succion = CGSize(width: 0.7, height: 1.15) }
            await pausa(0.12)
            withAnimation(Theme.Motion.vuelo) {
                sobreY = islaLocal.midY - centroHueco.y
                sobreEscala = 126 / anchoSobre * 0.6
                succion = CGSize(width: 1, height: 1)
            }
            withAnimation(.easeIn(duration: 0.15).delay(0.4)) { sobreOpacidad = 0 }
            await pausa(0.48)
            // Contacto: la isla se traga el sobre y rebota al abrirse.
            tLlega += 1
            textoIsla = "Enviada"; checkIsla = true
            withAnimation(Theme.Motion.islaAbre) { islaAbierta = true }
        }
        await pausa(0.15)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.2)) { fase = .enviada; titular = "Enviada." }
        tEnviada += 1
        enviadaEn = .now
        anunciar("Carta enviada.")
        await pausa(0.4)
    }

    /// 2,9 s en adelante: cuatro pasos reales, cada uno con su evento de verdad.
    private func investigar(_ peticion: Task<RespuestaPerfil, any Error>) async {
        withAnimation(.easeInOut(duration: 0.6)) { fase = .investigando }
        withAnimation(.easeInOut(duration: 0.2)) { titular = "Kith te está leyendo." }
        listaVisible = true

        // 1. Tu carta: hasta que vuelve /api/perfil.
        empezar(.carta, detalle: [modelo.rolLimpio, modelo.ciudadLimpia].filter { !$0.isEmpty }.joined(separator: " · "),
                isla: "Leyendo tu carta")
        let t1 = ContinuousClock.now
        let r: RespuestaPerfil
        switch await peticion.result {
        case .success(let ok): r = ok
        case .failure(let e):
            guard !Task.isCancelled else { return }
            manejarError(e)
            return
        }
        guard !Task.isCancelled else { return }
        modelo.olvidarBorrador()
        app.usuario = r.usuario
        withAnimation(anim(Theme.Motion.paso)) { resultado = r }
        // Las propuestas salen ya: el motor tarda (~13 s) y así trabaja mientras ves los pasos.
        var largo = app.service
        if var api = largo as? APIClient { api.timeout = 30; largo = api }
        let servicioLargo = largo
        let inicioSemana = ContinuousClock.now
        let pedido = Task { await Self.pedirSemana(servicioLargo) }
        await minimo(desde: t1, 1.0)
        completar(.carta, progreso: 0.25, vibracion: 0)

        // 2. Tu perfil en Nova (si se importó) o lo que buscas.
        let u = r.usuario
        let nova = [u.puesto, u.empresa].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
        empezar(.perfil, detalle: u.novaImportado && !nova.isEmpty ? nova : modelo.resumenBusca,
                isla: u.novaImportado ? "Tu perfil en Nova" : "Qué buscas")
        await minimo(desde: .now, 0.9)
        completar(.perfil, progreso: 0.5, vibracion: 1)

        // 3. Tu comunidad, con su número real de personas.
        let n = r.candidatos
        empezar(.comunidad, detalle: n > 0 ? nil : "Ampliando la búsqueda",
                isla: n > 0 ? "Tu comunidad: \(n)" : "Tu comunidad")
        let t3 = ContinuousClock.now
        if n > 0 {
            if reduceMotion || voiceOver {
                valor = Double(n)
            } else {
                let d = prisa ? 0.3 : 1.2
                PatronAnillos.shared.contar(duracion: d)
                withAnimation(.timingCurve(0.2, 0.7, 0.2, 1, duration: d)) { valor = Double(n) }
            }
        }
        await minimo(desde: t3, 1.2)
        completar(.comunidad, progreso: 0.75, vibracion: 2)

        // 4. La elección: hasta que llegan las propuestas (tope 25 s).
        empezar(.eleccion, detalle: nil, isla: "Eligiendo…")
        let t4 = ContinuousClock.now
        let avisos = Task { await avisosEspera(desde: inicioSemana) }
        let semana = await pedido.value
        avisos.cancel()
        await minimo(desde: t4, 0.6)
        guard !Task.isCancelled else { return }
        await terminar(semana)
    }

    private func empezar(_ p: Paso, detalle d: String?, isla texto: String) {
        withAnimation(anim(Theme.Motion.paso)) {
            pasoActual = p
            if let d { detalle[p] = d }
            textoIsla = texto
            checkIsla = false
        }
        anunciar([titulo(p), d].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ". "))
    }

    private func completar(_ p: Paso, progreso: Double, vibracion: Int?) {
        withAnimation(anim(Theme.Motion.paso)) { _ = hechos.insert(p) }
        withAnimation(anim(.spring(duration: 0.45, bounce: 0))) { progresoIsla = progreso }
        if let vibracion { tPaso = PulsoPaso(n: vibracion, k: tPaso.k + 1) }
    }

    private func avisosEspera(desde inicio: ContinuousClock.Instant) async {
        for (segundos, texto) in [(8.0, "Claude lee los perfiles uno a uno…"), (18.0, "Casi está.")] {
            let falta = Duration.seconds(segundos) - (ContinuousClock.now - inicio)
            if falta > .zero { try? await Task.sleep(for: falta) }
            guard !Task.isCancelled else { return }
            withAnimation(anim(Theme.Motion.paso)) { detalle[.eleccion] = texto }
        }
    }

    /// "Hay alguien." y el sobre que cae de la isla; o "Seguimos buscando." Nunca acaba en error.
    private func terminar(_ semana: PropuestasSemana?) async {
        let hay = !(semana?.propuestas.isEmpty ?? true)
        if hay {
            // Dos éxitos separados al menos 3 s: si se ha ido rápido, se espera un poco.
            if let e = enviadaEn {
                let falta = Duration.seconds(3) - (ContinuousClock.now - e)
                if falta > .zero { try? await Task.sleep(for: falta) }
            }
            guard !Task.isCancelled else { return }
            withAnimation(anim(Theme.Motion.paso)) {
                _ = hechos.insert(.eleccion)
                fase = .final(exito: true)
                titular = "Hay alguien."
                subtitulo = "Tu café de esta semana está listo."
            }
            withAnimation(anim(.spring(duration: 0.45, bounce: 0))) { progresoIsla = 1 }
            tListo += 1
            anunciar("Hay alguien. Tu café de esta semana está listo.")
            withAnimation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.islaCierra) { islaAbierta = false }
            await pausa(0.2)
            if reduceMotion {
                entregada = true
                withAnimation(Theme.Motion.fundido) { entregaVisible = true }
            } else {
                entregaVisible = true
                await pausa(0.02)
                withAnimation(Theme.Motion.entrega) { entregada = true }
            }
            await pausa(0.55)
            tMedio += 1
            await pausa(0.15)
        } else {
            withAnimation(anim(Theme.Motion.paso)) {
                _ = hechos.insert(.eleccion)
                fase = .final(exito: false)
                titular = "Seguimos buscando."
                subtitulo = "Te escribimos en cuanto haya alguien que encaje."
            }
            tMedio += 1
            anunciar("Seguimos buscando. Te escribimos en cuanto haya alguien que encaje.")
            withAnimation(reduceMotion ? Theme.Motion.fundido : Theme.Motion.islaCierra) { islaAbierta = false }
            await pausa(1.6)
        }
        guard !Task.isCancelled else { return }
        if let semana { app.semanaInicial = semana }
        app.paso = .listo
    }

    /// Error de `/api/perfil`: si es de una respuesta, se vuelve a ese paso; si no, el sobre se queda sellado
    /// con "Enviar otra vez". Sin rojo, sin alerta y sin la pantalla de servidor caído.
    private func manejarError(_ e: any Error) {
        var texto: String?
        if let k = e as? KithError, case .servidor(let t) = k {
            if let paso = modelo.paso(paraError: t) {
                modelo.errorPaso[paso] = t
                volverA(paso)
                return
            }
            texto = t
        }
        tAviso += 1
        withAnimation(anim(Theme.Motion.islaCierra)) { islaAbierta = false }
        withAnimation(anim(Theme.Motion.vuelo)) {
            fase = .error(texto)
            titular = ""
            subtitulo = nil
            listaVisible = false
            pasoActual = nil
            hechos = []
            progresoIsla = 0
            sobreVisible = true
            cartaPuesta = true
            abre = 0; selloEscala = 1; selloOpacidad = 1
            sobreY = 0; sobreEscala = 1; sobreOpacidad = 1
            succion = CGSize(width: 1, height: 1)
        }
        anunciar("Tu carta no ha podido salir. Revisa la conexión y la mandamos otra vez.")
    }

    /// "Enviar otra vez": el sobre ya está sellado, así que se empieza en el vuelo.
    private func reintentar() {
        withAnimation(anim(Theme.Motion.paso)) {
            fase = .carta
            detalle = [:]
            resultado = nil
            valor = 0
            textoIsla = ""
            checkIsla = false
        }
        intento += 1
    }

    // MARK: Red

    /// `/api/perfil` con un reintento silencioso a los 600 ms (los errores del servidor no se reintentan).
    nonisolated private static func enviar(
        _ s: any KithService, rol: String, ciudad: String, busca: [String], ofrece: [String], regla: String?
    ) async throws -> RespuestaPerfil {
        do {
            return try await s.perfil(rol: rol, ciudad: ciudad, busca: busca, ofrece: ofrece, regla: regla)
        } catch {
            if let k = error as? KithError, case .servidor = k { throw error }
            try await Task.sleep(for: .milliseconds(600))
            return try await s.perfil(rol: rol, ciudad: ciudad, busca: busca, ofrece: ofrece, regla: regla)
        }
    }

    /// `/api/propuestas` con 30 s de timeout (el motor real tarda ~13 s) y tope de 25 s. Nunca toca `sinServidor`.
    nonisolated private static func pedirSemana(_ s: any KithService) async -> PropuestasSemana? {
        await withTaskGroup(of: PropuestasSemana?.self) { g in
            g.addTask { try? await s.propuestas() }
            g.addTask { try? await Task.sleep(for: .seconds(25)); return nil }
            let r = await g.next() ?? nil
            g.cancelAll()
            return r
        }
    }
}

/// La carta de papel, de una pieza y con la marca: blanco, esquinas continuas, membrete en una sola tinta.
/// La usa el envío (y puede usarla la pantalla de la carta, para que la que firmas sea la que vuela).
struct CartaPapel: View {
    let modelo: AltaModel
    /// El texto se va antes de plegar: solo se dobla papel en blanco.
    var opacidadTexto: Double = 1

    var body: some View {
        let forma = RoundedRectangle(cornerRadius: 24, style: .continuous)
        VStack(alignment: .leading, spacing: 12) {
            fila("Soy", [modelo.rolLimpio, modelo.ciudadLimpia].filter { !$0.isEmpty }.joined(separator: " en "))
            fila("Busco", modelo.resumenBusca)
            fila("Me piden consejo en", modelo.resumenOfrece)
            if let r = modelo.resumenRegla { fila("Si me escribe alguien", r) }
        }
        .padding(.trailing, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(opacidadTexto)
        .padding(18)
        .overlay(alignment: .topTrailing) {
            KithArtwork(mark: .symbol).fill(Theme.noche)
                .frame(width: 14, height: 15)
                .padding(16)
                .opacity(opacidadTexto)
                .accessibilityHidden(true)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.white, in: forma)
        .clipShape(forma)
        .shadow(color: Theme.noche.opacity(0.18), radius: 20, y: 10)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func fila(_ etiqueta: String, _ valor: String) -> some View {
        if !valor.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text(etiqueta)
                    .font(.kithDato(11, .semibold, relativeTo: .caption2))
                    .foregroundStyle(Theme.pizarra)
                Text(valor)
                    .font(.kithDisplay(16, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.noche)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
