import SwiftUI

/// Tus kith: solo gente con la que ya te has tomado un café. El tap es la única forma de añadir a alguien.
/// Todo sobre el azul: filas de cristal con texto blanco.
struct NetworkView: View {
    @Environment(AppModel.self) private var app
    @State private var conexiones: [Conexion]?
    /// Qué pasó en la última carga: el error se enseña en la propia lista, con Reintentar.
    @State private var carga: Carga = .cargando
    /// Si la lista que se ve es la copia guardada (sin red), cuándo se guardó.
    @State private var copiaDe: Date?
    @State private var meeting = false
    @State private var rating: Conexion?
    @State private var detalle: Conexion?
    @State private var encounter = Encounter()
    @State private var verPresentaciones = false
    /// La presentación tocada en el grafo, para abrirla directamente.
    @State private var presentacionInicial: String?
    /// Sobres de esta semana, para el grafo cuando aún no tienes kith.
    @State private var sobresSemana: [Propuesta] = []
    /// Si ahora un tap puede conectar (quedada confirmada o check-in en el evento). Sin ello, "+" explica cómo.
    @State private var puedoTap: PuedoTap?
    @State private var avisoTap = false
    @State private var reintentando = false
    /// El kith recién revelado brilla un momento al llegar.
    @State private var resaltado: String?
    /// Gracias con rasgo (v1.5): recibidas y enviadas. `nil` hasta que llegan (o si el servidor no las tiene).
    @State private var gracias: GraciasLista?
    @State private var graciasPara: Conexion?
    /// Hitos ya celebrados (una vez cada uno), separados por comas. Lo comparte con la unión de las presentaciones.
    @AppStorage("kith.celebrados") private var celebrados = ""
    @State private var hito: Hito?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum Carga: Equatable { case cargando, listo, error(String), sinRed }

