import SwiftUI

/// Pantalla de presentaciones de tu red: pensada como hoja o fila dentro de Mi red (sin pestaña nueva).
/// La lista enseña filas compactas; al tocar una se abre la ficha en una hoja con el botón principal fijo abajo.
/// Recibe todo ya resuelto; quien la integre pasa los datos reales y reacciona a `accion`.
/// No pinta fondo: lo pone la hoja que la presenta (`FondoKith`), para no tener dos shaders a la vez.
struct PresentacionesView: View {
    enum Carga {
        case cargando
        case error
        case datos([PresentacionVista])
    }

    let carga: Carga
    /// Tus caminos: el grafo de tus kith con cada presentación. `nil` o vacío: solo la lista.
    var grafo: GrafoPresentaciones? = nil
    /// Mensaje del último fallo de una acción (del servidor), para enseñarlo en la ficha.
    var fallo: String?
    var reintentar: () -> Void = {}
    /// Botón de cerrar arriba a la derecha (la pantalla se abre a pantalla completa: sin tirar hacia abajo,
    /// que en la parte de arriba choca con el Centro de control).
    var cerrar: (() -> Void)? = nil

    /// Abre esta presentación al entrar (desde un nodo del grafo de Kith).
    var abrirAl: PresentacionVista.ID? = nil

    var accion: @MainActor (PresentacionVista.ID, PresentacionAccion) async -> Bool = { _, _ in true }

    @State private var intento = 0
    @State private var abierta: PresentacionVista.ID?
    @State private var enLista = false

