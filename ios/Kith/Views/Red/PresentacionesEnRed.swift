import SwiftUI

/// Trío de la demo de presentaciones (servidor con DEMO=1). En el código son Ana (presenta), Bruno (recibe)
/// y Carla (presentada); en el kit son Thomas L. (R031), Rubén H. (R038) y Carla V. (R037), que es lo que se ve en la app.
enum DemoTrio {
    static let ana = "R031"
    static let bruno = "R038"
    static let nombreAna = "Thomas"
    static let nombreBruno = "Rubén"
    static let nombreCarla = "Carla"
}

extension PresentacionVista {
    /// Del modelo del servidor a la vista. `quien` es la otra persona del café (Bruno para Ana, Ana para Bruno);
    /// Carla no tiene esa conexión, así que le llega el nombre genérico.
    init(_ p: Presentacion, quien: String) {
        let papel: Papel = switch p.papel {
        case .presentas: .presentas
        case .recibes: .recibes
        case .tePresentan: .tePresentan
        }
        let estado: Estado = switch p.estado {
        case .sugerida: .sugerida
        case .propuesta: .propuesta
        case .aceptada: .aceptada
        case .rechazada: .rechazada
        }
        let otra = p.otra.map { Persona(nombre: $0.nombre, fotoUrl: $0.fotoUrl) }
        // La cita siempre son palabras de Carla: para ella, suyas; para Ana y Bruno, de Carla.
        // Si el porqué ya la lleva entre comillas (el texto del servidor), no se repite debajo.
        let cita = p.cita.flatMap { p.porque.contains($0) ? nil : $0 }
        let citaDe: String? = cita == nil ? nil : papel == .tePresentan ? "Palabras tuyas" : "Palabras de \(otra?.pila ?? "ella")"
        self.init(
            id: p.id, papel: papel, estado: estado,
            quien: Persona(nombre: quien),
            otra: otra,
            porque: Porque(frase: p.porque, cita: cita, citaDe: citaDe),
            conCafe: p.conCafe, quedadaId: p.quedadaId,
            pedida: p.pedida
        )
    }
}

/// Fila de entrada en Tus kith: abre las presentaciones de tu red. El número late una vez al aparecer, sin repetir.
struct PresentacionesEntrada: View {
    let pendientes: Int
    let abrir: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var latido = false

    var body: some View {
        Button(action: abrir) {
            HStack(spacing: 12) {
                Image("KithRed")
                    .resizable().scaledToFit()
                    .frame(width: 36, height: 36)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Presentaciones")
                        .font(.kithDisplay(17, .bold, relativeTo: .headline))
                        .foregroundStyle(.white)
                    Text(pendientes == 0
                         ? "Gente de tu red que encaja con quien conoces"
                         : "\(pendientes) \(pendientes == 1 ? "presentación" : "presentaciones") esperando")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .contentTransition(.numericText(value: Double(pendientes)))
                }
                Spacer(minLength: 0)
                if pendientes > 0 {
                    Text("\(pendientes)")
                        .font(.kithDato(15, .bold))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 8)
                        .frame(minWidth: 28, minHeight: 28)
                        .background(Color.white, in: .capsule)
                        .contentTransition(.numericText())
                        .keyframeAnimator(initialValue: 1.0, trigger: latido) { insignia, escala in
                            insignia.scaleEffect(escala)
                        } keyframes: { _ in
                            SpringKeyframe(1.08, duration: 0.2, spring: .init(duration: 0.4, bounce: 0.3))
                            SpringKeyframe(1, duration: 0.2, spring: .init(duration: 0.4, bounce: 0.3))
                        }
                        .accessibilityHidden(true)
                }
                Image(systemName: "chevron.right")
                    .font(.kith(.subheadline, .semibold))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            .kithFila(padding: 16)
            .contentShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
        }
        .buttonStyle(.softPlain)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.4, bounce: 0.3), value: pendientes)
        .onAppear { if !reduceMotion, pendientes > 0 { latido.toggle() } }
        .onChange(of: pendientes) { antes, ahora in
            if !reduceMotion, antes == 0, ahora > 0 { latido.toggle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(pendientes == 0 ? "" : "\(pendientes) pendientes")
        .accessibilityHint("Abre las presentaciones de tu red")
    }
}