    /// El grafo de la pantalla: tus kith y sus caminos; en la demo, con kith de ejemplo para que se vea una red.
    private var grafo: GrafoPresentaciones {
        let g = GrafoPresentaciones.desde(red: conexiones ?? [], presentaciones: app.presentaciones)
        // Los de ejemplo solo acompañan a una red de verdad: sin kith, la pantalla enseña tus sobres.
        // Solo con «Rellenar con ejemplos» (Yo › Demo): la demo en directo enseña solo lo real.
        return app.atajosDemo && app.rellenarDemo && carga != .sinRed && !(conexiones ?? []).isEmpty ? g.conEjemplos() : g
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tus kith")
                            .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                            .accessibilityAddTraits(.isHeader)
                        if let n = conexiones?.count, n > 0 {
                            Text(n == 1 ? "1 café" : "\(n) cafés")
                                .font(.kithTexto(15, .semibold))
                                .foregroundStyle(Theme.blancoSuave)
                                .contentTransition(.numericText())
                        }
                    }
                    .padding(.trailing, Theme.minTouch + 8)
                    if avisoTap {
                        AvisoTap(
                            irAQuedadas: { avisoTap = false; app.selectedTab = .quedadas },
                            cerrar: { withAnimation(.smooth(duration: 0.25)) { avisoTap = false } })
                            .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topTrailing)))
                    }
                    if let aviso = app.avisoDemo {
                        Label(aviso, systemImage: "person.crop.circle.badge.checkmark")
                            .font(.kithTexto(16, .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity, minHeight: Theme.minTouch, alignment: .leading)
                            .kithGlass(in: Capsule())
                            .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                            .accessibilityAddTraits(.updatesFrequently)
                    }
                    if let hito {
                        TarjetaHito(hito: hito) { withAnimation(.smooth(duration: 0.3)) { self.hito = nil } }
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                    if Funciones.gracias, let pendiente = gracias?.pendiente {
                        GraciasRecibidaCard(gracias: pendiente) { await reaccionar($0) }
                            .id(pendiente.id)
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                    if let aviso = avisoCarga {
                        aviso.transition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                // Solo el grafo: tus kith alrededor de ti y, colgando, los caminos para presentar o que te presenten.
                // Tocar un kith abre su ficha; tocar un camino, la presentación. El texto va en la campana.
                if !grafo.vacio {
                    GrafoPresentacionesView(grafo: grafo, compacto: true,
                                            abrirKith: { id in detalle = conexiones?.first { $0.id == id } }) { id in
                        presentacionInicial = id
                        verPresentaciones = true
                    }
                    .transition(.opacity)
                } else if let conexiones, conexiones.isEmpty, carga == .listo {
                    // Sin kith: tú en el centro con tus sobres de esta semana (nunca una pantalla vacía).
                    SobresEnGrafo(sobres: Array(sobresSemana.prefix(3))) { app.selectedTab = .propuestas }
                        .transition(.opacity)
                        .task { await cargarSobres() }
                } else if carga == .cargando {
                    VStack(spacing: 12) { ForEach(0..<2, id: \.self) { _ in FilaFantasma() } }
                        .padding(.horizontal, Theme.margin)
                    Spacer()
                } else {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.bottom, 12)
            .animation(.smooth(duration: 0.3), value: carga)
            .foregroundStyle(.white)
            .kithFondo(.red)
            .barraKith()
            .overlay(alignment: .topTrailing) {
                // Campana: lo que está pasando con tus presentaciones (en lista, con su texto).
                Button { presentacionInicial = nil; verPresentaciones = true } label: {
                    Image(systemName: pendientes > 0 ? "bell.badge.fill" : "bell.fill")
                        .font(.kith(.headline, .semibold))
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: pendientes)
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .kithCristal(in: Circle())
                        .overlay(alignment: .topTrailing) {
                            if pendientes > 0 {
                                Text("\(pendientes)")
                                    .font(.kithTexto(12, .heavy))
                                    .foregroundStyle(Theme.noche)
                                    .frame(minWidth: 20, minHeight: 20)
                                    .background(Color.white, in: Capsule())
                                    .offset(x: 4, y: -4)
                            }
                        }
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel(pendientes > 0 ? "Presentaciones, \(pendientes) te esperan" : "Presentaciones")
                .padding(.trailing, Theme.margin)
                .padding(.top, 8)
            }
            .refreshable { await cargar() }
            .task(id: app.recargas) { await cargar() }
            // Cambio de persona de la demo: se anuncia y se retira solo a los 3 s.
            .task(id: app.avisoDemo) {
                guard let aviso = app.avisoDemo else { return }
                AccessibilityNotification.Announcement(aviso).post()
                try? await Task.sleep(for: .seconds(3))
                guard !Task.isCancelled, app.avisoDemo == aviso else { return }
                withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .smooth(duration: 0.4)) { app.avisoDemo = nil }
            }
            // En vivo: si lo que esperas depende del otro iPhone, el contador se pone al día solo (cada 3 s).
            .task(id: app.presentacionesEnEspera && !verPresentaciones) {
                guard app.presentacionesEnEspera, !verPresentaciones else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(3))
                    guard !Task.isCancelled else { return }
                    await app.cargarPresentaciones(silencioso: true)
                }
            }
            #if DEBUG
            .task { await prepararCaptura() }
            #endif
            .sensoryFeedback(Haptics.pulsar, trigger: verPresentaciones) { _, abierta in abierta }
            .sensoryFeedback(.warning, trigger: avisoTap) { _, visible in visible }
            .sensoryFeedback(.error, trigger: carga) { _, ahora in if case .error = ahora { true } else { false } }
            .sensoryFeedback(.success, trigger: pendientes) { antes, ahora in ahora > antes }
            .sensoryFeedback(Haptics.presentado, trigger: hito) { _, nuevo in nuevo != nil }
            .sensoryFeedback(.success, trigger: resaltado) { _, nuevo in nuevo != nil }
            .onChange(of: app.valorarPendiente) { abrirPendientes() }
            .onChange(of: app.kithNuevo) { abrirPendientes() }
            .fullScreenCover(isPresented: $meeting, onDismiss: { Task { await cargar() } }) {
                EncounterFlowView(mode: .encuentro, encounter: encounter)
            }
            // A pantalla completa con su botón de cerrar: el mapa se arrastra y una hoja tiraba hacia abajo sin querer.
            .fullScreenCover(isPresented: $verPresentaciones, onDismiss: { Task { await app.cargarPresentaciones(); revisarHitos() } }) {
                PresentacionesHoja(nombres: nombresPorConexion, red: conexiones ?? [], conMapa: false, abrirAl: presentacionInicial)
                    .background { FondoKith(fondo: .match).ignoresSafeArea() }
            }
            .sheet(item: $rating, onDismiss: { Task { await cargar(); await recargarGraciasLuego() } }) { c in
                RatingView(conexion: c) { rating = nil }
                    .presentationDetents([.fraction(0.6), .large])
                    .presentationBackground { FondoKith(fondo: .red) }
                    .presentationCornerRadius(Theme.cardRadius)
                    .presentationDragIndicator(.visible)
            }
            .sheet(item: $detalle) { c in
                ConexionDetalleView(
                    conexion: c, sinRed: carga == .sinRed,
                    actualizada: { nueva in actualizar(nueva) },
                    abrirPresentaciones: {
                        detalle = nil
                        Task { try? await Task.sleep(for: .milliseconds(450)); verPresentaciones = true }
                    })
                    .presentationDetents([.large])
                    .presentationBackground { FondoKith(fondo: .red) }
                    .presentationCornerRadius(Theme.cardRadius)
                    .presentationDragIndicator(.visible)
            }
            .modifier(HojaGracias(conexion: $graciasPara, pendiente: gracias?.pendiente?.id) { await cargar(); await recargarGraciasLuego() })
        }
    }

    /// Error o falta de red, dentro de la lista: nunca esqueletos para siempre.
    private var avisoCarga: AvisoCarga? {
        switch carga {
        case .error(let mensaje):
            AvisoCarga(titulo: "No hemos podido cargar tus kith", detalle: mensaje, reintentando: reintentando) { Task { await reintentar() } }
        case .sinRed:
            AvisoCarga(
                titulo: "Sin conexión",
                detalle: copiaDe.map { "Tu lista guardada del \(Formato.dia($0.ISO8601Format())). Se actualiza al volver la red." }
                    ?? "Cuando vuelva la red verás aquí a tus kith.",
                reintentando: reintentando) { Task { await reintentar() } }
        case .cargando, .listo:
            nil
        }
    }

    #if DEBUG
    /// Solo para capturas: `-kithEntrar R031` entra como esa persona del trío y adelanta 24 h;
    /// `-kithAbrir presentaciones` abre la hoja al cargar.
    private func prepararCaptura() async {
        if let id = UserDefaults.standard.string(forKey: "kithEntrar"), !CapturaRed.entrado {
            CapturaRed.entrado = true
            // Fuera de la vista: entrar recarga las pestañas y cancelaría la tarea de esta.
            Task { if await app.entrarComo(persona: id) { await app.adelantar24h() } }
            return
        }
        if DebugNav.abrir == "presentaciones" {
            try? await Task.sleep(for: .seconds(1))
            verPresentaciones = true
        }
    }
    #endif

    private var vacio: some View {
        VStack(spacing: 14) {
            DosTazas(size: 88).entradaKith(0.23)
            Text("Aún no tienes kith.")
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                .multilineTextAlignment(.center)
            Text("Cada café que tomes con Kith suma uno aquí.")
                .font(.kithTexto(17, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .multilineTextAlignment(.center)
            Button("Ver mi café de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(BotonBlancoKith())
                .padding(.horizontal, 24)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .entradaKith(0.08)
        .padding(.top, 48)
    }

    private func cargarSobres() async {
        guard let s = await app.intentar(reintentos: 0, silencioso: true, { try await $0.propuestas() }) else { return }
        // Con elección pendiente, los candidatos aún no están en `propuestas`: se dibujan tres sobres igualmente.
        let vivas = s.propuestas.filter { $0.estado == .pendiente || $0.estado == .aceptada }
        sobresSemana = vivas.isEmpty && s.requiereEleccion ? (s.eleccion?.candidatas ?? []) : vivas
    }

    private func cargar() async {
        if conexiones == nil, let copia = RedGuardada.leer(usuario: app.usuario?.id) {
            conexiones = copia.conexiones // se ve al instante; la del servidor la sustituye al llegar
        }
        if app.sinServidor, !(await app.reprobarServidor(recargar: false)) {
            mostrarSinRed()
            return
        }
        var intento = 0
        while true {
            do {
                let c = try await app.service.red()
                if app.sinServidor { app.sinServidor = false }
                withAnimation(.smooth(duration: 0.3)) { conexiones = c; carga = .listo; copiaDe = nil }
                if let id = app.usuario?.id { RedGuardada.guardar(c, usuario: id) }
                app.anotarRed(c)
                break
            } catch KithError.sinRespuesta {
                if intento == 0, !Task.isCancelled {
                    intento += 1
                    try? await Task.sleep(for: .milliseconds(600))
                    continue
                }
                app.sinServidor = true
                mostrarSinRed()
                return
            } catch is CancellationError {
                return
            } catch {
                if Task.isCancelled { return }
                withAnimation(.smooth(duration: 0.3)) { carga = .error(error.localizedDescription) }
                return
            }
        }
        puedoTap = await app.intentar(reintentos: 0, silencioso: true) { try await $0.puedoTap() }
        await app.cargarPresentaciones()
        await cargarGracias()
        revisarHitos()
        abrirPendientes()
    }

    private func cargarGracias() async {
        guard Funciones.gracias, let g = await app.cargarGracias(), g != gracias else { return }
        withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.2)) { gracias = g }
    }

    /// Las gracias de vuelta (en la demo, la persona del kit contesta a los 3 s) llegan sin tener que tirar para refrescar.
    private func recargarGraciasLuego() async {
        try? await Task.sleep(for: .seconds(3.5))
        await cargarGracias()
    }

    /// «Me ha alegrado el día»: la tarjeta enseña «Se lo hemos dicho» un momento y luego deja sitio a la siguiente.
    private func reaccionar(_ g: Gracias) async -> Gracias? {
        guard let r = await app.reaccionar(gracias: g.id) else { return nil }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            guard var lista = gracias, let i = lista.recibidas.firstIndex(where: { $0.id == r.id }) else { return }
            lista.recibidas[i] = r
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .smooth(duration: 0.35)) { gracias = lista }
        }
        return r
    }

    /// El aviso "¿Qué tal el café?" abre su valoración; el kith recién revelado brilla un momento.
    private func abrirPendientes() {
        guard let conexiones else { return }
        if let id = app.valorarPendiente {
            app.valorarPendiente = nil
            if let c = conexiones.first(where: { $0.id == id }), c.servido == nil, rating == nil {
                detalle = nil
                rating = c
            }
        }
        if let id = app.kithNuevo, conexiones.contains(where: { $0.id == id }) {
            app.kithNuevo = nil
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.2)) { resaltado = id }
            Task {
                try? await Task.sleep(for: .seconds(2.5))
                withAnimation(.smooth(duration: 0.6)) { if resaltado == id { resaltado = nil } }
            }
        }
    }

    private func mostrarSinRed() {
        let copia = RedGuardada.leer(usuario: app.usuario?.id)
        withAnimation(.smooth(duration: 0.3)) {
            if let copia { conexiones = copia.conexiones }
            copiaDe = copia?.guardada
            carga = .sinRed
        }
    }

    private func reintentar() async {
        guard !reintentando else { return }
        reintentando = true
        defer { reintentando = false }
        if app.sinServidor { await app.reprobarServidor(recargar: false, forzar: true) }
        if case .error = carga { carga = .cargando }
        await cargar()
    }

    /// "+": solo abre el encuentro si un tap puede conectar ahora (si no, el servidor daría 403 al final del flujo).
    private func abrirEncuentro() async {
        if puedoTap?.puede != true {
            puedoTap = await app.intentar(reintentos: 0, silencioso: true) { try await $0.puedoTap() }
        }
        if puedoTap?.puede == true {
            avisoTap = false
            meeting = true
        } else {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.4, bounce: 0.2)) { avisoTap = true }
        }
    }

    /// Cambio de una conexión desde la ficha (valoración): la lista y la copia guardada lo reflejan ya.
    private func actualizar(_ nueva: Conexion) {
        guard var lista = conexiones, let i = lista.firstIndex(where: { $0.id == nueva.id }) else { return }
        lista[i] = nueva
        conexiones = lista
        if let id = app.usuario?.id { RedGuardada.guardar(lista, usuario: id) }
        app.anotarRed(lista)
        if nueva.servido != nil { Recordatorios.shared.quitarValoracion(nueva.id) }
    }

    /// Presentaciones en las que te toca hacer algo (presentar, pedirla o contestar).
    private var pendientes: Int { app.presentacionesPendientes }

    private var nombresPorConexion: [String: String] {
        Dictionary((conexiones ?? []).map { ($0.id, $0.otra.nombre) }, uniquingKeysWith: { a, _ in a })
    }

    // MARK: Hitos (una vez cada uno, sin rachas)

    private func revisarHitos() {
        guard hito == nil else { return }
        let hechos = Set(celebrados.split(separator: ",").map(String.init))
        let candidato: Hito?
        let presentadas = app.presentaciones.filter { $0.papel == .presentas && $0.estado != .sugerida }.count
        if let n = conexiones?.count, let marca = [10, 5, 3, 1].first(where: { n >= $0 }), !hechos.contains("hito-\(marca)") {
            candidato = Hito(id: "hito-\(marca)", numero: marca)
        } else if presentadas > 0, !hechos.contains("hito-presentacion-1") {
            candidato = Hito(id: "hito-presentacion-1", numero: 1, presentacion: true)
        } else {
            candidato = nil
        }
        guard let candidato else { return }
        // Al llegar a 5 de golpe no se celebran también el 1 y el 3: se dan por vistos.
        var nuevos = hechos
        nuevos.insert(candidato.id)
        if !candidato.presentacion {
            for m in [1, 3, 5, 10] where m <= candidato.numero { nuevos.insert("hito-\(m)") }
        }
        celebrados = nuevos.sorted().joined(separator: ",")
        withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.2)) { hito = candidato }
    }
}

