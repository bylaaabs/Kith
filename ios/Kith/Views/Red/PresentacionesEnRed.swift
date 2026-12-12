import SwiftUI

/// Trío de la demo de presentaciones (servidor con DEMO=1): Ana presenta a Carla a Bruno.
enum DemoTrio {
    static let ana = "R031"
    static let bruno = "R038"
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
        self.init(
            id: p.id, papel: papel, estado: estado,
            quien: Persona(nombre: quien),
            otra: p.otra.map { Persona(nombre: $0.nombre, fotoUrl: $0.fotoUrl) },
            porque: Porque(frase: p.porque),
            conCafe: p.conCafe, quedadaId: p.quedadaId
        )
    }
}

/// Tarjeta de entrada en Tus kith: abre las presentaciones de tu red.
struct PresentacionesEntrada: View {
    let pendientes: Int
    let abrir: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: abrir) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Presentaciones")
                        .font(.kithDisplay(17, .bold, relativeTo: .headline))
                        .foregroundStyle(Theme.textPrimary)
                    Text(pendientes == 0
                         ? "Gente de tu red que encaja con quien conoces"
                         : "\(pendientes) \(pendientes == 1 ? "presentación" : "presentaciones") para ti")
                        .font(.kithTexto(15)).foregroundStyle(Theme.textSecondary)
                        .contentTransition(.numericText(value: Double(pendientes)))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.kith(.subheadline, .semibold))
                    .foregroundStyle(Theme.cielo)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? nil : .spring(duration: 0.4, bounce: 0.3), value: pendientes)
        .accessibilityHint("Abre las presentaciones de tu red")
    }
}

/// Hoja con la pantalla de presentaciones, alimentada por el servidor (v1.4).
/// Cada logro (presentar, pedir, aceptar) vibra al confirmarlo el servidor y la lista cambia con un muelle.
struct PresentacionesHoja: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nombre de la otra persona de cada conexión de tu red, por id de conexión.
    let nombres: [String: String]
    @State private var cargada = false
    @State private var fallo = false
    /// Suben cuando el servidor confirma un logro o algo falla: disparan la vibración.
    @State private var logros = 0
    @State private var fallos = 0

    var body: some View {
        PresentacionesView(carga: carga, reintentar: { Task { await cargar() } }) { id, accion in
            Task { await hacer(accion, en: id) }
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.3), value: app.presentaciones)
        .sensoryFeedback(.success, trigger: logros)
        .sensoryFeedback(.error, trigger: fallos)
        .task { await cargar() }
        .refreshable { await cargar() }
    }

    private var carga: PresentacionesView.Carga {
        guard cargada else { return .cargando }
        if Self.enseñaError(fallo: fallo, vacia: app.presentaciones.isEmpty) { return .error }
        return .datos(app.presentaciones.map {
            PresentacionVista($0, quien: $0.presenta?.nombre ?? nombres[$0.conexionId] ?? "Alguien de tu red")
        })
    }

    /// Si la carga falla y no hay nada que enseñar, "Probar otra vez" en vez de un vacío engañoso.
    /// Si falla pero ya había lista, se queda la lista (la alerta de siempre avisa del error).
    nonisolated static func enseñaError(fallo: Bool, vacia: Bool) -> Bool { fallo && vacia }

    private func cargar() async {
        fallo = !(await app.cargarPresentaciones())
        cargada = true
    }

    private func hacer(_ accion: PresentacionAccion, en id: String) async {
        let ok: Bool
        switch accion {
        case .presentar: ok = await app.presentar(id, conCafe: false)
        case .proponerCafe: ok = await app.presentar(id, conCafe: true)
        case .pedirleAAna: ok = await app.pedir(id)
        case .aceptar: ok = await app.responder(presentacion: id, acepta: true)
        case .pasar:
            await app.responder(presentacion: id, acepta: false)
            return
        case .verCafe:
            app.quedadaAbierta = app.presentaciones.first { $0.id == id }?.quedadaId
            app.selectedTab = .quedadas
            dismiss()
            return
        case .bloquear:
            app.errorMessage = "Bloquear y denunciar llega en la próxima versión."
            return
        }
        if ok { logros += 1 } else { fallos += 1 }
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
            boton("Entrar como Ana (\(DemoTrio.ana))", "person.crop.circle", .ana) {
                await entrar(DemoTrio.ana, "Ana")
            }
            boton("Entrar como Bruno (\(DemoTrio.bruno))", "person.crop.circle", .bruno) {
                await entrar(DemoTrio.bruno, "Bruno")
            }
            boton("Adelantar 24 h", "clock.arrow.circlepath", .adelantar) {
                await app.adelantar24h()
                    ? Resultado(texto: "Hecho: abre Tus kith › Presentaciones.", ok: true)
                    : Resultado(texto: "No se ha podido adelantar. Prueba otra vez.", ok: false)
            }
            if app.papelVisto == .tePresentan {
                boton("Volver a mi papel", "arrow.uturn.backward", .volver) {
                    await app.volverAMiPapel()
                    return Resultado(texto: "Has vuelto a tu papel.", ok: app.papelVisto == nil)
                }
            } else {
                boton("Ver como Carla", "eye", .carla) {
                    await app.verComo(.tePresentan)
                    return app.papelVisto == .tePresentan
                        ? Resultado(texto: "Ahora ves la app como Carla.", ok: true)
                        : Resultado(texto: "No se ha podido cambiar a Carla.", ok: false)
                }
            }
            if let resultado {
                Label(resultado.texto, systemImage: resultado.ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.kith(.footnote))
                    .foregroundStyle(resultado.ok ? Theme.textSecondary : Theme.errorSobreNoche)
                    .id(resultado.texto)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }
        } header: {
            Text("Presentaciones")
        } footer: {
            Text("Ana presenta a Carla a Bruno. El iPhone A entra como Ana y el B como Bruno. «Adelantar 24 h» hace que salgan ya las presentaciones del último café.")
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
