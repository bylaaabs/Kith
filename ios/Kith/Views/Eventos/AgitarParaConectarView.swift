import SwiftUI
import UIKit

/// La hoja "Agitar para conectar" va en su propia ventana, como `AlertaKithVentana`: así sale encima de
/// cualquier pantalla, también de otra hoja abierta. Al cerrarla, la ventana se esconde.
@MainActor
final class AgitarVentana {
    static let shared = AgitarVentana()
    private var ventana: UIWindow?
    private let modelo = Modelo()

    @Observable final class Modelo {
        var abierta = false
        /// Sube con cada agitado: la hoja vuelve a buscar.
        var agitados = 0
        var instante: Date = .now
    }

    func mostrar(_ app: AppModel, en instante: Date) {
        modelo.instante = instante
        if ventana == nil {
            let escenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            guard let escena = escenas.first(where: { $0.activationState == .foregroundActive }) ?? escenas.first else { return }
            let v = UIWindow(windowScene: escena)
            // Por debajo de la alerta de Kith: un error sale encima de la hoja.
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

    /// Agitado desde cualquier pantalla: con un evento en curso en el que ya estás (o en cuya zona estás),
    /// va directo a su pantalla «Agita para descubrir» y el agitado cuenta. Sin evento o sin check-in,
    /// la hoja que agita en cualquier sitio (con quien agita cerca). Con otra hoja abierta encima, también
    /// la hoja: cambiar de pestaña por debajo no se vería.
    func agitado(_ app: AppModel, en instante: Date) async {
        #if DEBUG
        if AgitarEjemplo.estado() != nil { mostrar(app, en: instante); return }
        #endif
        if Self.hayHojaAbierta() { mostrar(app, en: instante); return }
        let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) ?? []
        guard let e = lista.first(where: \.enCurso),
              AgitarParaConectarView.dentro(e) || app.estaEnEvento(e),
              !Self.hayHojaAbierta() else {
            mostrar(app, en: instante)
            return
        }
        app.selectedTab = .eventos
        EventosNav.shared.abrirAgitando(e, en: instante)
    }

    /// Hay una hoja de la app abierta (ficha, valoración…) en la ventana principal.
    private static func hayHojaAbierta() -> Bool {
        let escenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return escenas.flatMap(\.windows).contains { v in
            !v.isHidden && v.windowLevel == .normal && v.rootViewController?.presentedViewController.map { !$0.isBeingDismissed } == true
        }
    }

    private func esconder() {
        AgitarGlobal.shared.enHoja = nil
        ventana?.isHidden = true
        // La ventana de la app vuelve a recibir el agitado del sistema.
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
            .sheet(isPresented: $modelo.abierta, onDismiss: cerrar) {
                AgitarParaConectarView(agitados: modelo.agitados, instante: modelo.instante)
            }
            .preferredColorScheme(.dark)
            .tint(Theme.accent)
    }
}

/// "Agitar para conectar" en cualquier sitio: busca a quien agita a la vez y cerca de ti (±5 s, ≤ 200 m).
/// Dentro de un evento con check-in se agita en su pantalla (EventView); aquí, el resto: sin evento, o con un
/// evento en curso en el que aún no has entrado (que se ofrece como segunda opción). Cada agitado con la hoja
/// abierta vuelve a buscar. Tras el match, el mismo encuentro (juntar los iPhone y revelar) que en el evento.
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
    /// Evento en curso en el que aún no has entrado: «Estoy en …» lleva a su sala.
    @State private var eventoSinEntrar: Evento?
    @State private var entrando = false
    @State private var abriendo = false
    @State private var quedadaEncuentro: Quedada?
    @State private var encuentroSinQuedada = false
    @State private var encounter = Encounter()

