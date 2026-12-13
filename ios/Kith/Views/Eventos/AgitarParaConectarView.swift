import SwiftUI
import UIKit

/// Agitar a pantalla completa, en su propia ventana (como `AlertaKithVentana`): sale encima de todo, también de
/// otra hoja abierta. Al cerrarla, la ventana se esconde y la app vuelve a recibir el agitado del sistema.
@MainActor
final class AgitarVentana {
    static let shared = AgitarVentana()
    private(set) var ventana: UIWindow?
    private let modelo = Modelo()

    @Observable final class Modelo {
        var abierta = false
        /// Sube con cada agitado: la pantalla vuelve a buscar.
        var agitados = 0
        var instante: Date = .now
    }

    func mostrar(_ app: AppModel, en instante: Date) {
        modelo.instante = instante
        if ventana == nil {
            let escenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            guard let escena = escenas.first(where: { $0.activationState == .foregroundActive }) ?? escenas.first else { return }
            let v = UIWindow(windowScene: escena)
            // Por debajo de la alerta de Kith: un error sale encima.
            v.windowLevel = .normal + 1
            v.backgroundColor = .clear
            let host = UIHostingController(rootView: RaizAgitar(modelo: modelo, cerrar: { [weak self] in self?.esconder() })
                .environment(app))
            host.view.backgroundColor = .clear
            v.rootViewController = host
            ventana = v
        }
        ventana?.isHidden = false
        ventana?.makeKeyAndVisible()
        modelo.agitados += 1
        modelo.abierta = true
        AgitarGlobal.shared.enHoja = { [weak self] t in
            self?.modelo.instante = t
            self?.modelo.agitados += 1
        }
    }

    /// Agitado desde cualquier pantalla: siempre la pantalla de agitar. El servidor busca a quien agita a la vez
    /// cerca (en el evento o no); el check-in solo pone la etiqueta del evento.
    func agitado(_ app: AppModel, en instante: Date) async {
        mostrar(app, en: instante)
    }

    private func esconder() {
        AgitarGlobal.shared.enHoja = nil
        ventana?.isHidden = true
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first { $0 !== ventana && $0.windowLevel == .normal }?.makeKey()
    }
}

private struct RaizAgitar: View {
    @Bindable var modelo: AgitarVentana.Modelo
    let cerrar: () -> Void

    var body: some View {
        Color.clear
            .ignoresSafeArea()
            .fullScreenCover(isPresented: $modelo.abierta, onDismiss: cerrar) {
                AgitarParaConectarView(agitados: modelo.agitados, instante: modelo.instante)
            }
            .preferredColorScheme(.dark)
            .tint(Theme.accent)
    }
}

