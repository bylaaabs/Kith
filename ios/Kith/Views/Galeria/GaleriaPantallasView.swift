import SwiftUI

/// Yo › Ajustes › Diseño › Ver todas las pantallas: cada pantalla real de la app, abierta con datos de muestra
/// (`MuestrasKith`) para revisar el diseño sin servidor. Solo para mirar: usa un `AppModel` aparte y nada sale a la red.
struct GaleriaPantallasView: View {
    @Environment(AppModel.self) private var appReal
    @State private var abierta: PantallaGaleria?
    @State private var toques = 0
    @State private var pantallas = PantallaGaleria.todas

    private let columnas = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 26) {
                Text("Cada pantalla abre la vista real con datos de muestra. Para volver, toca «Galería» arriba (se puede arrastrar si tapa algo) o desliza la hoja hacia abajo.")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                ForEach(AreaGaleria.allCases) { area in
                    VStack(alignment: .leading, spacing: 12) {
                        Label(area.titulo, systemImage: area.simbolo)
                            .font(.kith(.headline, .bold))
                            .accessibilityAddTraits(.isHeader)
                        LazyVGrid(columns: columnas, spacing: 12) {
                            ForEach(pantallas.filter { $0.area == area }) { p in
                                tarjeta(p)
                            }
                        }
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 16)
        }
        .background { FondoKith(fondo: .datos) }
        .navigationTitle("Todas las pantallas")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(Haptics.elegir, trigger: toques)
        #if DEBUG
        // Capturas: `-kithAbrir galeria -kithGaleria <id>` abre esa pantalla directamente.
        .task {
            guard let id = UserDefaults.standard.string(forKey: "kithGaleria") else { return }
            try? await Task.sleep(for: .milliseconds(600))
            abierta = pantallas.first { $0.id == id }
        }
        #endif
        .fullScreenCover(item: $abierta, onDismiss: restaurarAppReal) { p in
            EscenaGaleria(pantalla: p)
        }
    }

    private func tarjeta(_ p: PantallaGaleria) -> some View {
        Button {
            toques += 1
            abierta = p
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: p.simbolo)
                        .font(.kith(.title3, .semibold))
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.16), in: .circle)
                    Spacer(minLength: 0)
                    if p.modo != .datos {
                        Text(p.modo.etiqueta)
                            .font(.kithTexto(12, .bold, relativeTo: .caption2))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Color.white.opacity(0.18), in: .capsule)
                    }
                }
                Text(p.titulo)
                    .font(.kith(.subheadline, .bold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(p.detalle)
                    .font(.kithTexto(13, .semibold, relativeTo: .caption))
                    .foregroundStyle(Theme.blancoSuave)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 138, alignment: .topLeading)
            .contentShape(.rect(cornerRadius: 22, style: .continuous))
            .cristalInteractivo(in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.softPlain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(p.modo == .datos ? "Abre la pantalla con datos de muestra" : "Abre la pantalla \(p.modo.etiqueta.lowercased())")
    }

    /// Lo único que la galería puede tocar fuera de su modelo son las preferencias que el `AppModel` guarda al cambiar
    /// (paso, servidor, «Estoy en el sitio») y los avisos de quedadas: se vuelven a poner los de la cuenta real.
    private func restaurarAppReal() {
        Recordatorios.enGaleria = false
        appReal.paso = appReal.paso
        appReal.serverURL = appReal.serverURL
        appReal.simularEnEvento = appReal.simularEnEvento
        Task { await appReal.sincronizarRecordatorios() }
    }
}

// MARK: - Escena

/// Una pantalla abierta desde la galería: su propio `AppModel` de muestras y un botón para volver.
/// Las que en la app son hojas se abren como hoja encima de su fondo; al cerrarla se vuelve a la galería.
private struct EscenaGaleria: View {
    let pantalla: PantallaGaleria
    @Environment(\.dismiss) private var dismiss
    @State private var app: AppModel
    @State private var hoja = false
    /// El botón de volver se puede arrastrar si tapa algo de la pantalla.
    @State private var desplazado: CGSize = .zero
    @GestureState private var arrastre: CGSize = .zero