/// Hoja con la pantalla de presentaciones, alimentada por el servidor (v1.4).
/// Cada logro (presentar, pedir, aceptar) vibra al confirmarlo el servidor y la lista cambia con un muelle.
/// Los fallos de las acciones se enseñan en la ficha (la alerta de siempre no sale con una hoja abierta).
struct PresentacionesHoja: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nombre de la otra persona de cada conexión de tu red, por id de conexión.
    let nombres: [String: String]
    /// Tus kith, para dibujar el grafo.
    var red: [Conexion] = []
    /// Desde la campana de Kith: solo la lista (el grafo ya está en la pantalla de debajo).
    var conMapa = true
    /// Presentación que se abre al entrar (tocada en el grafo).
    var abrirAl: String? = nil
    @State private var cargada = false
    @State private var falloCarga = false
    /// Mensaje del último fallo de una acción, para la ficha.
    @State private var fallo: String?
    /// Sube cuando el servidor confirma una petición de Bruno: dispara la vibración.
    /// Los fallos vibran en la ficha (`PresentacionAcciones`), para no repetir.
    @State private var logros = 0

    var body: some View {
        PresentacionesView(carga: carga, grafo: conMapa ? GrafoPresentaciones.desde(red: red, presentaciones: app.presentaciones) : nil,
                           fallo: fallo, reintentar: { Task { await cargar() } }, cerrar: { dismiss() }, abrirAl: abrirAl) { id, accion in
            await hacer(accion, en: id)
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.3), value: app.presentaciones)
        .sensoryFeedback(.success, trigger: logros)
        .task(id: app.recargas) { await cargar() }
        .refreshable { await cargar() }
        // En vivo, como Quedadas: mientras algo depende del otro iPhone (Ana presenta, Carla contesta, Bruno lo pide),
        // se vuelve a preguntar cada 2,5 s sin alertas. La ficha abierta recibe la vista nueva y corre el revelado.
        .task(id: app.presentacionesEnEspera) {
            guard app.presentacionesEnEspera else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2.5))
                guard !Task.isCancelled else { return }
                await app.cargarPresentaciones(silencioso: true)
            }
        }
    }

    private var carga: PresentacionesView.Carga {
        guard cargada else { return .cargando }
        if Self.enseñaError(fallo: falloCarga, vacia: app.presentaciones.isEmpty) { return .error }
        return .datos(app.presentaciones.map {
            PresentacionVista($0, quien: $0.presenta?.nombre ?? nombres[$0.conexionId] ?? "Alguien de tu red")
        })
    }

    /// Si la carga falla y no hay nada que enseñar, "Probar otra vez" en vez de un vacío engañoso.
    /// Si falla pero ya había lista, se queda la lista (la alerta de siempre avisa del error).
    nonisolated static func enseñaError(fallo: Bool, vacia: Bool) -> Bool { fallo && vacia }

    private func cargar() async {
        falloCarga = !(await app.cargarPresentaciones())
        cargada = true
    }

    /// `true` si el servidor ha dicho que sí. Si no, el mensaje pasa a la ficha y no queda en la alerta.
    private func hacer(_ accion: PresentacionAccion, en id: String) async -> Bool {
        let ok: Bool
        switch accion {
        case .presentar: ok = await app.presentar(id, conCafe: false)
        case .proponerCafe: ok = await app.presentar(id, conCafe: true)
        case .pedirleAAna: ok = await app.pedir(id)
        case .aceptar: ok = await app.responder(presentacion: id, acepta: true)
        case .pasar: ok = await app.responder(presentacion: id, acepta: false)
        case .verCafe:
            app.quedadaAbierta = app.presentaciones.first { $0.id == id }?.quedadaId
            app.selectedTab = .quedadas
            dismiss()
            return true
        case .bloquear:
            ok = await app.bloquear(presentacion: id)
            if ok {
                fallo = nil
                logros += 1
                AccessibilityNotification.Announcement("Bloqueado y denunciado. No os volveremos a presentar.").post()
                return true
            }
        }
        if ok {
            fallo = nil
            // Presentar, proponer café y aceptar vibran en la ficha, al contacto de la unión.
            if accion == .pedirleAAna { logros += 1 }
        } else {
            fallo = app.errorMessage ?? "No ha salido. Prueba otra vez."
            app.errorMessage = nil
        }
        return ok
    }
}