/// Agitar para conectar, a pantalla completa. Coreografía: agitado (el iPhone tiembla y saltan gotas) → buscando
/// (ondas de cristal, latido háptico) → encontrado (dos gotas se atraen) → fusión (chocan y se funden en el
/// símbolo de Kith) → la tarjeta de la otra persona sube y el encuentro (juntar los iPhone y revelar) se abre solo.
/// Cada agitado con la pantalla abierta vuelve a buscar.
struct AgitarParaConectarView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    let agitados: Int
    let instante: Date

    enum Estado: Equatable {
        case cargando
        case sinUbicacion(denegada: Bool)
        case buscando
        case nadie
        case match
        case error(String)
    }

    @State private var estado: Estado = .cargando
    @State private var respuesta: RespuestaAgitar?
    /// Ya se han fundido las gotas: sube la tarjeta.
    @State private var fundido = false
    @State private var abriendo = false
    @State private var quedadaEncuentro: Quedada?
    @State private var encuentroSinQuedada = false
    @State private var encounter = Encounter()
    @State private var haptica = HapticaAgitar()

    private var fase: AgitarEscena.Fase {
        switch estado {
        case .buscando, .cargando: .buscando
        case .match: .match
        case .nadie: .nadie
        default: .reposo
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                FondoKith(fondo: .faro)
                BurbujasKith(activa: fase == .buscando || fase == .match)
                    .ignoresSafeArea()
                VStack(spacing: 0) {
                    barra
                    Spacer(minLength: 0)
                    AgitarEscena(fase: fase, golpes: agitados, alto: min(420, geo.size.height * 0.46), escala: 1.55)
                    textos
                        .padding(.horizontal, Theme.margin)
                        .padding(.top, 8)
                    Spacer(minLength: 0)
                    abajo
                        .padding(.horizontal, Theme.margin)
                        .padding(.bottom, 16)
                }
                .foregroundStyle(.white)
            }
            .animation(reduceMotion ? .easeOut(duration: 0.2) : .smooth(duration: 0.45), value: estado)
            .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.6, bounce: 0.28), value: fundido)
        }
        .cubiertaKith()
        .statusBarHidden(fase == .match)
        .task(id: agitados) {
            haptica.preparar()
            if agitados > 0 { haptica.agitado() }
            await empezar(en: instante)
        }
        // Latido mientras busca: cada vez un poco más fuerte.
        .task(id: estado == .buscando || estado == .cargando) {
            guard estado == .buscando || estado == .cargando else { return }
            var n: Float = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(850))
                guard !Task.isCancelled else { return }
                haptica.latido(min(1, n / 6)); n += 1
            }
        }
        .onChange(of: estado) { _, nuevo in
            fundido = false
            guard nuevo == .match else { return }
            Task {
                try? await Task.sleep(for: .seconds(reduceMotion ? 0.2 : AgitarEscena.choque + 0.45))
                if estado == .match { fundido = true }
            }
        }
        // Con quedada, el encuentro se abre solo cuando la tarjeta ya se ha visto: un toque menos.
        .task(id: agitados * 1000 + (respuesta == nil ? 0 : 1)) {
            guard let qid = respuesta?.propuesta?.quedadaId else { return }
            try? await Task.sleep(for: .seconds(reduceMotion ? 1.6 : 3.4))
            // Cada agitado con match abre su encuentro, aunque la quedada sea la de otra vez (la demo se repite).
            _ = qid
            guard !Task.isCancelled, quedadaEncuentro == nil, !abriendo else { return }
            if let r = respuesta { await abrirEncuentro(r) }
        }
        .onAppear { app.mantenerPantalla(true) }
        .onDisappear { app.mantenerPantalla(false); app.ubicacion.parar(); haptica.parar() }
        .accessibilityAction(named: "Agitar otra vez") { AgitarGlobal.shared.agitado(forzado: true) }
        .fullScreenCover(item: $quedadaEncuentro) { q in
            EncounterFlowView(mode: .quedada(q), encounter: encounter)
        }
        .fullScreenCover(isPresented: $encuentroSinQuedada) {
            EncounterFlowView(mode: .encuentro, encounter: encounter)
        }
    }

    // MARK: - Piezas

    private var barra: some View {
        HStack {
            Button { dismiss() } label: { Image(systemName: "xmark") }
                .buttonStyle(.kithRedondo)
                .accessibilityLabel("Cerrar")
            Spacer()
            Text("Agitar para conectar")
                .font(.kithTexto(15, .bold))
                .foregroundStyle(Theme.blancoSuave)
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, 6)
        .opacity(fase == .match && !fundido ? 0 : 1)
    }

    private var textos: some View {
        let (titulo, detalle): (String, String?) = switch estado {
        case .cargando, .buscando: ("Buscando a quien agita contigo…", "Agitad a la vez, a unos pasos.")
        case .sinUbicacion: ("Activa la ubicación para agitar",
                             "Así sabemos que la otra persona está cerca de ti (a menos de 200 m). No guardamos dónde estás.")
        case .nadie: ("Nadie ha agitado a la vez", "Agitad los dos a la vez, cerca. Vuelve a agitar cuando estéis listos.")
        case .error(let m): ("No hemos podido buscar", "\(m) Vuelve a agitar para probar otra vez.")
        case .match: (fundido ? "¡Habéis agitado a la vez!" : "¡Alguien ha agitado contigo!", nil)
        }
        return VStack(spacing: 10) {
            Text(titulo)
                .font(.kithDisplay(fase == .match ? 32 : 28, .heavy, relativeTo: .title))
                .contentTransition(.opacity)
                .accessibilityAddTraits(.isHeader)
            if let detalle {
                Text(detalle)
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .transition(.opacity)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .id(titulo)
        .transition(.opacity.combined(with: .offset(y: 6)))
    }

    @ViewBuilder
    private var abajo: some View {
        switch estado {
        case .sinUbicacion(let denegada):
            Button("Activar la ubicación", systemImage: "location.fill") {
                if denegada, let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                else { Task { await empezar(en: .now) } }
            }
            .buttonStyle(BotonBlancoKith())
        case .match:
            if fundido, let r = respuesta, let ficha = r.otro {
                tarjetaMatch(r, ficha: ficha)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        default:
            // Agitar no tiene botón: solo la pista, abajo, en pequeño.
            Label("Agita el iPhone", systemImage: "iphone.gen3.radiowaves.left.and.right")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .opacity(estado == .nadie ? 1 : 0)
                .accessibilityHidden(true)
        }
    }

    private func tarjetaMatch(_ r: RespuestaAgitar, ficha: Ficha) -> some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                BlindAvatar()
                VStack(alignment: .leading, spacing: 2) {
                    Text(ficha.rol).font(.kithTexto(18, .bold))
                    if let porque = r.propuesta?.porqueParaTi {
                        Text(porque)
                            .font(.kithTexto(15, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                            .lineLimit(3)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            if let p = r.propuesta, !p.pregunta.isEmpty {
                Text("«\(p.pregunta)»")
                    .font(.kithTexto(17, .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                Task { await abrirEncuentro(r) }
            } label: {
                if abriendo {
                    ProgressView().tint(Theme.noche).accessibilityLabel("Abriendo el encuentro")
                } else {
                    Label("Juntad los iPhone", systemImage: "iphone.radiowaves.left.and.right")
                }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(abriendo)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithGlass(in: forma)
        .overlay(forma.strokeBorder(.white.opacity(0.8), lineWidth: 1.2))
    }

    // MARK: - Acciones

    /// El agitado que abrió la pantalla ya cuenta: se busca enseguida a quien agita a la vez cerca.
    /// La posición ayuda (sin ella, el servidor usa la del evento en el que estás o, en la demo, la sede).
    private func empezar(en instante: Date) async {
        if estado == .buscando { return }
        estado = .cargando
        respuesta = nil
        #if DEBUG
        if let ejemplo = AgitarEjemplo.estado() {
            try? await Task.sleep(for: .milliseconds(1400))
            estado = ejemplo.0; respuesta = ejemplo.1; return
        }
        #endif
        let posicion = await app.ubicacion.esperarPosicion(segundos: 3)
        estado = .buscando
        // Si se tardó en tener la ubicación, el instante del agitado ya no casa con el del otro: se usa ahora.
        let en = Date.now.timeIntervalSince(instante) < 2 ? instante : .now
        guard let r = await app.intentar(reintentos: 0, silencioso: true, { try await $0.agitarCerca(en: en, posicion: posicion) }) else {
            let mensaje = app.ultimoError ?? "Vuelve a agitar en un momento."
            estado = mensaje.localizedCaseInsensitiveContains("ubicación") ? .sinUbicacion(denegada: app.ubicacion.denegada) : .error(mensaje)
            return
        }
        respuesta = r.otro == nil ? nil : r
        estado = r.otro == nil ? .nadie : .match
        AccessibilityNotification.Announcement(r.otro == nil ? "Nadie ha agitado a la vez." : "Habéis agitado a la vez.").post()
    }

    /// Manda el servidor (`dentro`): la marca de este iPhone puede ser de otra cuenta. Solo sin ese dato
    /// (servidor viejo) vale el check-in recordado en el iPhone.
    static func dentro(_ e: Evento) -> Bool {
        e.dentro ?? UserDefaults.standard.bool(forKey: "kith.checkin.\(e.id)")
    }

    private func abrirEncuentro(_ r: RespuestaAgitar) async {
        guard !abriendo else { return }
        guard let qid = r.propuesta?.quedadaId else { encuentroSinQuedada = true; return }
        abriendo = true
        defer { abriendo = false }
        if let q = await app.intentar({ try await $0.quedada(id: qid) }) {
            EncuentroVisto.marcar(qid)
            quedadaEncuentro = q
        }
    }
}

/// Gotas de cristal de Kith que suben despacio por toda la pantalla, como burbujas: el ambiente mientras se
/// busca y en el match. Con «Reducir movimiento», nada.
struct BurbujasKith: View {
    let activa: Bool
    @Environment(\.accessibilityReduceMotion) private var reducir
    @State private var desde: Date = .now

    var body: some View {
        if reducir {
            Color.clear
        } else {
            TimelineView(.animation(paused: !activa)) { linea in
                let t = linea.date.timeIntervalSince(desde)
                Canvas { ctx, size in
                    for i in 0..<22 {
                        let periodo = 7 + 9 * Fisica.azar(41, i)
                        let p = ((t + periodo * Fisica.azar(43, i)) / periodo).truncatingRemainder(dividingBy: 1)
                        let x = size.width * Fisica.azar(47, i) + 18 * sin(t * (0.6 + Fisica.azar(53, i)) + Double(i))
                        let y = size.height * (1.08 - 1.16 * p)
                        let tam = 6 + 22 * Fisica.azar(59, i)
                        let alfa = 0.5 * sin(.pi * p) * min(1, t / 0.8)
                        let rect = CGRect(x: x - tam / 2, y: y - tam / 2, width: tam, height: tam)
                        ctx.fill(Path(ellipseIn: rect), with: .radialGradient(
                            Gradient(colors: [.white.opacity(alfa), Theme.cielo.opacity(0.55 * alfa), .white.opacity(0.05 * alfa)]),
                            center: CGPoint(x: rect.minX + tam * 0.35, y: rect.minY + tam * 0.3), startRadius: 0, endRadius: tam * 0.75))
                        ctx.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.35 * alfa)), lineWidth: 0.8)
                    }
                }
            }
            .opacity(activa ? 1 : 0)
            .animation(.easeInOut(duration: 0.8), value: activa)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

#if DEBUG
/// Para capturas: `-kithAgitar 1` agita al arrancar; `-kithAgitarEstado buscando|nadie|match|ubicacion|error` fija lo que enseña.
enum AgitarEjemplo {
    static var lanzar: Bool { UserDefaults.standard.bool(forKey: "kithAgitar") }

    static func estado() -> (AgitarParaConectarView.Estado, RespuestaAgitar?)? {
        guard let modo = UserDefaults.standard.string(forKey: "kithAgitarEstado") else { return nil }
        switch modo {
        case "buscando": return (.buscando, nil)
        case "nadie": return (.nadie, nil)
        case "ubicacion": return (.sinUbicacion(denegada: false), nil)
        case "error": return (.error("El servidor no responde."), nil)
        case "match":
            let ficha = Ficha(rol: "Responsable de producto", nivel: "Senior", ciudad: "Madrid", sector: "Producto", distanciaKm: nil)
            let p = Propuesta(id: "pa1", otro: ficha, porqueParaTi: "Lleva dos años montando agentes de ventas, justo lo que tú quieres lanzar.",
                              porqueParaElOtro: "", pregunta: "¿Qué agente te gustaría tener mañana?", citas: [], estado: .match,
                              quedadaId: nil, semana: "2026-W50")
            return (.match, RespuestaAgitar(otro: ficha, propuesta: p))
        default: return nil
        }
    }
}
#endif