    init(pantalla: PantallaGaleria) {
        self.pantalla = pantalla
        _app = State(initialValue: MuestrasKith.app(pantalla.modo))
    }

    var body: some View {
        Group {
            if pantalla.hoja {
                FondoKith(fondo: pantalla.fondo)
                    .overlay { ProgressView().tint(.white).opacity(hoja ? 0 : 1) }
                    .sheet(isPresented: $hoja, onDismiss: { dismiss() }) {
                        pantalla.vista()
                            .environment(app)
                            .presentationDragIndicator(.visible)
                            .presentationBackground { FondoKith(fondo: pantalla.fondo) }
                    }
                    .task { hoja = true }
            } else {
                pantalla.vista()
                    .environment(app)
            }
        }
        .overlay(alignment: .top) { cerrar }
        .environment(app)
        .cubiertaKith()
    }

    private var cerrar: some View {
        Button { dismiss() } label: {
            Label("Galería", systemImage: "xmark")
                .font(.kith(.footnote, .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .cristalInteractivo(in: Capsule())
                .frame(minHeight: Theme.minTouch)
                .contentShape(.capsule)
        }
        .buttonStyle(.softPlain)
        .offset(x: desplazado.width + arrastre.width, y: desplazado.height + arrastre.height)
        .simultaneousGesture(
            DragGesture(minimumDistance: 8)
                .updating($arrastre) { v, estado, _ in estado = v.translation }
                .onEnded { v in
                    desplazado.width += v.translation.width
                    desplazado.height += v.translation.height
                }
        )
        .accessibilityLabel("Cerrar y volver a la galería")
        .accessibilityHint("Puedes arrastrarlo si tapa algo")
        .sensoryFeedback(Haptics.pulsar, trigger: hoja)
    }
}

// MARK: - Catálogo

enum AreaGaleria: String, CaseIterable, Identifiable {
    case alta, hoy, match, quedadas, encuentro, kith, eventos, yo, estados, app
    var id: String { rawValue }

    var titulo: LocalizedStringKey {
        switch self {
        case .alta: "Bienvenida y alta"
        case .hoy: "Hoy y propuestas"
        case .match: "Match"
        case .quedadas: "Quedadas y ruta"
        case .encuentro: "Encuentro y revelado"
        case .kith: "Tus kith y presentaciones"
        case .eventos: "Eventos"
        case .yo: "Yo"
        case .estados: "Vacío, carga y error"
        case .app: "La app entera"
        }
    }

    var simbolo: String {
        switch self {
        case .alta: "hand.wave"
        case .hoy: "envelope"
        case .match: "heart.circle"
        case .quedadas: "cup.and.saucer"
        case .encuentro: "dot.radiowaves.left.and.right"
        case .kith: "point.3.connected.trianglepath.dotted"
        case .eventos: "ticket"
        case .yo: "person.crop.circle"
        case .estados: "exclamationmark.triangle"
        case .app: "iphone"
        }
    }
}

extension MuestrasKith.Modo {
    var etiqueta: String {
        switch self {
        case .datos: "Con datos"
        case .vacio: "Vacío"
        case .sinRed: "Sin red"
        case .error: "Error"
        case .cargando: "Cargando"
        }
    }
}

struct PantallaGaleria: Identifiable {
    let id: String
    let area: AreaGaleria
    let titulo: String
    let detalle: String
    let simbolo: String
    var modo: MuestrasKith.Modo = .datos
    /// En la app se abre como hoja.
    var hoja = false
    var fondo: KithFondo = .faro
    let vista: @MainActor () -> AnyView
}

extension PantallaGaleria: Equatable {
    static func == (a: PantallaGaleria, b: PantallaGaleria) -> Bool { a.id == b.id }
}

@MainActor
extension PantallaGaleria {
    private static func p<V: View>(_ id: String, _ area: AreaGaleria, _ titulo: String, _ detalle: String, _ simbolo: String,
                                   modo: MuestrasKith.Modo = .datos, hoja: Bool = false, fondo: KithFondo = .faro,
                                   @ViewBuilder _ vista: @escaping @MainActor () -> V) -> PantallaGaleria {
        PantallaGaleria(id: id, area: area, titulo: titulo, detalle: detalle, simbolo: simbolo, modo: modo, hoja: hoja,
                        fondo: fondo, vista: { AnyView(vista()) })
    }

    /// Sin muestra para esa pantalla (no debería pasar): lo dice en vez de quedarse en blanco.
    @ViewBuilder private static func falta(_ que: String) -> some View {
        ContentUnavailableView("Sin muestra de \(que)", systemImage: "questionmark.square.dashed")
            .foregroundStyle(.white)
            .background { FondoKith(fondo: .datos) }
    }

    static var todas: [PantallaGaleria] {
        [
            // Bienvenida y alta
            p("bienvenida", .alta, "Bienvenida", "La primera pantalla, antes de entrar", "sparkles") { WelcomeView() },
            p("alta", .alta, "Alta: preguntas", "Rol, qué buscas, qué ofreces y tu regla", "list.bullet.rectangle") {
                AltaView(tieneSesion: true, usuario: nil)
            },
            p("emparejando", .alta, "Buscando tus sobres", "La espera mientras el motor busca", "hourglass") {
                // En la app va sobre el fondo del alta (EnvioView): aquí también, nunca sobre negro.
                ZStack {
                    FondoKith(fondo: .bienvenida)
                    EmparejandoView(candidatos: 203, espera: {
                        try? await Task.sleep(for: .seconds(4))
                        return MuestrasKith.semana
                    }, onTerminar: {})
                }
            },

            // Hoy y propuestas
            p("hoy", .hoy, "Hoy", "Tus sobres de la semana", "envelope.open") { ProposalsView() },
            p("eleccion", .hoy, "Elegir sobres", "La primera vez se eligen entre varios", "hand.point.up.left") {
                if let s = MuestrasKith.semanaEleccion, let e = s.eleccion {
                    EleccionSeisView(candidatas: e.candidatas, elegir: e.elegir, semana: s.semana, onListo: { _ in })
                        .background { FondoKith(fondo: .propuestas) }
                } else { falta("elección") }
            },
            p("porque", .hoy, "Por qué esta persona", "El porqué de un sobre", "questionmark.bubble", hoja: true) {
                if let pr = MuestrasKith.propuestaPendiente { PorQueSheet(propuesta: pr) } else { falta("propuesta") }
            },
            p("traza", .hoy, "Cómo te ha elegido Nova", "La traza del matching", "point.topleft.down.to.point.bottomright.curvepath",
              hoja: true) {
                if let pr = MuestrasKith.propuestaPendiente { TrazaNovaView(propuestaId: pr.id) } else { falta("propuesta") }
            },

            // Match
            p("match", .match, "Match", "Los dos habéis dicho que sí", "heart") {
                if let pr = MuestrasKith.propuestaMatch {
                    MatchView(propuesta: pr, onElegir: {}, onCerrar: {})
                } else { falta("match") }
            },
            p("evento-aviso", .match, "Aviso de evento", "Hay un evento con gente para ti", "bell.badge", hoja: true) {
                if let e = MuestrasKith.eventoEnCurso { EventoAvisoSheet(evento: e, onEntrar: {}) } else { falta("evento") }
            },

            // Quedadas y ruta
            p("quedadas", .quedadas, "Quedadas", "Tu próximo café y los anteriores", "cup.and.saucer") { MeetupsView() },
            p("quedada-confirmada", .quedadas, "Quedada confirmada", "Sitio y hora cerrados", "checkmark.seal") {
                if let q = MuestrasKith.quedadaConfirmada {
                    NavigationStack { MeetupDetailView(quedadaId: q.id) }
                } else { falta("quedada") }
            },
            p("quedada-eligiendo", .quedadas, "Elegir sitio y hora", "Una quedada aún por cerrar", "mappin.and.ellipse") {
                if let q = MuestrasKith.quedadaPropuesta {
                    NavigationStack { MeetupDetailView(quedadaId: q.id) }
                } else { falta("quedada") }
            },
            p("porque-quedada", .quedadas, "Por qué este café", "El porqué dentro de la quedada", "questionmark.bubble", hoja: true) {
                if let q = MuestrasKith.quedadaConfirmada { PorQueQuedadaSheet(propuestaId: q.propuestaId) } else { falta("quedada") }
            },
            p("charla", .quedadas, "De qué hablar", "Temas para antes del café", "text.bubble", hoja: true) {
                if let q = MuestrasKith.quedadaConfirmada { AntesDelCafeView(quedadaId: q.id) } else { falta("quedada") }
            },
            p("no-puedo", .quedadas, "No puedo ir", "Cancelar con cuidado", "calendar.badge.minus", hoja: true) {
                if let q = MuestrasKith.quedadaConfirmada { NoPuedoIrSheet(quedada: q) } else { falta("quedada") }
            },
            p("ruta", .quedadas, "Ruta al café", "Cómo llegar andando", "figure.walk") {
                if let l = MuestrasKith.quedadaConfirmada?.local { RutaView(local: l) } else { falta("local") }
            },

            // Encuentro y revelado
            p("buscar", .encuentro, "Buscar a la otra persona", "Pide red local y cercanía", "location.north.line") {
                if let q = MuestrasKith.quedadaConfirmada {
                    EncounterFlowView(mode: .quedada(q), encounter: Encounter())
                } else { falta("quedada") }
            },
            p("revelado", .encuentro, "Revelado", "Por fin, quién es", "person.crop.circle.badge.checkmark") {
                // En la app va dentro del encuentro, sobre su fondo: aquí también, nunca sobre negro.
                if let c = MuestrasKith.conexiones.first {
                    ZStack { FondoKith(fondo: .match); RevealView(conexion: c, onListo: {}) }
                } else { falta("conexión") }
            },
            p("valorar", .encuentro, "¿Te sirvió el café?", "La valoración tras el encuentro", "hand.thumbsup", hoja: true) {
                if let c = MuestrasKith.conexiones.first { RatingView(conexion: c, onDone: {}) } else { falta("conexión") }
            },
            p("gracias", .encuentro, "Dar las gracias", "Lo que te llevaste del café", "heart.text.square", hoja: true) {
                if let c = MuestrasKith.conexiones.first { GraciasComposer(conexion: c, alTerminar: {}) } else { falta("conexión") }
            },

            // Tus kith y presentaciones
            p("kith", .kith, "Tus kith", "Tu red y lo que se mueve en ella", "point.3.connected.trianglepath.dotted") { NetworkView() },
            // En la app es una hoja sobre Tus kith, con el fondo de la red (sin él, salía en negro).
            p("kith-ficha", .kith, "Ficha de un kith", "Una persona de tu red", "person.text.rectangle", hoja: true, fondo: .red) {
                if let c = MuestrasKith.conexiones.last {
                    ConexionDetalleView(conexion: c, sinRed: false, actualizada: { _ in }, abrirPresentaciones: {})
                } else { falta("conexión") }
            },
            p("presentaciones", .kith, "Presentaciones", "Ana presenta a Carla y Bruno", "person.2.wave.2") {
                PresentacionesView(carga: .datos([
                    PresentacionEjemplos.ana(.sugerida),
                    PresentacionEjemplos.bruno(.sugerida),
                    PresentacionEjemplos.carla(.propuesta),
                    PresentacionEjemplos.ana(.propuesta, caducada: true),
                ]))
                .background { FondoKith(fondo: .red) }
            },
            p("presentacion-detalle", .kith, "Detalle de presentación", "Lo que ve quien recibe la presentación", "rectangle.and.text.magnifyingglass",
              hoja: true, fondo: .match) {
                PresentacionDetalle(vista: PresentacionEjemplos.carla(.propuesta))
            },
            p("presentacion-aceptada", .kith, "Presentación aceptada", "Bruno ya sabe quién es Carla", "checkmark.circle",
              hoja: true, fondo: .match) {
                PresentacionDetalle(vista: PresentacionEjemplos.bruno(.aceptada))
            },

            // Eventos
            p("eventos", .eventos, "Eventos", "El de ahora y los próximos", "ticket.fill") { EventosView() },
            p("agitar", .eventos, "Agitar para conectar", "La hoja que sale al agitar el móvil", "iphone.gen3.radiowaves.left.and.right",
              hoja: true, fondo: .faro) {
                AgitarParaConectarView(agitados: 0, instante: .now)
            },
            p("evento", .eventos, "Evento en curso", "La sala y a quién conocer", "ticket") {
                if let e = MuestrasKith.eventoEnCurso { EventView(evento: e) } else { falta("evento") }
            },
            p("evento-previo", .eventos, "Evento próximo", "A quién conocer antes de ir", "calendar") {
                if let e = MuestrasKith.eventoProximo { NavigationStack { EventoPrevioView(evento: e) } } else { falta("evento") }
            },

            // Yo
            p("yo", .yo, "Yo", "Tu perfil y lo que has construido", "person.crop.circle") { MeView() },
            p("opciones", .yo, "Opciones del perfil", "La hoja del botón «…»", "ellipsis.circle", hoja: true) {
                OpcionesPerfilSheet { _ in }
            },
            p("editar", .yo, "Editar perfil", "Qué buscas y qué ofreces", "pencil", hoja: true) {
                EditarPerfilView(usuario: MuestrasKith.usuario)
            },
            p("disponibilidad", .yo, "Disponibilidad", "Cuándo te va bien", "calendar", hoja: true) {
                DisponibilidadView(inicial: MuestrasKith.usuario.disponibilidad ?? [])
            },
            p("contacto", .yo, "Contacto", "Lo que ven tus kith tras el tap", "person.crop.rectangle", hoja: true, fondo: .datos) {
                ContactoKithView()
            },
            p("repaso", .yo, "Repaso semanal", "¿Sigue valiendo lo que buscas?", "arrow.triangle.2.circlepath", hoja: true) {
                WeeklyReviewView()
            },
            p("ajustes", .yo, "Ajustes", "Cuenta, permisos y herramientas", "gearshape", hoja: true, fondo: .datos) {
                AjustesView(servidorCambiado: .constant(false))
            },

            // Vacío, carga y error
            p("hoy-vacio", .estados, "Hoy sin sobres", "Esta semana no hay nadie", "envelope", modo: .vacio) { ProposalsView() },
            p("hoy-cargando", .estados, "Hoy cargando", "El servidor aún no contesta", "hourglass", modo: .cargando) { ProposalsView() },
            p("hoy-sin-red", .estados, "Hoy sin conexión", "Sin red ni nada guardado", "wifi.slash", modo: .sinRed) { ProposalsView() },
            p("hoy-error", .estados, "Hoy con error", "El servidor falla", "exclamationmark.triangle", modo: .error) { ProposalsView() },
            p("quedadas-vacio", .estados, "Sin quedadas", "Aún no hay cafés", "cup.and.saucer", modo: .vacio) { MeetupsView() },
            p("quedadas-error", .estados, "Quedadas con error", "No se han podido cargar", "exclamationmark.triangle", modo: .error) {
                MeetupsView()
            },
            p("kith-vacio", .estados, "Sin kith", "Tu red empieza en el primer café", "person.3", modo: .vacio) { NetworkView() },
            p("kith-sin-red", .estados, "Tus kith sin conexión", "Lo que se ve sin red", "wifi.slash", modo: .sinRed) { NetworkView() },
            p("yo-cargando", .estados, "Yo cargando", "Las cifras aún no han llegado", "hourglass", modo: .cargando) { MeView() },
            p("presentaciones-cargando", .estados, "Presentaciones cargando", "Esqueleto de carga", "hourglass") {
                PresentacionesView(carga: .cargando).background { FondoKith(fondo: .red) }
            },
            p("presentaciones-vacia", .estados, "Sin presentaciones", "Aún nadie que presentar", "person.2") {
                PresentacionesView(carga: .datos([])).background { FondoKith(fondo: .red) }
            },
            p("presentaciones-error", .estados, "Presentaciones con error", "No se han podido cargar", "exclamationmark.triangle") {
                PresentacionesView(carga: .error).background { FondoKith(fondo: .red) }
            },

            // La app entera
            p("app", .app, "La app con muestras", "Las cuatro pestañas, navegables", "iphone") { MainTabView() },
        ]
    }
}
