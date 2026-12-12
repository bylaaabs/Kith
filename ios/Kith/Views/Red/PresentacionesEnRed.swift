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

/// Fila de entrada en Tus kith: abre las presentaciones de tu red. El número late una vez al aparecer, sin repetir.
struct PresentacionesEntrada: View {
    let pendientes: Int
    let abrir: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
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
                         ? "Conecta a dos personas de tu red"
                         : "\(pendientes) \(pendientes == 1 ? "presentación" : "presentaciones") esperando")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .contentTransition(.numericText())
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
        .animation(.smooth(duration: 0.3), value: pendientes)
        .onAppear { if !reducirMovimiento, pendientes > 0 { latido.toggle() } }
        .onChange(of: pendientes) { antes, ahora in
            if !reducirMovimiento, antes == 0, ahora > 0 { latido.toggle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(pendientes == 0 ? "" : "\(pendientes) pendientes")
        .accessibilityHint("Abre las presentaciones de tu red")
    }
}

/// Hoja con la pantalla de presentaciones, alimentada por el servidor (v1.4).
/// Los fallos de las acciones se enseñan en la ficha (la alerta de siempre no sale con una hoja abierta).
struct PresentacionesHoja: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    /// Nombre de la otra persona de cada conexión de tu red, por id de conexión.
    let nombres: [String: String]
    @State private var cargada = false
    @State private var falloCarga = false
    @State private var fallo: String?

    var body: some View {
        PresentacionesView(carga: carga, fallo: fallo, reintentar: { Task { await cargar() } }) { id, accion in
            await hacer(accion, en: id)
        }
        .task { await cargar() }
        .refreshable { await cargar() }
    }

    private var carga: PresentacionesView.Carga {
        guard cargada else { return .cargando }
        if app.presentaciones.isEmpty && falloCarga { return .error }
        return .datos(app.presentaciones.map {
            PresentacionVista($0, quien: $0.presenta?.nombre ?? nombres[$0.conexionId] ?? "Alguien de tu red")
        })
    }

    private func cargar() async {
        await app.cargarPresentaciones()
        falloCarga = app.errorMessage != nil
        if falloCarga { app.errorMessage = nil }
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
            app.errorMessage = "Bloquear y denunciar llega en la próxima versión."
            return false
        }
        if ok {
            fallo = nil
        } else {
            fallo = app.errorMessage ?? "No ha salido. Prueba otra vez."
            app.errorMessage = nil
        }
        return ok
    }
}

/// Yo › Ajustes, solo con el servidor en demo: el trío de presentaciones en dos iPhone.
struct DemoPresentacionesSection: View {
    @Environment(AppModel.self) private var app
    @State private var resultado: String?

    var body: some View {
        Section {
            Button("Entrar como Ana (\(DemoTrio.ana))") { Task { await entrar(DemoTrio.ana, "Ana") } }
            Button("Entrar como Bruno (\(DemoTrio.bruno))") { Task { await entrar(DemoTrio.bruno, "Bruno") } }
            Button("Adelantar 24 h") {
                Task { if await app.adelantar24h() { resultado = "Hecho: abre Tus kith › Presentaciones." } }
            }
            if app.papelVisto == .tePresentan {
                Button("Volver a mi papel") { Task { await app.volverAMiPapel() } }
            } else {
                Button("Ver como Carla") { Task { await app.verComo(.tePresentan) } }
            }
            if let resultado {
                Text(resultado).font(.kith(.footnote)).foregroundStyle(.secondary)
            }
        } header: {
            Text("Presentaciones")
        } footer: {
            Text("Ana presenta a Carla a Bruno. El iPhone A entra como Ana y el B como Bruno. «Adelantar 24 h» hace que salgan ya las presentaciones del último café.")
        }
    }

    private func entrar(_ persona: String, _ nombre: String) async {
        if await app.entrarComo(persona: persona) { resultado = "Ahora eres \(nombre) (\(persona))." }
    }
}