/// Hoja para dar las gracias desde una fila, y el aviso háptico cuando llegan unas nuevas.
private struct HojaGracias: ViewModifier {
    @Binding var conexion: Conexion?
    let pendiente: String?
    let alCerrar: () async -> Void

    func body(content: Content) -> some View {
        content
            .sheet(item: $conexion, onDismiss: { Task { await alCerrar() } }) { c in
                GraciasComposer(conexion: c) { }
            }
            .sensoryFeedback(Haptics.presentado, trigger: pendiente) { antes, ahora in antes == nil && ahora != nil }
    }
}

#if DEBUG
@MainActor private enum CapturaRed { static var entrado = false }
#endif

/// Un hito de la red: 1, 3, 5 o 10 kith, o tu primera presentación.
private struct Hito: Equatable {
    let id: String
    let numero: Int
    var presentacion = false

    var frase: String {
        if presentacion { return "Tu primera presentación. Buen kith." }
        return switch numero {
        case 1: "Tu primer kith."
        case 3: "Tres kith. Esto empieza."
        case 5: "Cinco kith. Ya tienes red."
        default: "Diez kith. Tu red trabaja por ti."
        }
    }
}

/// Tarjeta del hito: número grande y una frase. Un toque la quita.
private struct TarjetaHito: View {
    let hito: Hito
    let cerrar: () -> Void
    @State private var mostrado = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: cerrar) {
            HStack(alignment: .center, spacing: 16) {
                Text("\(mostrado)")
                    .font(.kithDisplay(56, .heavy, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(mostrado)))
                Text(hito.frase)
                    .font(.kithDisplay(20, .bold, relativeTo: .title3))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)
            .kithFila(padding: 18)
        }
        .buttonStyle(.softPlain)
        .onAppear {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.6, bounce: 0.15)) { mostrado = hito.numero }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(hito.frase)
        .accessibilityHint("Toca para quitarlo")
    }
}