    /// Hay mapa que enseñar: si no, solo la lista (cargando, error o vacía).
    private var conMapa: Bool {
        guard let grafo, !grafo.vacio, case .datos = carga else { return false }
        return true
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            cabecera
                .padding(.horizontal, Red.margin)
                .padding(.top, 12)
            if conMapa, !enLista, let grafo {
                GrafoPresentacionesView(grafo: grafo) { abierta = $0 }
                    .transition(.opacity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) { contenido }
                        .padding(.horizontal, Red.margin)
                        .padding(.bottom, 24)
                }
                .scrollBounceBehavior(.basedOnSize)
                .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.3), value: enLista)
        .entradaKith(0.12)
        .task {
            guard let abrirAl else { return }
            try? await Task.sleep(for: .milliseconds(350))
            abierta = abrirAl
        }
        .sheet(item: Binding(get: { vistaAbierta }, set: { abierta = $0?.id })) { vista in
            PresentacionDetalle(vista: vista, fallo: fallo) { await accion(vista.id, $0) }
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Presentaciones")
                    .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if let cerrar {
                    Button(action: cerrar) {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.18), in: Circle())
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                            .contentShape(Circle())
                    }
                    .accessibilityLabel("Cerrar")
                }
            }
            if let grafo, !grafo.vacio {
                Text(grafo.teTocan == 0 ? "Tus caminos a través de tus kith"
                     : grafo.teTocan == 1 ? "Tienes 1 camino esperándote" : "Tienes \(grafo.teTocan) caminos esperándote")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
            if conMapa {
                Picker("Ver", selection: $enLista) {
                    Text("Mapa").tag(false)
                    Text("Lista").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 220)
                .sensoryFeedback(.selection, trigger: enLista)
            }
        }
    }

    private var vistaAbierta: PresentacionVista? {
        guard case .datos(let todas) = carga, let abierta else { return nil }
        return todas.first { $0.id == abierta }
    }

    @ViewBuilder private var contenido: some View {
        switch carga {
        case .cargando:
            VStack(alignment: .leading, spacing: 12) {
                ForEach(0..<2, id: \.self) { _ in FilaFantasmaPresentacion() }
                Text("Buscando a quién presentarte…")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(.white)
                    .padding(.top, 4)
            }
            .accessibilityElement(children: .combine)
        case .error:
            VStack(alignment: .leading, spacing: 12) {
                Text("No hemos podido cargar.")
                    .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                    .foregroundStyle(.white)
                Text("Comprueba la conexión y prueba otra vez.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                Button("Probar otra vez") { intento += 1; reintentar() }
                    .buttonStyle(.redPrincipal)
                    .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 40)
            .sensoryFeedback(.selection, trigger: intento)
        case .datos(let todas):
            let visibles = todas.filter { $0.seMuestraEnLista() }
            if visibles.isEmpty {
                VStack(spacing: 14) {
                    DosTazas(size: 72)
                    Text("Nada por ahora")
                        .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                        .foregroundStyle(.white)
                    Text("Cuando alguien de tu red encaje con otra persona que conoces, aparece aquí.")
                        .font(.kithTexto(17, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 48)
                .accessibilityElement(children: .combine)
            } else {
                // Las caducadas se retiran con un fundido.
                VStack(spacing: 12) {
                    ForEach(Array(visibles.enumerated()), id: \.element.id) { indice, vista in
                        PresentacionCompacta(vista: vista) { abierta = vista.id }
                            .aparicion(indice)
                            .transition(.opacity)
                    }
                }
                .animation(.smooth(duration: 0.4), value: visibles.map(\.id))
                Text("Eso es todo esta semana.")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

/// Fila fantasma con la forma de `PresentacionCompacta` mientras carga.
private struct FilaFantasmaPresentacion: View {
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Circle().fill(Color.white.opacity(0.35)).frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 8) {
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 120, height: 10)
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 190, height: 14)
                Capsule().fill(Color.white.opacity(0.35)).frame(maxWidth: 230).frame(height: 10)
            }
            .padding(.top, 4)
        }
        .kithFila(padding: 16)
        .brilloCarga()
        .accessibilityHidden(true)
    }
}

/// Ficha en hoja: el contenido se desplaza y la acción principal queda fija abajo, flotando sobre las burbujas.
/// Cuando el servidor confirma presentar, proponer café o aceptar, corre la unión (una vez por presentación):
/// el punto viaja, al contacto vibra `.success` y salen burbujas, sale la frase de cierre y la hoja se cierra sola.
/// Un toque en cualquier sitio la salta. Con VoiceOver se anuncia y no se cierra sola: hay un botón "Listo".
struct PresentacionDetalle: View {
    let vista: PresentacionVista
    var fallo: String?
    var accion: AccionPresentacion = { _ in true }

    private enum Fase: Int, Comparable {
        case ninguna, viaje, contacto, cierre
        static func < (a: Fase, b: Fase) -> Bool { a.rawValue < b.rawValue }
    }

    @State private var pedido = false
    /// Un fallo fuera de los botones de abajo (bloquear, desde el menú): su mensaje sale encima de la barra.
    @State private var falloMenu = false
    @State private var avisos = 0
    @State private var fase = Fase.ninguna
    @State private var cierre: CierreUnion?
    @State private var disparo = 0
    @State private var exito = 0
    @AppStorage("kith.celebrados") private var celebrados = ""
    @Environment(\.dismiss) private var cerrar
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    var body: some View {
        let acciones = PresentacionAcciones(vista: vista, pedido: $pedido, fallo: fallo) { a in
            let ok = await accion(a)
            // `.success` una sola vez: al contacto de la unión o, si ya se celebró, al confirmar.
            if ok, !celebrar(a), fraseCierre(a) != nil { exito += 1 }
            return ok
        }
        ScrollView {
            PresentacionContenido(
                vista: vista, pedido: pedido || vista.pedida, revelarAlAparecer: false,
                unir: fase >= .viaje, contacto: fase >= .contacto,
                cierreUnion: fase >= .cierre ? cierre : nil
            ) { a in
                Task {
                    falloMenu = false
                    if !(await accion(a)) { falloMenu = true; avisos += 1 }
                }
            }
                .kithTarjeta(padding: 20)
                .padding(.horizontal, Red.margin)
                .padding(.vertical, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Group {
                if fase != .ninguna {
                    if voiceOver, fase >= .cierre {
                        Button("Listo") { cerrar() }.buttonStyle(.redPrincipal)
                    }
                } else {
                    VStack(spacing: 8) {
                        if falloMenu {
                            Text(fallo ?? "No ha salido. Prueba otra vez.")
                                .font(.kithTexto(15, .semibold))
                                .foregroundStyle(Theme.noche)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
                                .transition(.opacity)
                        }
                        if acciones.hayAcciones { acciones }
                    }
                }
            }
            .padding(.horizontal, Red.margin)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .overlay {
            // Durante la unión, un toque en cualquier sitio la termina y cierra.
            if fase != .ninguna, !voiceOver {
                Color.clear.contentShape(.rect)
                    .onTapGesture { saltar() }
                    .accessibilityHidden(true)
            }
        }
        .sensoryFeedback(Haptics.presentado, trigger: exito)
        .sensoryFeedback(Haptics.aviso, trigger: avisos)
        .animation(.smooth(duration: 0.3), value: falloMenu)
        .task(id: disparo) { await correrUnion() }
        .presentationBackground { FondoKith(fondo: .match) }
        .presentationCornerRadius(Theme.cardRadius)
        .presentationDragIndicator(.visible)
    }

    // MARK: La unión

    private var listaCelebrados: [String] { celebrados.split(separator: ",").map(String.init) }

    /// `true` si arranca la unión (la primera vez para esta presentación).
    private func celebrar(_ a: PresentacionAccion) -> Bool {
        guard let frase = fraseCierre(a), !listaCelebrados.contains(vista.id) else { return false }
        celebrados = (listaCelebrados + [vista.id]).suffix(200).joined(separator: ",")
        cierre = frase
        disparo += 1
        return true
    }

    private func correrUnion() async {
        guard disparo > 0, let cierre else { return }
        let fundido = Animation.easeInOut(duration: 0.2)
        if voiceOver {
            AccessibilityNotification.Announcement("\(cierre.titulo) \(cierre.detalle)").post()
        }
        withAnimation(reducirMovimiento ? fundido : .spring(duration: 0.55, bounce: 0.15)) { fase = .viaje }
        try? await Task.sleep(for: .seconds(0.55))
        guard !Task.isCancelled, fase == .viaje else { return }
        withAnimation(reducirMovimiento ? fundido : .spring(duration: 0.3, bounce: 0.3)) { fase = .contacto }
        exito += 1
        try? await Task.sleep(for: .seconds(0.2))
        guard !Task.isCancelled, fase == .contacto else { return }
        withAnimation(reducirMovimiento ? fundido : .smooth(duration: 0.4)) { fase = .cierre }
        guard !voiceOver else { return }
        try? await Task.sleep(for: .seconds(1.25))
        guard !Task.isCancelled else { return }
        cerrar()
    }

    /// Toque durante la unión: todo a su estado final, sin animación, y fuera.
    private func saltar() {
        if fase < .contacto { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        withTransaction(Transaction(animation: nil)) { fase = .cierre }
        cerrar()
    }

    private func fraseCierre(_ a: PresentacionAccion) -> CierreUnion? {
        let otra = vista.otra?.pila ?? "la otra persona"
        let quien = vista.quien.pila
        switch a {
        case .presentar:
            return CierreUnion(titulo: "Hecho. Le has abierto una puerta a \(otra).",
                               detalle: "\(otra.capitalizadaPrimera) decide. Si dice que sí, os avisamos.")
        case .proponerCafe:
            return CierreUnion(titulo: "Hecho. Has juntado a \(otra) y \(quien).",
                               detalle: "Si \(otra) acepta, Kith les busca sitio y hora.")
        case .aceptar:
            return CierreUnion(titulo: "Hecho. \(quien) se alegrará.",
                               detalle: vista.conCafe ? "Os buscamos sitio y hora." : "Se lo contamos a \(otra).")
        default:
            return nil
        }
    }
}

private extension String {
    var capitalizadaPrimera: String { prefix(1).uppercased() + dropFirst() }
}
