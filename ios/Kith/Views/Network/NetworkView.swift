import SwiftUI

/// Tus kith: solo gente con la que ya te has tomado un café. El tap es la única forma de añadir a alguien:
/// tras una quedada o, con el "+", en el evento donde ya has hecho check-in (sin él el servidor no conecta).
/// Todo sobre el azul: filas de cristal con texto blanco. Tocar una fila abre su ficha.
struct NetworkView: View {
    @Environment(AppModel.self) private var app
    @State private var conexiones: [Conexion]?
    @State private var meeting = false
    /// Sin quedada ni check-in no hay con quién conectar: se explica antes de abrir el encuentro.
    @State private var sinEncuentro = false
    @State private var comprobando = false
    @State private var pulsaciones = 0
    @State private var rating: Conexion?
    @State private var encounter = Encounter()
    @State private var verPresentaciones = false
    /// `/api/red` falló y no hay lista que enseñar: mensaje y "Reintentar" en vez de las filas fantasma.
    @State private var fallo = false
    @State private var cargando = false
    /// Evento de hoy, para saber si el "+" puede conectar (hace falta check-in).
    @State private var evento: Evento?
    @State private var detalle: Conexion?
    /// Lo que se abre al cerrar la ficha (dos hojas no pueden estar abiertas a la vez).
    @State private var trasDetalle: AccionDetalle?
    /// El kith recién revelado brilla un momento al llegar.
    @State private var resaltado: String?
    /// Hitos ya celebrados (una vez cada uno), separados por comas. Lo comparte con la unión de las presentaciones.
    @AppStorage("kith.celebrados") private var celebrados = ""
    @State private var hito: Hito?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tus kith")
                            .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                            .accessibilityAddTraits(.isHeader)
                        if let n = conexiones?.count, n > 0 {
                            Text(n == 1 ? "1 persona con la que ya has tomado café" : "\(n) personas con las que ya has tomado café")
                                .font(.kithTexto(15, .semibold))
                                .foregroundStyle(Theme.blancoSuave)
                                .contentTransition(.numericText())
                        }
                    }
                    .padding(.trailing, Theme.minTouch + 8)
                    .padding(.bottom, 4)
                    if let hito {
                        TarjetaHito(hito: hito) { withAnimation(.smooth(duration: 0.3)) { self.hito = nil } }
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                    PresentacionesEntrada(pendientes: pendientes) { verPresentaciones = true }
                        .padding(.bottom, 8)
                    if let conexiones {
                        if conexiones.isEmpty {
                            vacio
                        } else {
                            ForEach(Array(conexiones.enumerated()), id: \.element.id) { indice, c in
                                ConnectionRow(conexion: c, resaltada: resaltado == c.id, onAbrir: { detalle = c }) { rating = c }
                                    .entradaKith(min(0.06 * Double(indice), 0.3))
                            }
                        }
                    } else if fallo {
                        sinRed
                    } else {
                        ForEach(0..<2, id: \.self) { _ in FilaFantasma() }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .foregroundStyle(.white)
            .kithFondo(.red)
            .barraKith()
            .overlay(alignment: .topTrailing) {
                Button { Task { await abrirEncuentro() } } label: {
                    Group {
                        if comprobando { ProgressView().tint(.white) } else { Image(systemName: "plus") }
                    }
                    .font(.kith(.headline, .semibold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .kithGlass(in: Circle())
                }
                .buttonStyle(.softPlain)
                .disabled(comprobando)
                .sensoryFeedback(Haptics.pulsar, trigger: pulsaciones)
                .accessibilityLabel("He conocido a alguien")
                .accessibilityHint(evento?.dentro == true
                    ? "En \(evento?.nombre ?? "el evento"): juntad los iPhone para añadirla a tus kith"
                    : "Te explica cómo añadir a alguien a tus kith")
                .padding(.trailing, Theme.margin)
                .padding(.top, 8)
            }
            .refreshable { await cargar() }
            .task { await cargar() }
            #if DEBUG
            .task { await prepararCaptura() }
            #endif
            .sensoryFeedback(Haptics.pulsar, trigger: verPresentaciones) { _, abierta in abierta }
            .sensoryFeedback(.success, trigger: pendientes) { antes, ahora in ahora > antes }
            .sensoryFeedback(Haptics.presentado, trigger: hito) { _, nuevo in nuevo != nil }
            .sensoryFeedback(.success, trigger: resaltado) { _, nuevo in nuevo != nil }
            .onChange(of: app.valorarPendiente) { abrirPendientes() }
            .onChange(of: app.kithNuevo) { abrirPendientes() }
            .fullScreenCover(isPresented: $meeting, onDismiss: { Task { await cargar() } }) {
                EncounterFlowView(mode: .encuentro, encounter: encounter)
            }
            .sensoryFeedback(Haptics.elegir, trigger: sinEncuentro) { _, abierta in abierta }
            .sheet(isPresented: $sinEncuentro) {
                ConectarEnPersonaHoja { tab in
                    sinEncuentro = false
                    app.selectedTab = tab
                }
                .presentationDetents([.medium])
                .presentationBackground { FondoKith(fondo: .red) }
                .presentationCornerRadius(Theme.cardRadius)
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $verPresentaciones, onDismiss: { Task { await app.cargarPresentaciones(); revisarHitos() } }) {
                PresentacionesHoja(nombres: nombresPorConexion)
                    .presentationDetents([.large])
                    .presentationBackground { FondoKith(fondo: .match) }
                    .presentationCornerRadius(Theme.cardRadius)
                    .presentationDragIndicator(.visible)
            }
            .sheet(item: $detalle, onDismiss: seguirTrasDetalle) { c in
                KithDetalle(conexion: c, presentaciones: app.presentaciones.filter { $0.conexionId == c.id }) { accion in
                    trasDetalle = accion
                    detalle = nil
                }
                .presentationDetents([.large])
                .presentationBackground { FondoKith(fondo: .red) }
                .presentationCornerRadius(Theme.cardRadius)
                .presentationDragIndicator(.visible)
            }
            .sheet(item: $rating, onDismiss: { Task { await cargar() } }) { c in
                RatingView(conexion: c) { rating = nil }
                    .presentationDetents([.fraction(0.6), .large])
                    .presentationDragIndicator(.visible)
                    .presentationBackground { FondoKith(fondo: .red) }
            }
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

    /// El servidor solo acepta un tap con alguien de tu quedada confirmada o de tu mismo evento. Desde aquí
    /// no hay quedada: se abre el encuentro solo si has hecho check-in en el evento de hoy.
    private func abrirEncuentro() async {
        guard !comprobando else { return }
        pulsaciones += 1
        comprobando = true
        defer { comprobando = false }
        let evento = await app.intentar(reintentos: 1, silencioso: true) { try await $0.eventoActual() }
        switch evento {
        // Sin respuesta no se sabe si has hecho check-in: se abre el encuentro, que dice claro si no hay red.
        case .none: meeting = true
        case .some(.some(let e)) where e.dentro == true: meeting = true
        default: sinEncuentro = true
        }
    }

    /// Error del servidor (sin red sale `SinServidorView` en toda la pestaña): mensaje y reintentar.
    private var sinRed: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.icloud")
                .font(.kith(.largeTitle, .semibold))
                .accessibilityHidden(true)
            Text("No hemos podido cargar tus kith.")
                .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                .multilineTextAlignment(.center)
            Text("Tu red está a salvo. Prueba otra vez en un momento.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .multilineTextAlignment(.center)
            Button {
                Task { await cargar() }
            } label: {
                if cargando { ProgressView().tint(Theme.noche).accessibilityLabel("Cargando") } else { Text("Reintentar") }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(cargando)
            .padding(.horizontal, 24)
            .padding(.top, 6)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.top, 48)
        .transition(.opacity)
    }

    private func cargar() async {
        guard !cargando else { return }
        cargando = true
        defer { cargando = false }
        async let ev = app.intentar(reintentos: 0, silencioso: true) { try await $0.eventoActual() }
        if let c = await app.intentar(silencioso: true, { try await $0.red() }) {
            withAnimation(.smooth(duration: 0.25)) {
                conexiones = c
                fallo = false
            }
            app.anotarRed(c)
        } else if conexiones == nil {
            withAnimation(.smooth(duration: 0.25)) { fallo = true }
        }
        if let e = await ev { evento = e }
        await app.cargarPresentaciones()
        revisarHitos()
        abrirPendientes()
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

    private func seguirTrasDetalle() {
        guard let accion = trasDetalle else { return }
        trasDetalle = nil
        switch accion {
        case .valorar(let c): rating = c
        case .presentaciones: verPresentaciones = true
        }
    }

    /// Presentaciones que esperan algo de ti (presentar, responder o ver la respuesta).
    private var pendientes: Int {
        app.presentaciones.filter { $0.estado == .sugerida || ($0.papel == .tePresentan && $0.estado == .propuesta) }.count
    }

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

/// Fila de un kith: nombre, puesto y empresa (si los hay), dónde y cuándo. Blanco sobre cristal. Tocarla abre la ficha.
private struct ConnectionRow: View {
    let conexion: Conexion
    var resaltada = false
    let onAbrir: () -> Void
    let onRate: () -> Void

    private var papel: String {
        [conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onAbrir) {
                HStack(spacing: 12) {
                    PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(conexion.otra.nombre)
                            .font(.kithDisplay(17, .bold, relativeTo: .headline))
                            .foregroundStyle(.white)
                        if !papel.isEmpty {
                            Text(papel)
                                .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                        }
                        Text("\(conexion.donde) · \(Formato.dia(conexion.cuando))")
                            .font(.kithDato(13, .semibold, relativeTo: .caption)).foregroundStyle(Theme.blancoSuave)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        ComunidadChip(comunidad: conexion.comunidad, prefijo: "Os conocisteis en").padding(.top, 4)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.softPlain)
            .accessibilityHint("Abre su ficha")
            if conexion.servido == nil {
                Button(action: onRate) {
                    Text("Valorar")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 14)
                        .frame(minHeight: Theme.minTouch)
                        .background(Color.white, in: .capsule)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Valorar el café con \(conexion.otra.nombre)")
            } else if conexion.servido == true {
                Label("Os sirvió", systemImage: "checkmark.seal.fill")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(.white)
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

/// Qué abrir al cerrar la ficha de un kith.
private enum AccionDetalle {
    case valorar(Conexion)
    case presentaciones
}

/// Ficha de un kith: quién es, dónde os conocisteis, por dónde empezasteis, tu valoración y sus presentaciones.
private struct KithDetalle: View {
    let conexion: Conexion
    let presentaciones: [Presentacion]
    let cerrar: (AccionDetalle?) -> Void

    private var papel: String {
        [conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 96)
                    .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                    .padding(.top, 28)
                    .accessibilityHidden(true)
                VStack(spacing: 6) {
                    Text(conexion.otra.nombre)
                        .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    if !papel.isEmpty {
                        Text(papel)
                            .font(.kithTexto(17, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                            .multilineTextAlignment(.center)
                    }
                    if !conexion.otra.ciudad.isEmpty {
                        Label(conexion.otra.ciudad, systemImage: "mappin")
                            .font(.kithDato(14, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Os conocisteis")
                        .font(.kithTexto(15, .bold))
                        .foregroundStyle(Theme.blancoSuave)
                    Label("\(conexion.donde) · \(Formato.dia(conexion.cuando))", systemImage: "cup.and.saucer.fill")
                        .font(.kithTexto(17, .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    ComunidadChip(comunidad: conexion.comunidad, prefijo: "En")
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                .accessibilityElement(children: .combine)
                if let pregunta = conexion.pregunta {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Empezasteis por aquí")
                            .font(.kithTexto(15, .bold))
                            .foregroundStyle(Theme.blancoSuave)
                        Text("«\(pregunta)»")
                            .font(.kithDisplay(20, .bold, relativeTo: .headline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                    .accessibilityElement(children: .combine)
                }
                VStack(spacing: 10) {
                    if conexion.servido == nil {
                        Button("Valorar el café") { cerrar(.valorar(conexion)) }
                            .buttonStyle(BotonBlancoKith())
                        Text("Es privado: solo lo ves tú.")
                            .font(.kithTexto(14, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                    } else {
                        Label(conexion.servido == true ? "Te sirvió este café" : "Este café no te sirvió tanto",
                              systemImage: conexion.servido == true ? "checkmark.seal.fill" : "hand.thumbsdown")
                            .font(.kithTexto(16, .semibold))
                            .frame(minHeight: Theme.minTouch)
                    }
                    if !presentaciones.isEmpty {
                        Button(presentaciones.count == 1 ? "Ver la presentación de este café" : "Ver las \(presentaciones.count) presentaciones de este café") {
                            cerrar(.presentaciones)
                        }
                        .buttonStyle(.kithSecundarioClaro)
                    }
                }
                .padding(.top, 4)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 24)
        }
    }
}

/// Lo que se ve al pulsar «+» sin quedada ni evento: cómo se añade a alguien a Tus kith, y a dónde ir.
private struct ConectarEnPersonaHoja: View {
    let ir: (AppModel.Tab) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "iphone.radiowaves.left.and.right")
                .font(.kith(.title, .semibold))
                .accessibilityHidden(true)
            Text("Conectar en persona")
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .accessibilityAddTraits(.isHeader)
            Text("A Tus kith solo llega gente con la que te has visto. Juntad los iPhone en una quedada confirmada, o haz check-in en el evento y conecta con quien esté dentro.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.blancoSuave)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button("Ver mis quedadas") { ir(.quedadas) }
                .buttonStyle(BotonBlancoKith())
            Button("Ir a Hoy") { ir(.propuestas) }
                .buttonStyle(.kithSecondary)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.margin)
        .padding(.top, 28)
        .padding(.bottom, 12)
    }
}