    private var fase: AgitarEscena.Fase {
        switch estado {
        case .buscando, .cargando: .buscando
        case .match: .match
        case .nadie: .nadie
        default: .reposo
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    AgitarEscena(fase: fase, golpes: agitados)
                    contenido
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 32)
                .animation(reduceMotion ? .easeOut(duration: 0.2) : .smooth, value: estado)
            }
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .background { FondoKith(fondo: .faro) }
            .navigationTitle("Agitar para conectar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                if #available(iOS 26, *) {
                    ToolbarItem(placement: .cancellationAction) { botonCerrar }.sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .cancellationAction) { botonCerrar }
                }
            }
        }
        .tint(.white)
        .presentationDetents([.large])
        .kithHoja(.faro)
        .task(id: agitados) { await empezar(en: instante) }
        .onAppear { app.mantenerPantalla(true) }
        .onDisappear { app.mantenerPantalla(false); app.ubicacion.parar() }
        // Con quedada, el encuentro se abre solo cuando termina la fusión: un toque menos (como en el evento).
        .task(id: respuesta?.propuesta?.id) {
            guard let qid = respuesta?.propuesta?.quedadaId else { return }
            try? await Task.sleep(for: .seconds(reduceMotion ? 1.2 : 2.4))
            guard !Task.isCancelled, EncuentroVisto.abrirSolo(quedadaId: qid, ocupado: quedadaEncuentro != nil || abriendo) else { return }
            if let r = respuesta { await abrirEncuentro(r) }
        }
        .fullScreenCover(item: $quedadaEncuentro) { q in
            EncounterFlowView(mode: .quedada(q), encounter: encounter)
        }
        .fullScreenCover(isPresented: $encuentroSinQuedada) {
            EncounterFlowView(mode: .encuentro, encounter: encounter)
        }
    }

    // MARK: - Piezas

    private var botonCerrar: some View {
        Button { dismiss() } label: { Image(systemName: "xmark") }
            .buttonStyle(.kithRedondo)
            .environment(\.cristalEnBarra, true)
            .accessibilityLabel("Cerrar")
    }

    @ViewBuilder
    private var contenido: some View {
        switch estado {
        case .cargando:
            texto("Agitando…", detalle: "Buscamos a quien agita a la vez cerca de ti.")
        case .buscando:
            texto("Buscando a quien agitó contigo…", detalle: "Agitad los dos a la vez, a unos pasos.")
        case .sinUbicacion(let denegada):
            texto("Activa la ubicación para agitar",
                  detalle: "Así sabemos que la otra persona está cerca de ti (a menos de 200 m). No guardamos dónde estás.")
            Button("Activar la ubicación", systemImage: "location.fill") {
                if denegada, let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                else { Task { await empezar(en: .now) } }
            }
            .buttonStyle(BotonBlancoKith())
            botonEvento
        case .nadie:
            texto("Nadie ha agitado a la vez", detalle: "Agitad los dos a la vez, cerca. Vuelve a agitar cuando estéis listos.")
            botonEvento
        case .error(let mensaje):
            texto("No hemos podido buscar", detalle: "\(mensaje) Vuelve a agitar para probar otra vez.")
            botonEvento
        case .match:
            if let r = respuesta, let ficha = r.otro { tarjetaMatch(r, ficha: ficha) }
        }
    }

    /// Con un evento en curso en el que aún no has entrado: entrar y agitar en su sala.
    @ViewBuilder
    private var botonEvento: some View {
        if let e = eventoSinEntrar {
            Button { Task { await entrar(e) } } label: {
                if entrando { ProgressView().tint(.white).accessibilityLabel("Entrando en el evento") } else {
                    Label("Estoy en \(e.nombre)", systemImage: "mappin.circle")
                }
            }
            .buttonStyle(.kithCristal)
            .disabled(entrando)
            .accessibilityHint("Entra en el evento y agita en su sala")
        }
    }

    private func texto(_ titulo: String, detalle: String?) -> some View {
        VStack(spacing: 8) {
            Text(titulo)
                .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                .accessibilityAddTraits(.isHeader)
                .contentTransition(.opacity)
            if let detalle {
                Text(detalle)
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .transition(.opacity)
    }

    private func tarjetaMatch(_ r: RespuestaAgitar, ficha: Ficha) -> some View {
        let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 14) {
            Text("¡Habéis agitado a la vez!")
                .font(.kithDisplay(24, .heavy, relativeTo: .title3))
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 12) {
                BlindAvatar()
                VStack(alignment: .leading, spacing: 2) {
                    Text(ficha.rol).font(.kithTexto(17, .bold))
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
        .overlay(forma.strokeBorder(.white, lineWidth: 1.5))
        .transition(reduceMotion ? .opacity : .asymmetric(
            insertion: .scale(scale: 0.9, anchor: .top).combined(with: .opacity).animation(.spring(duration: 0.55, bounce: 0.3).delay(AgitarEscena.choque)),
            removal: .opacity))
    }

    // MARK: - Acciones

    /// El agitado que abrió la hoja ya cuenta: se busca enseguida. En un evento con check-in, en su sala;
    /// si no, a quien agite cerca (hace falta la ubicación).
    private func empezar(en instante: Date) async {
        if estado == .buscando { return }
        estado = .cargando
        respuesta = nil
        #if DEBUG
        if let ejemplo = AgitarEjemplo.estado() {
            eventoSinEntrar = ejemplo.2
            try? await Task.sleep(for: .milliseconds(900))
            estado = ejemplo.0; respuesta = ejemplo.1; return
        }
        #endif
        let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) ?? []
        let enCurso = lista.first(where: \.enCurso)
        if let e = enCurso, Self.dentro(e) {
            await agitar(en: instante) { [id = e.id] servicio, en, pos in try await servicio.agitar(evento: id, en: en, posicion: pos) }
            return
        }
        eventoSinEntrar = enCurso
        await agitar(en: instante, cerca: true) { servicio, en, pos in
            guard let pos else { throw KithError.servidor("Sin ubicación") }
            return try await servicio.agitarCerca(en: en, posicion: pos)
        }
    }

    /// Manda el servidor (`dentro`): la marca de este iPhone puede ser de otra cuenta. Solo sin ese dato
    /// (servidor viejo) vale el check-in recordado en el iPhone.
    static func dentro(_ e: Evento) -> Bool {
        e.dentro ?? UserDefaults.standard.bool(forKey: "kith.checkin.\(e.id)")
    }

    private func agitar(en instante: Date, cerca: Bool = false,
                        _ op: @escaping @Sendable (any KithService, Date, PosicionGPS?) async throws -> RespuestaAgitar) async {
        var posicion = app.ubicacion.posicion
        if cerca {
            posicion = await app.ubicacion.esperarPosicion()
            guard posicion != nil else {
                estado = .sinUbicacion(denegada: app.ubicacion.denegada)
                AccessibilityNotification.Announcement("Activa la ubicación para agitar.").post()
                return
            }
        }
        estado = .buscando
        // Si se tardó en tener la ubicación, el instante del agitado ya no casa con el del otro: se usa ahora.
        let en = Date.now.timeIntervalSince(instante) < 2 ? instante : .now
        let pos = posicion
        guard let r = await app.intentar(reintentos: 0, silencioso: true, { try await op($0, en, pos) }) else {
            let mensaje = app.ultimoError ?? "Vuelve a agitar en un momento."
            estado = mensaje.localizedCaseInsensitiveContains("ubicación") ? .sinUbicacion(denegada: app.ubicacion.denegada) : .error(mensaje)
            return
        }
        respuesta = r.otro == nil ? nil : r
        estado = r.otro == nil ? .nadie : .match
        AccessibilityNotification.Announcement(r.otro == nil ? "Nadie ha agitado a la vez." : "Habéis agitado a la vez.").post()
    }

    private func entrar(_ e: Evento) async {
        guard !entrando else { return }
        entrando = true
        defer { entrando = false }
        let id = e.id
        let posicion = app.ubicacion.posicion
        guard let n = await app.intentar({ try await $0.checkin(evento: id, posicion: posicion) }) else { return }
        UserDefaults.standard.set(true, forKey: "kith.checkin.\(id)")
        var nuevo = e
        if let n { nuevo.asistentes = n }
        nuevo.dentro = true
        // Ya dentro: a la pantalla del evento, donde se agita y se ve quién hay.
        app.selectedTab = .eventos
        EventosNav.shared.abrir = nuevo
        dismiss()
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

#if DEBUG
/// Para capturas: `-kithAgitar 1` agita al arrancar; `-kithAgitarEstado buscando|nadie|match|ubicacion|error` fija lo que enseña.
enum AgitarEjemplo {
    static var lanzar: Bool { UserDefaults.standard.bool(forKey: "kithAgitar") }

    static func estado() -> (AgitarParaConectarView.Estado, RespuestaAgitar?, Evento?)? {
        guard let modo = UserDefaults.standard.string(forKey: "kithAgitarEstado") else { return nil }
        let ahora = EventosEjemplo.lista("eventos")[0]
        switch modo {
        case "buscando": return (.buscando, nil, nil)
        case "nadie": return (.nadie, nil, ahora)
        case "ubicacion": return (.sinUbicacion(denegada: false), nil, ahora)
        case "error": return (.error("El servidor no responde."), nil, nil)
        case "match":
            let ficha = Ficha(rol: "Responsable de producto", nivel: "Senior", ciudad: "Madrid", sector: "Producto", distanciaKm: nil)
            let p = Propuesta(id: "pa1", otro: ficha, porqueParaTi: "Lleva dos años montando agentes de ventas, justo lo que tú quieres lanzar.",
                              porqueParaElOtro: "", pregunta: "¿Qué agente te gustaría tener mañana?", citas: [], estado: .match,
                              quedadaId: nil, semana: "2026-W50")
            return (.match, RespuestaAgitar(otro: ficha, propuesta: p), nil)
        default: return nil
        }
    }
}
#endif
