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
        .accessibilityHint("Abre las presentaciones de tu red")
    }
}

/// Hoja con la pantalla de presentaciones, alimentada por el servidor (v1.4).
struct PresentacionesHoja: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    /// Nombre de la otra persona de cada conexión de tu red, por id de conexión.
    let nombres: [String: String]
    @State private var cargada = false

    var body: some View {
        PresentacionesView(carga: carga, reintentar: { Task { await cargar() } }) { id, accion in
            Task { await hacer(accion, en: id) }
        }
        .task { await cargar() }
        .refreshable { await cargar() }
    }

    private var carga: PresentacionesView.Carga {
        guard cargada else { return .cargando }
        return .datos(app.presentaciones.map {
            PresentacionVista($0, quien: $0.presenta?.nombre ?? nombres[$0.conexionId] ?? "Alguien de tu red")
        })
    }

    private func cargar() async {
        await app.cargarPresentaciones()
        cargada = true
    }

    private func hacer(_ accion: PresentacionAccion, en id: String) async {
        switch accion {
        case .presentar: await app.presentar(id, conCafe: false)
        case .proponerCafe: await app.presentar(id, conCafe: true)
        case .pedirleAAna: await app.pedir(id)
        case .aceptar: await app.responder(presentacion: id, acepta: true)
        case .pasar: await app.responder(presentacion: id, acepta: false)
        case .verCafe:
            app.quedadaAbierta = app.presentaciones.first { $0.id == id }?.quedadaId
            app.selectedTab = .quedadas
            dismiss()
        case .bloquear:
            app.errorMessage = "Bloquear y denunciar llega en la próxima versión."
        }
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
                Text(resultado).font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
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
