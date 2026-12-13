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
    /// la hoja corta que lo explica con una sola acción. Con otra hoja abierta encima, también la hoja:
    /// cambiar de pestaña por debajo no se vería.
    func agitado(_ app: AppModel, en instante: Date) async {
        #if DEBUG
        if AgitarEjemplo.estado() != nil { mostrar(app, en: instante); return }
        #endif
        if Self.hayHojaAbierta() { mostrar(app, en: instante); return }
        let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) ?? []
        guard let e = lista.first(where: \.enCurso),
              e.dentro == true || UserDefaults.standard.bool(forKey: "kith.checkin.\(e.id)") || app.estaEnEvento(e),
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

/// "Agitar para conectar": la explicación corta cuando agitar no puede ir directo a la pantalla del evento
/// (sin evento: «Ver eventos»; sin check-in: «Estoy aquí», que entra y lleva a la sala). Cada agitado con la hoja abierta vuelve a buscar.
struct AgitarParaConectarView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let agitados: Int
    let instante: Date

    enum Estado: Equatable {
        case cargando
        case sinEvento(proximo: Evento?)
        case fuera(Evento)
        case buscando(Evento)
        case nadie(Evento)
        case match(Evento)
    }

    @State private var estado: Estado = .cargando
    @State private var respuesta: RespuestaAgitar?
    @State private var entrando = false
    @State private var abriendo = false
    @State private var quedadaEncuentro: Quedada?
    @State private var encuentroSinQuedada = false
    @State private var encounter = Encounter()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    icono
                    contenido
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.top, 12)
                .padding(.bottom, 32)
                .animation(reduceMotion ? .easeOut(duration: 0.2) : .smooth, value: estado)
            }
            .scrollContentBackground(.hidden)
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
        .sensoryFeedback(.success, trigger: respuesta?.propuesta?.id) { _, nuevo in nuevo != nil }
        .sensoryFeedback(Haptics.aviso, trigger: estado) { _, nuevo in if case .nadie = nuevo { true } else { false } }
        .task(id: agitados) { await empezar(en: instante) }
        .onAppear { app.mantenerPantalla(true) }
        .onDisappear { app.mantenerPantalla(false) }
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
    private var icono: some View {
        let buscando = if case .buscando = estado { true } else { false }
        let imagen = Image(systemName: "iphone.gen3.radiowaves.left.and.right")
            .font(.system(size: 64))
            .frame(width: 128, height: 128)
            .kithGlass(in: Circle())
            .accessibilityHidden(true)
        if reduceMotion {
            imagen
        } else if #available(iOS 18.0, *) {
            imagen.symbolEffect(.wiggle, options: .repeating, isActive: buscando)
        } else {
            imagen.symbolEffect(.pulse, isActive: buscando)
        }
    }

    @ViewBuilder
    private var contenido: some View {
        switch estado {
        case .cargando:
            texto("Buscando tu evento…", detalle: nil)
            ProgressView().tint(.white)
        case .sinEvento(let proximo):
            texto("Ahora no estás en ningún evento",
                  detalle: proximo.map { "Agitar sirve dentro de un evento. El próximo es \($0.nombre)\(Formato.diaYHora($0.empieza).map { ", \($0)" } ?? "")." }
                  ?? "Agitar sirve dentro de un evento: los dos agitáis a la vez y Kith os junta.")
            Button("Ver eventos", systemImage: "calendar") { irAEventos(nil) }
                .buttonStyle(BotonBlancoKith())
        case .fuera(let e):
            texto("Primero, entra en \(e.nombre)",
                  detalle: "Para agitar tienes que estar en \(e.lugar). Di que estás aquí y te llevamos a la sala.")
            Button { Task { await entrar(e) } } label: {
                if entrando { ProgressView().tint(Theme.noche).accessibilityLabel("Entrando en el evento") } else {
                    Label("Estoy aquí", systemImage: "mappin.circle")
                }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(entrando)
        case .buscando(let e):
            texto("Buscando a quien agitó contigo…", detalle: "\(e.nombre) · \(e.asistentes) aquí")
            ProgressView().tint(.white)
        case .nadie(let e):
            texto("Nadie ha agitado a la vez", detalle: "Agitad los dos a la vez, cerca. Puedes volver a agitar o tocar el botón.")
            botonOtraVez(e)
            botonVerEvento(e)
        case .match(let e):
            if let r = respuesta, let ficha = r.otro { tarjetaMatch(r, ficha: ficha) }
            botonVerEvento(e)
        }
    }

    private func texto(_ titulo: String, detalle: String?) -> some View {
        VStack(spacing: 8) {
            Text(titulo)
                .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                .accessibilityAddTraits(.isHeader)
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

    private func botonOtraVez(_ e: Evento) -> some View {
        Button {
            Task { await agitar(e, en: .now) }
        } label: {
            Label("Agitar otra vez", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.kithCristal)
        .accessibilityHint("Busca otra vez a quien agite a la vez que tú")
    }

    private func botonVerEvento(_ e: Evento) -> some View {
        Button("Ver el evento") { irAEventos(e) }
            .font(.kith(.subheadline, .semibold))
            .foregroundStyle(.white)
            .frame(minHeight: Theme.minTouch)
            .buttonStyle(.softPlain)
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
        .transition(reduceMotion ? .opacity : .scale(scale: 0.92).combined(with: .opacity))
    }

    // MARK: - Acciones

    /// El agitado que abrió la hoja ya cuenta: si hay evento y estás dentro, se busca pareja enseguida.
    private func empezar(en instante: Date) async {
        if case .buscando = estado { return }
        let actual: Evento
        switch estado {
        case .nadie(let e), .match(let e): actual = e
        default:
            estado = .cargando
            #if DEBUG
            if let ejemplo = AgitarEjemplo.estado() { estado = ejemplo.0; respuesta = ejemplo.1; return }
            #endif
            let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) ?? []
            guard let e = lista.first(where: \.enCurso) else {
                estado = .sinEvento(proximo: lista.filter(\.esProximo).min { ($0.fechaEmpieza ?? .distantFuture) < ($1.fechaEmpieza ?? .distantFuture) })
                return
            }
            actual = e
        }
        if dentro(actual) {
            // Si se tardó en cargar el evento, el instante del agitado ya no casa con el del otro (±3 s).
            await agitar(actual, en: Date.now.timeIntervalSince(instante) < 2 ? instante : .now)
        } else if app.estaEnEvento(actual) {
            await entrar(actual)
        } else {
            estado = .fuera(actual)
        }
    }

    /// Lo mismo que recuerda EventView: el check-in hecho en este iPhone, o el que confirma el servidor.
    private func dentro(_ e: Evento) -> Bool {
        e.dentro == true || UserDefaults.standard.bool(forKey: "kith.checkin.\(e.id)")
    }

    private func entrar(_ e: Evento) async {
        guard !entrando else { return }
        entrando = true
        defer { entrando = false }
        let id = e.id
        let posicion = app.ubicacion.posicion
        guard let n = await app.intentar({ try await $0.checkin(evento: id, posicion: posicion) }) else {
            estado = .fuera(e)
            return
        }
        UserDefaults.standard.set(true, forKey: "kith.checkin.\(id)")
        var nuevo = e
        if let n { nuevo.asistentes = n }
        nuevo.dentro = true
        // Ya dentro: a la pantalla del evento, donde se agita y se ve quién hay.
        irAEventos(nuevo)
    }

    private func agitar(_ e: Evento, en instante: Date) async {
        if case .buscando = estado { return }
        estado = .buscando(e)
        let id = e.id
        let posicion = app.ubicacion.posicion
        guard let r = await app.intentar({ try await $0.agitar(evento: id, en: instante, posicion: posicion) }) else {
            estado = .nadie(e)
            return
        }
        respuesta = r.otro == nil ? nil : r
        estado = r.otro == nil ? .nadie(e) : .match(e)
        AccessibilityNotification.Announcement(r.otro == nil ? "Nadie ha agitado a la vez." : "Habéis agitado a la vez.").post()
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

    private func irAEventos(_ e: Evento?) {
        app.selectedTab = .eventos
        EventosNav.shared.abrir = e
        dismiss()
    }
}

#if DEBUG
/// Para capturas: `-kithAgitar 1` abre la hoja al arrancar; `-kithAgitarEstado sin|fuera|nadie|match` fija lo que enseña.
enum AgitarEjemplo {
    static var lanzar: Bool { UserDefaults.standard.bool(forKey: "kithAgitar") }

    static func estado() -> (AgitarParaConectarView.Estado, RespuestaAgitar?)? {
        guard let modo = UserDefaults.standard.string(forKey: "kithAgitarEstado") else { return nil }
        let lista = EventosEjemplo.lista("eventos")
        let ahora = lista[0]
        switch modo {
        case "sin": return (.sinEvento(proximo: lista[1]), nil)
        case "fuera": return (.fuera(ahora), nil)
        case "nadie": return (.nadie(ahora), nil)
        case "match":
            let ficha = Ficha(rol: "Responsable de producto", nivel: "Senior", ciudad: "Madrid", sector: "Producto", distanciaKm: nil)
            let p = Propuesta(id: "pa1", otro: ficha, porqueParaTi: "Lleva dos años montando agentes de ventas, justo lo que tú quieres lanzar.",
                              porqueParaElOtro: "", pregunta: "¿Qué agente te gustaría tener mañana?", citas: [], estado: .match,
                              quedadaId: nil, semana: "2026-W50")
            return (.match(ahora), RespuestaAgitar(otro: ficha, propuesta: p))
        default: return nil
        }
    }
}
#endif