/// Yo › Ajustes, solo con el servidor en demo: el trío de presentaciones en dos iPhone.
/// Cada botón responde al momento: se queda en espera mientras habla con el servidor, vibra al acabar y deja una línea de resultado.
struct DemoPresentacionesSection: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var resultado: Resultado?
    @State private var enCurso: Paso?
    @State private var logros = 0
    @State private var fallos = 0

    enum Paso: Hashable { case ana, bruno, adelantar, carla, volver }

    struct Resultado: Equatable {
        let texto: String
        let ok: Bool
    }

    var body: some View {
        Section {
            boton("Entrar como \(DemoTrio.nombreAna) (presenta)", "person.crop.circle", .ana) {
                await entrar(DemoTrio.ana, DemoTrio.nombreAna)
            }
            boton("Entrar como \(DemoTrio.nombreBruno) (recibe)", "person.crop.circle", .bruno) {
                await entrar(DemoTrio.bruno, DemoTrio.nombreBruno)
            }
            boton("Adelantar 24 h", "clock.arrow.circlepath", .adelantar) {
                await app.adelantar24h()
                    ? Resultado(texto: "Hecho: abre Tus kith › Presentaciones.", ok: true)
                    : Resultado(texto: "No se ha podido adelantar. Prueba otra vez.", ok: false)
            }
            if app.papelVisto == .tePresentan {
                boton("Volver a mi papel", "arrow.uturn.backward", .volver) {
                    // Si va bien, las pestañas se recargan y Tus kith lo confirma: aquí solo se llega a ver el fallo.
                    await app.volverAMiPapel()
                    let ok = app.papelVisto == nil
                    return Resultado(texto: ok ? "Has vuelto a tu papel." : "No se ha podido volver a tu papel.", ok: ok)
                }
            } else {
                boton("Ver como \(DemoTrio.nombreCarla) (presentada)", "eye", .carla) {
                    await app.verComo(.tePresentan)
                    return app.papelVisto == .tePresentan
                        ? Resultado(texto: "Ahora ves la app como \(DemoTrio.nombreCarla).", ok: true)
                        : Resultado(texto: "No se ha podido cambiar a \(DemoTrio.nombreCarla).", ok: false)
                }
            }
            if let resultado {
                Label(resultado.texto, systemImage: resultado.ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.kith(.footnote))
                    .foregroundStyle(resultado.ok ? Theme.blancoSuave : Theme.errorSobreNoche)
                    .id(resultado.texto)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }
        } header: {
            Text("Presentaciones")
        } footer: {
            Text("\(DemoTrio.nombreAna) presenta a \(DemoTrio.nombreCarla) a \(DemoTrio.nombreBruno). El iPhone A entra como \(DemoTrio.nombreAna) y el B como \(DemoTrio.nombreBruno). «Adelantar 24 h» hace que salgan ya las presentaciones del último café. \(DemoTrio.nombreCarla) acepta sola a los pocos segundos.")
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.4, bounce: 0.3), value: resultado)
        .animation(.easeInOut(duration: 0.2), value: enCurso)
        .sensoryFeedback(Haptics.pulsar, trigger: enCurso) { _, nuevo in nuevo != nil }
        .sensoryFeedback(.success, trigger: logros)
        .sensoryFeedback(.error, trigger: fallos)
    }

    /// Botón con espera visible: mientras uno trabaja, los demás se bloquean para no cruzar sesiones.
    private func boton(_ titulo: String, _ icono: String, _ paso: Paso, _ hacer: @escaping @MainActor () async -> Resultado) -> some View {
        Button {
            guard enCurso == nil else { return }
            enCurso = paso
            Task {
                let r = await hacer()
                enCurso = nil
                resultado = r
                if r.ok { logros += 1 } else { fallos += 1 }
            }
        } label: {
            HStack {
                Label(titulo, systemImage: icono)
                Spacer(minLength: 8)
                if enCurso == paso {
                    ProgressView().transition(.opacity)
                }
            }
        }
        .disabled(enCurso != nil && enCurso != paso)
    }

    private func entrar(_ persona: String, _ nombre: String) async -> Resultado {
        await app.entrarComo(persona: persona)
            ? Resultado(texto: "Ahora eres \(nombre) (\(persona)).", ok: true)
            : Resultado(texto: "No se ha podido entrar como \(nombre).", ok: false)
    }
}