/// Dos filas fantasma con la forma de una fila mientras carga.
private struct FilaFantasma: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(Color.white.opacity(0.35)).frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 8) {
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 140, height: 12)
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 200, height: 10)
            }
            Spacer(minLength: 0)
        }
        .kithFila()
        .brilloCarga()
        .accessibilityHidden(true)
    }
}

/// Fila de un kith: nombre, puesto y empresa, dónde y cuándo. Un toque abre su ficha. Blanco sobre cristal.
private struct ConnectionRow: View {
    let conexion: Conexion
    var resaltada = false
    var enviada: Gracias? = nil
    var recibida: Gracias? = nil
    var onGracias: () -> Void = {}
    let abrir: () -> Void
    let valorar: () -> Void

    /// Puesto y empresa; si aún no los ha rellenado, su ciudad; si tampoco, cómo os conocisteis.
    private var subtitulo: String {
        let o = conexion.otra
        let trabajo = [o.puesto, o.empresa].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
        if !trabajo.isEmpty { return trabajo }
        let ciudad = o.ciudad.trimmingCharacters(in: .whitespaces)
        return ciudad.isEmpty ? conexion.origen.etiqueta : ciudad
    }

    var body: some View {
        HStack(spacing: 12) {
            Button(action: abrir) {
                HStack(spacing: 12) {
                    PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(conexion.otra.nombre)
                            .font(.kithDisplay(17, .bold, relativeTo: .headline))
                            .foregroundStyle(.white)
                        Text(subtitulo)
                            .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                        Text("\(conexion.donde) · \(Formato.dia(conexion.cuando))")
                            .font(.kithDato(13, .semibold, relativeTo: .caption)).foregroundStyle(Theme.blancoSuave)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        if let quien = conexion.presentadaPor?.nombre {
                            Label("Te lo presentó \(quien)", systemImage: "arrow.triangle.branch")
                                .font(.kithTexto(13, .semibold, relativeTo: .caption))
                                .foregroundStyle(.white)
                        }
                        ComunidadChip(comunidad: conexion.comunidad, prefijo: "Vía", sobreAzul: true).padding(.top, 4)
                        if let recibida { GraciasRecibidaFila(gracias: recibida).padding(.top, 4) }
                        if let enviada { GraciasEnviadaFila(gracias: enviada).padding(.top, 2) }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.softPlain)
            .accessibilityHint("Abre su ficha")
            switch conexion.servido {
            case nil:
                Button(action: valorar) {
                    Text("Valorar")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 14)
                        .frame(minHeight: Theme.minTouch)
                        .background(Color.white, in: .capsule)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Valorar el café con \(conexion.otra.nombre)")
            case true? where enviada == nil && Funciones.gracias:
                Button(action: onGracias) {
                    Text("Dar las gracias")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 14)
                        .frame(minHeight: Theme.minTouch)
                        .background(Color.white, in: .capsule)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Dar las gracias a \(GraciasTexto.nombreCorto(conexion.otra.nombre))")
            case true?:
                Label("Os sirvió", systemImage: "checkmark.seal.fill")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(.white)
            case false?:
                Image(systemName: "chevron.right")
                    .font(.kith(.subheadline, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .accessibilityHidden(true)
            }
        }
        .kithFila()
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .strokeBorder(Color.white, lineWidth: 3)
                .opacity(resaltada ? 1 : 0)
                .allowsHitTesting(false)
        }
        .scaleEffect(resaltada ? 1.02 : 1)
        .accessibilityElement(children: .contain)
        .accessibilityValue(resaltada ? "Nuevo" : "")
    }
}

/// Aviso en la lista cuando "+" no puede conectar todavía: el tap solo vale con una quedada o en un evento.
private struct AvisoTap: View {
    let irAQuedadas: () -> Void
    let cerrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "hand.tap.fill")
                    .font(.kith(.title3, .semibold))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Para añadir a alguien, quedad con Kith o coincidid en un evento")
                        .font(.kithDisplay(17, .bold, relativeTo: .headline))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Con una quedada confirmada o con el check-in hecho en el evento, juntad los iPhone y quedáis conectados.")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Button(action: cerrar) {
                    Image(systemName: "xmark")
                        .font(.kith(.footnote, .bold))
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .contentShape(.rect)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Cerrar")
            }
            Button("Ver mis quedadas", action: irAQuedadas)
                .buttonStyle(BotonBlancoKith())
        }
        .foregroundStyle(.white)
        .kithFila(padding: 16)
        .accessibilityElement(children: .contain)
    }
}

/// Error de carga o sin red, en la lista: texto blanco sobre cristal y Reintentar.
private struct AvisoCarga: View {
    let titulo: String
    let detalle: String
    let reintentando: Bool
    let reintentar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.kith(.title3, .semibold))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(titulo).font(.kithDisplay(17, .bold, relativeTo: .headline))
                    Text(detalle)
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button(action: reintentar) {
                if reintentando { ProgressView().tint(Theme.noche) } else { Text("Reintentar") }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(reintentando)
        }
        .foregroundStyle(.white)
        .kithFila(padding: 16)
        .accessibilityElement(children: .contain)
    }
}
