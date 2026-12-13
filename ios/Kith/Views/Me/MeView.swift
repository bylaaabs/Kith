import SwiftUI
import UIKit

/// Yo: identidad y actividad arriba. La hoja de opciones («…») reúne la gestión de la cuenta.
struct MeView: View {
    @Environment(AppModel.self) private var app
    @State private var reviewing = false
    @State private var editando = false
    @State private var eligiendoFranjas = false
    @State private var editandoContacto = false
    @Environment(\.dynamicTypeSize) private var tipo
    @Environment(\.accessibilityReduceMotion) private var reducir
    private enum DestinoAjustes: String, Identifiable {
        case ajustes, demo, servidor, galeria
        var id: String { rawValue }
        var apartado: AjustesView.Apartado? {
            switch self {
            case .ajustes: nil
            case .demo: .demo
            case .servidor: .servidor
            case .galeria: .galeria
            }
        }
    }
    @State private var destinoAjustes: DestinoAjustes?
    @State private var opciones = false
    /// Lo elegido en la hoja de opciones: se abre al cerrarse la hoja (una hoja no se abre encima de otra que se va).
    @State private var opcionPendiente: OpcionPerfil?
    @State private var conexiones: [Conexion] = []
    /// Estado de "Lo que has construido": los números suben desde 0 cuando llegan los datos.
    @State private var cifras: EstadoCifras = .cargando
    /// Se ha cambiado de servidor en Ajustes: al cerrar la hoja se recargan las pestañas.
    @State private var servidorCambiado = false

    enum EstadoCifras: Equatable { case cargando, listas, fallo }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let u = app.usuario {
                        IdentidadPerfil(usuario: u)
                            .padding(.bottom, 4)
                        actividad
                        accionesRapidas
                        ProfileCard(usuario: u)
                            .padding(.top, 4)
                        disponibilidad(u)
                    } else {
                        ContentUnavailableView {
                            Label("Perfil no disponible", systemImage: "person.crop.circle")
                        } actions: {
                            Button("Reintentar") { Task { await recargar() } }
                                .buttonStyle(BotonBlancoKith())
                        }
                    }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .refreshable { await recargar() }
            .kithFondo(.datos)
            .barraYo(alMantener: { mostrarAjustes() }, abrirOpciones: { opciones = true })
            .accessibilityAction(named: "Ajustes") { mostrarAjustes() }
            .accessibilityAction(named: "Opciones del perfil") { opciones = true }
            .sheet(isPresented: $opciones, onDismiss: abrirPendiente) {
                OpcionesPerfilSheet { opcionPendiente = $0 }
            }
            .task(id: app.recargas) { await recargar() }
            #if DEBUG
            .task {
                guard let abrir = DebugNav.abrir else { return }
                try? await Task.sleep(for: .seconds(1))
                switch abrir {
                case "ajustes": destinoAjustes = .ajustes
                case "opciones": opciones = true
                case "galeria": destinoAjustes = .galeria
                default: break
                }
            }
            #endif
            .sensoryFeedback(Haptics.golpeSuave, trigger: cifras) { antes, ahora in antes == .cargando && ahora == .listas }
            .sheet(isPresented: $reviewing) {
                WeeklyReviewView()
                    .presentationDragIndicator(.visible)
                    .presentationDetents([.medium, .large])
                    .presentationBackground { FondoKith(fondo: .faro) }
                    .presentationCornerRadius(Theme.cardRadius)
            }
            .sheet(isPresented: $editando) {
                if let u = app.usuario {
                    EditarPerfilView(usuario: u)
                        .presentationDetents([.large])
                        .presentationBackground { FondoKith(fondo: .faro) }
                        .presentationCornerRadius(Theme.cardRadius)
                }
            }
            .sheet(isPresented: $eligiendoFranjas) {
                DisponibilidadView(inicial: app.usuario?.disponibilidad ?? [])
                    .presentationDetents([.medium, .large])
                    .presentationBackground { FondoKith(fondo: .faro) }
                    .presentationCornerRadius(Theme.cardRadius)
            }
            .sheet(item: $destinoAjustes, onDismiss: {
                if servidorCambiado { servidorCambiado = false; app.recargas += 1 }
            }) { destino in
                AjustesView(servidorCambiado: $servidorCambiado, abrir: destino.apartado)
            }
            .sheet(isPresented: $editandoContacto) {
                ContactoKithView()
                    .presentationDetents([.large])
                    .presentationBackground { FondoKith(fondo: .datos) }
                    .presentationCornerRadius(Theme.cardRadius)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private func mostrarAjustes() {
        destinoAjustes = .ajustes
    }

    private func abrirPendiente() {
        guard let opcion = opcionPendiente else { return }
        opcionPendiente = nil
        switch opcion {
        case .repaso: reviewing = true
        case .disponibilidad: eligiendoFranjas = true
        case .ajustes: destinoAjustes = .ajustes
        case .servidor: destinoAjustes = .servidor
        case .demo: destinoAjustes = .demo
        case .galeria: destinoAjustes = .galeria
        }
    }

    private var accionesRapidas: some View {
        let layout = tipo.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Button { editando = true } label: {
                Label("Editar perfil", systemImage: "pencil")
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    .background(.white, in: .capsule)
                    .contentShape(.capsule)
            }
            Button { editandoContacto = true } label: {
                Label("Contacto", systemImage: "person.crop.rectangle")
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                    .kithGlass(in: Capsule())
                    .contentShape(.capsule)
            }
            .accessibilityHint(resumenContacto)
        }
        .font(.kith(.subheadline, .semibold))
        .buttonStyle(.softPlain)
    }

    private func disponibilidad(_ u: Usuario) -> some View {
        Button { eligiendoFranjas = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "calendar")
                    .font(.kith(.title3, .semibold))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Cuándo te va bien").font(.kith(.headline))
                    Text(Franjas.resumen(u.disponibilidad ?? []))
                        .font(.kithTexto(15, .medium))
                        .foregroundStyle(Theme.blancoSuave)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.kith(.subheadline, .semibold))
                    .accessibilityHidden(true)
            }
            .kithFila(padding: 18)
            .contentShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
        }
        .buttonStyle(.softPlain)
        .accessibilityElement(children: .combine)
    }

    /// Qué compartes con tus kith tras el tap (LinkedIn, correo o nada).
    private var resumenContacto: String {
        let c = app.usuario?.contacto
        let partes = [c?.linkedin.map { _ in "LinkedIn" }, c?.email.map { _ in "correo" }].compactMap { $0 }
        return partes.isEmpty ? "Opcional. Solo lo ven tras el tap." : "Compartes \(partes.joined(separator: " y "))"
    }

    // MARK: Lo que has construido

    private var cuantosKith: Int { conexiones.count }
    private var cafesUtiles: Int { conexiones.filter { $0.servido == true }.count }
    /// Solo las presentaciones que han salido bien (la otra persona dijo que sí).
    private var presentados: Int {
        app.presentaciones.filter { $0.papel == .presentas && $0.estado == .aceptada }.count
    }

    @ViewBuilder private var actividad: some View {
        if cifras == .fallo {
            Button { Task { await cargarCifras() } } label: {
                Label("Recargar actividad", systemImage: "arrow.clockwise")
                    .font(.kith(.subheadline, .semibold))
                    .frame(minHeight: Theme.minTouch)
            }
            .buttonStyle(.softPlain)
        } else {
            Button { app.selectedTab = .red } label: {
                let layout = tipo.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: 6))
                    : AnyLayout(HStackLayout(alignment: .top, spacing: 6))
                layout {
                    cifra(cuantosKith, "kith")
                    if !tipo.isAccessibilitySize { separador }
                    cifra(cafesUtiles, cafesUtiles == 1 ? "café útil" : "cafés útiles")
                    if !tipo.isAccessibilitySize { separador }
                    cifra(presentados, presentados == 1 ? "presentado" : "presentados")
                }
                .redacted(reason: cifras == .cargando ? .placeholder : [])
                .contentShape(.rect)
            }
            .buttonStyle(.softPlain)
            .disabled(cifras == .cargando)
            .accessibilityLabel(cifras == .listas
                ? "\(cuantosKith) kith, \(cafesUtiles) cafés útiles, \(presentados) presentados"
                : "Cargando actividad")
            .accessibilityHint("Abre tu red de kith")
        }
    }

    private var separador: some View {
        Rectangle().fill(Color.white.opacity(0.35))
            .frame(width: 1, height: 32)
            .padding(.top, 8)
            .accessibilityHidden(true)
    }

    private func cifra(_ valor: Int, _ etiqueta: LocalizedStringKey) -> some View {
        let layout = tipo.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: 10))
            : AnyLayout(VStackLayout(spacing: 2))
        return layout {
            Text("\(valor)")
                .font(.kithDato(26, .heavy, relativeTo: .title2))
                .contentTransition(.numericText(value: Double(valor)))
            Text(etiqueta)
                .font(.kithTexto(14, .semibold, relativeTo: .caption))
                .foregroundStyle(Theme.blancoSuave)
                .multilineTextAlignment(tipo.isAccessibilitySize ? .leading : .center)
        }
        .frame(maxWidth: .infinity, minHeight: Theme.minTouch, alignment: tipo.isAccessibilitySize ? .leading : .center)
    }

    /// Ficha y cifras en silencio: si el servidor no responde, lo dice el aviso de arriba, no una alerta.
    private func recargar() async {
        async let ficha: Void = cargarFicha()
        async let numeros: Void = cargarCifras()
        _ = await (ficha, numeros)
    }

    private func cargarFicha() async {
        if let u = await app.intentar(silencioso: true, { try await $0.yo() }) { app.usuario = u }
    }

    private func cargarCifras() async {
        if cifras == .fallo { cifras = .cargando }
        let red = await app.intentar(silencioso: true, { try await $0.red() })
        let presentacionesOK = await app.cargarPresentaciones(silencioso: true)
        guard let red, presentacionesOK else {
            if cifras != .listas { cifras = .fallo }
            return
        }
        withAnimation(reducir ? nil : .smooth(duration: 0.35)) {
            conexiones = red
            cifras = .listas
        }
    }
}

// MARK: - Ajustes

/// Cada apartado muestra solo sus propios controles. Demo, Servidor y la galería también se abren desde la hoja de opciones.
struct AjustesView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Binding var servidorCambiado: Bool
    @State private var preparacion = PreparacionDemo()
    @State private var ruta: [Apartado]

    enum Apartado: Hashable {
        case cuenta, permisos, servidor, demo, galeria

        var nombre: LocalizedStringKey {
            switch self {
            case .cuenta: "Tu cuenta"
            case .permisos: "Preparar este iPhone"
            case .servidor: "Servidor"
            case .demo: "Demo"
            case .galeria: "Ver todas las pantallas"
            }
        }

        var simbolo: String {
            switch self {
            case .cuenta: "person.crop.circle"
            case .permisos: "checklist"
            case .servidor: "antenna.radiowaves.left.and.right"
            case .demo: "play.circle"
            case .galeria: "square.grid.2x2"
            }
        }
    }

    init(servidorCambiado: Binding<Bool>, abrir: Apartado? = nil) {
        _servidorCambiado = servidorCambiado
        _ruta = State(initialValue: abrir.map { [$0] } ?? [])
    }

    var body: some View {
        NavigationStack(path: $ruta) {
            Form {
                Section {
                    acceso(.cuenta)
                    acceso(.permisos)
                }
                .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
                Section {
                    acceso(.demo)
                    acceso(.servidor)
                } header: {
                    Text("Herramientas")
                }
                .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
                Section {
                    acceso(.galeria)
                } header: {
                    Text("Diseño")
                } footer: {
                    Text("Abre cada pantalla de la app con datos de muestra, sin servidor. Solo para mirar: nada de lo que hagas ahí cambia tu cuenta.")
                }
                .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
            }
            .foregroundStyle(.white)
            .scrollContentBackground(.hidden)
            .background { FondoKith(fondo: .datos) }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { cerrar }
            .navigationDestination(for: Apartado.self) { apartado in
                detalle(apartado)
            }
        }
        .tint(.white)
        .presentationDetents([.large])
        .presentationBackground { FondoKith(fondo: .datos) }
        .presentationCornerRadius(Theme.cardRadius)
        .sensoryFeedback(Haptics.elegir, trigger: ruta)
        .sensoryFeedback(.success, trigger: preparacion.preparando) { antes, ahora in antes && !ahora }
    }

    private func acceso(_ apartado: Apartado) -> some View {
        NavigationLink(value: apartado) {
            HStack(spacing: 14) {
                Image(systemName: apartado.simbolo)
                    .font(.kith(.title3, .semibold))
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(apartado.nombre).font(.kith(.headline))
                    Group {
                        switch apartado {
                        case .cuenta: Text(app.usuario?.nombre ?? "")
                        case .permisos: Text("Permisos para el encuentro")
                        case .demo: Text("Emparejar, simular y probar")
                        case .galeria: Text("Cada pantalla, con datos de muestra")
                        case .servidor: Text(URL(string: app.serverURL)?.host() ?? app.serverURL)
                        }
                    }
                    .font(.kith(.footnote, .medium))
                    .foregroundStyle(Theme.blancoSuave)
                }
            }
            .padding(.vertical, 6)
        }
    }

    @ViewBuilder private func detalle(_ apartado: Apartado) -> some View {
        if apartado == .galeria {
            GaleriaPantallasView()
                .toolbar { cerrar }
        } else {
            formulario(apartado)
        }
    }

    private func formulario(_ apartado: Apartado) -> some View {
        Form {
            Group {
                switch apartado {
                case .cuenta: CuentaSection()
                case .permisos: prepararSection
                case .servidor: ServidorSection(alCambiar: { servidorCambiado = true })
                case .demo:
                    DemoPairSection(alTerminar: { dismiss() })
                    if app.atajosDemo || app.servidorDemo { DemoPresentacionesSection() }
                case .galeria: EmptyView()
                }
            }
            .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
        }
        .foregroundStyle(.white)
        .scrollContentBackground(.hidden)
        .background { FondoKith(fondo: .datos) }
        .navigationTitle(apartado.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { cerrar }
    }

    @ToolbarContentBuilder private var cerrar: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Listo") { dismiss() }.font(.kith(.headline))
        }
    }

    private var prepararSection: some View {
        Section {
            Button {
                Task { await preparacion.preparar(ubicacion: app.ubicacion) }
            } label: {
                HStack {
                    Label(preparacion.preparando ? "Preparando…" : "Preparar este iPhone", systemImage: "checklist")
                    if preparacion.preparando { Spacer(); ProgressView().tint(.white) }
                }
            }
            .disabled(preparacion.preparando)
            .sensoryFeedback(Haptics.confirmar, trigger: preparacion.preparando) { _, ahora in ahora }
            ForEach(preparacion.pasos) { paso in
                VStack(alignment: .leading, spacing: 6) {
                    LabeledContent(paso.nombre) {
                        Text(paso.estado).font(.kith(.footnote)).multilineTextAlignment(.trailing)
                    }
                    if paso.denegado { AbrirAjustesBoton() }
                }
            }
        } header: {
            Text("Preparar este iPhone")
        } footer: {
            Text("Pide uno a uno los permisos del encuentro (red local, dispositivos cercanos, cámara y ubicación) para que no salten en mitad de un café. Acepta todos.")
        }
    }
}

/// Lleva a Ajustes › Kith para activar un permiso: la única salida de la app que se permite.
struct AbrirAjustesBoton: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        } label: {
            Label("Abrir Ajustes", systemImage: "arrow.up.forward.app")
                .font(.kith(.subheadline, .semibold))
        }
        .buttonStyle(.softPlain)
    }
}

/// Tu cuenta: tu id (para emparejar dos iPhone) y eliminar la cuenta.
struct CuentaSection: View {
    @Environment(AppModel.self) private var app
    @State private var copiado = 0
    @State private var confirmarBorrado = false
    @State private var borrando = false
    @State private var fallo: String?

    var body: some View {
        Section {
            if let id = app.usuario?.id {
                HStack {
                    LabeledContent("Tu id") {
                        Text(id).font(.kith(.body, .semibold)).textSelection(.enabled)
                    }
                    Button {
                        UIPasteboard.general.string = id
                        copiado += 1
                    } label: {
                        Image(systemName: copiado > 0 ? "checkmark" : "doc.on.doc")
                            .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
                            .contentShape(.rect)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .buttonStyle(.softPlain)
                    .accessibilityLabel(copiado > 0 ? "Id copiado" : "Copiar tu id")
                    .sensoryFeedback(.success, trigger: copiado)
                }
            }
            Button(role: .destructive) { confirmarBorrado = true } label: {
                HStack {
                    Label("Eliminar cuenta", systemImage: "trash")
                    if borrando { Spacer(); ProgressView().tint(.white) }
                }
            }
            .disabled(borrando || app.usuario == nil)
            .confirmationDialog("¿Eliminar tu cuenta?", isPresented: $confirmarBorrado, titleVisibility: .visible) {
                Button("Eliminar cuenta", role: .destructive) { Task { await borrar() } }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borran tu carta, tus propuestas, tus quedadas y tus kith. No se puede deshacer.")
            }
            if let fallo {
                Text(fallo).font(.kith(.footnote)).foregroundStyle(Theme.blancoSuave)
            }
        } header: {
            Text("Tu cuenta")
        } footer: {
            Text("Copia tu id y pégalo en el otro iPhone (Demo › Emparejarnos) para probar el encuentro entre los dos.")
        }
        .sensoryFeedback(.error, trigger: fallo) { _, ahora in ahora != nil }
    }

    private func borrar() async {
        borrando = true
        defer { borrando = false }
        fallo = nil
        if await app.eliminarCuenta() {
            Haptics.confirmarAhora()
        } else {
            fallo = app.ultimoError ?? "No se ha podido eliminar. Prueba otra vez."
        }
    }
}

/// URL del servidor y botón Probar (en Ajustes y en la hoja del aviso sin conexión).
struct ServidorSection: View {
    @Environment(AppModel.self) private var app
    /// Al guardar otra URL. Sin él, las pestañas se recargan en el momento.
    var alCambiar: (() -> Void)? = nil
    /// Al conectar con éxito (la hoja de la franja se cierra sola).
    var alConectar: (() -> Void)? = nil
    @State private var serverDraft = ""
    @State private var serverStatus: String?
    @State private var comprobando = false
    @State private var resultado: Bool?

    var body: some View {
        Section {
            LabeledContent("URL") {
                TextField(AppModel.defaultServerURL, text: $serverDraft)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(.trailing)
                    .submitLabel(.go)
                    .onSubmit(guardarServidor)
            }
            Button(action: guardarServidor) {
                HStack {
                    Label(comprobando ? "Comprobando…" : "Probar", systemImage: "antenna.radiowaves.left.and.right")
                    Spacer()
                    if comprobando { ProgressView().tint(.white) }
                    else if let resultado {
                        Image(systemName: resultado ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .accessibilityLabel(resultado ? "Conectado" : "No responde")
                    }
                }
            }
            .disabled(comprobando)
            if serverDraft != AppModel.defaultServerURL {
                Button("Usar la del build (\(AppModel.defaultServerURL))") {
                    serverDraft = AppModel.defaultServerURL
                    guardarServidor()
                }
                .font(.kith(.footnote))
                .disabled(comprobando)
            }
            if let serverStatus {
                Text(serverStatus).font(.kith(.footnote)).foregroundStyle(Theme.blancoSuave)
            }
        } header: {
            Text("Servidor").foregroundStyle(Theme.blancoSuave)
        } footer: {
            Text("Pon la IP del Mac con el servidor (p. ej. http://192.168.1.20:8787) y pulsa Probar: se guarda si responde. La app solo usa datos del servidor.")
                .foregroundStyle(Theme.blancoSuave)
        }
        .sensoryFeedback(trigger: resultado) { _, ahora in
            guard let ahora else { return nil }
            return ahora ? .success : .error
        }
        .onAppear { serverDraft = app.serverURL }
    }

    private func guardarServidor() {
        let url = serverDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = URL(string: url), parsed.scheme?.hasPrefix("http") == true, parsed.host() != nil else {
            serverStatus = "La URL no es válida. Empieza por http:// o https://."
            resultado = false
            return
        }
        serverStatus = nil
        resultado = nil
        comprobando = true
        Task {
            defer { comprobando = false }
            do {
                let salud = try await APIClient(baseURL: parsed, token: nil, session: app.sesionHTTP, timeout: 4).salud()
                let cambia = url != app.serverURL
                app.serverURL = url
                app.servidorDemo = salud.demo; app.atajosDemo = salud.atajos ?? salud.demo
                let motor = salud.motorDegradado == true ? " Motor degradado (\(salud.motor ?? "?")): las propuestas salen del stub." : ""
                serverStatus = (salud.demo ? "Conectado (servidor en modo demo, un solo iPhone)." : "Conectado.") + motor
                resultado = true
                let volvio = app.sinServidor
                app.servidorRespondio(recargar: false)
                AccessibilityNotification.Announcement("Conectado.").post()
                if cambia {
                    // El token es del servidor de antes: si este no lo conoce, `intentar` cierra la sesión y lo dice.
                    if app.token != nil, let u = await app.intentar(silencioso: true, { try await $0.yo() }) { app.usuario = u }
                    if app.token == nil { serverStatus = "Conectado. Tu sesión era del otro servidor: vuelve a entrar." }
                }
                if cambia || volvio {
                    if let alCambiar { alCambiar() } else { app.recargas += 1 }
                }
                if let alConectar {
                    try? await Task.sleep(for: .milliseconds(700))
                    alConectar()
                }
            } catch {
                serverStatus = "No responde. Comprueba que el Mac y el iPhone están en la misma wifi y que el servidor está arrancado."
                resultado = false
            }
        }
    }
}

// MARK: - Repaso semanal

/// Repaso semanal de 30 s, por voz o escrito. Tu agente decide si sigue valiendo, si añade algo o si lo cambia.
struct WeeklyReviewView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var voice = Voice()
    @State private var text = ""
    /// Lo escrito antes de empezar a dictar: el dictado se añade detrás, no lo borra.
    @State private var base = ""
    @State private var seconds = 30
    @State private var sending = false
    @State private var sinMicro = false
    @State private var fallo: String?
    @State private var hecho: RespuestaRepaso?

    private var limpio: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            Group {
                if let hecho { resultado(hecho) } else { formulario }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: voice.transcript) {
            guard voice.isListening else { return }
            text = [base, voice.transcript].filter { !$0.isEmpty }.joined(separator: base.isEmpty ? "" : " ")
        }
        .task(id: voice.isListening) {
            guard voice.isListening else { return }
            while seconds > 0, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                seconds -= 1
            }
            if voice.isListening { voice.stopListening() }
        }
        .sensoryFeedback(Haptics.pulsar, trigger: voice.isListening)
        .sensoryFeedback(.success, trigger: hecho != nil) { _, ahora in ahora }
        .sensoryFeedback(.error, trigger: fallo) { _, ahora in ahora != nil }
        .onDisappear {
            voice.stopListening(); voice.stopSpeaking()
            // Si cambió lo que buscas, el servidor rehízo las propuestas sin tocar: Hoy no puede enseñar las de antes.
            if let hecho, hecho.accion != .sigue { app.recargas += 1 }
        }
    }

    private var formulario: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("¿Sigue valiendo lo que buscas?")
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .padding(.top, 28)
                .accessibilityAddTraits(.isHeader)
            if let busca = app.usuario?.busca, !busca.isEmpty {
                Text("Ahora mismo: \(busca.map { "«\($0)»" }.joined(separator: ", "))")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
            TextField("", text: $text, prompt: Text("«Sí, sigue igual» o lo que buscas ahora").foregroundStyle(Color.white.opacity(0.6)), axis: .vertical)
                .font(.kithTexto(17, .semibold))
                .lineLimit(3...6)
                .tint(.white)
                .kithFila(padding: 14)
                .disabled(voice.isListening)
            if sinMicro {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Para hablar, activa el micrófono y el reconocimiento de voz. Mientras, puedes escribirlo.")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                    AbrirAjustesBoton()
                }
            }
            if let fallo {
                Text(fallo).font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
            }
            HStack(spacing: 12) {
                Button { Task { await hablar() } } label: {
                    Label(voice.isListening ? "Parar (\(seconds) s)" : "Hablar", systemImage: voice.isListening ? "stop.fill" : "mic.fill")
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                        .kithGlass(in: Capsule())
                        .contentShape(.capsule)
                }
                .buttonStyle(.softPlain)
                .disabled(sending)
                Button {
                    Task { await enviar() }
                } label: {
                    if sending { ProgressView().tint(Theme.noche) } else { Text("Enviar") }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(limpio.isEmpty || sending || voice.isListening)
            }
            Spacer()
        }
    }

    private func resultado(_ r: RespuestaRepaso) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(r.accion == .sigue ? "Sigue valiendo" : "Apuntado")
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .padding(.top, 28)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 8) {
                Text(r.accion == .sigue ? "Sigues buscando:" : "Ahora buscas:")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                ForEach(r.usuario.busca, id: \.self) { b in
                    Text("«\(b)»").font(.kithTexto(17, .semibold))
                }
            }
            .kithFila(padding: 16)
            .accessibilityElement(children: .combine)
            Text(r.accion == .sigue
                 ? "Tus propuestas siguen buscando lo mismo."
                 : "Tus próximas propuestas ya lo tienen en cuenta.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.blancoSuave)
            Button("Listo") {
                Haptics.confirmarAhora()
                dismiss()
            }
            .buttonStyle(BotonBlancoKith())
            Spacer()
        }
    }

    /// El permiso se pide al primer toque, no al abrir: quien solo quiere escribir no ve la alerta.
    private func hablar() async {
        if voice.isListening {
            voice.stopListening()
            return
        }
        guard await voice.authorize() else {
            sinMicro = true
            return
        }
        sinMicro = false
        base = limpio
        seconds = 30
        do {
            try voice.startListening()
            if !voice.isListening { fallo = "El dictado no está disponible ahora. Escríbelo." }
        } catch {
            fallo = "No se ha podido usar el micrófono. Escríbelo."
        }
    }

    private func enviar() async {
        sending = true
        defer { sending = false }
        fallo = nil
        let t = limpio
        if let r = await app.intentar(silencioso: true, { try await $0.repaso(texto: t) }) {
            app.usuario = r.usuario
            withAnimation(.smooth(duration: 0.3)) { hecho = r }
        } else {
            fallo = app.ultimoError ?? "No ha salido. Prueba otra vez."
        }
    }
}

// MARK: - Demo

/// Ajustes › Demo: empareja tu usuario con otro real (por id) para probar con dos iPhone.
struct DemoPairSection: View {
    @Environment(AppModel.self) private var app
    /// Al emparejar: cierra Ajustes para ver la quedada.
    var alTerminar: () -> Void = {}
    @State private var otherId = ""
    @State private var result: String?
    @State private var enCurso = false
    @State private var exito: Bool?
    @State private var reiniciando = false

    private var idLimpio: String { otherId.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        @Bindable var app = app
        Section {
            if app.usuario?.demoEquipo == true {
                Button { Task { await reiniciarEquipo() } } label: {
                    HStack {
                        Label(reiniciando ? "Preparando la demo…" : "Empezar la demo otra vez", systemImage: "arrow.counterclockwise")
                        if reiniciando { Spacer(); ProgressView().tint(.white) }
                    }
                }
                .disabled(reiniciando || enCurso)
            }
            if app.puedeSimularEvento {
                Toggle("Estoy en el sitio", isOn: $app.simularEnEvento)
                    .sensoryFeedback(Haptics.elegir, trigger: app.simularEnEvento)
            }
            ToggleIslaDemo()
            SimularEncuentroAjuste()
            HStack {
                TextField("Id de la otra persona (U… o R…)", text: $otherId)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit { Task { await pair() } }
                PasteButton(payloadType: String.self) { textos in
                    if let t = textos.first { otherId = t.trimmingCharacters(in: .whitespacesAndNewlines) }
                }
                .labelStyle(.iconOnly)
                .buttonBorderShape(.capsule)
            }
            Button { Task { await pair() } } label: {
                HStack {
                    Label(enCurso ? "Emparejando…" : "Emparejarnos", systemImage: "link")
                    if enCurso { Spacer(); ProgressView().tint(.white) }
                }
            }
            .disabled(idLimpio.isEmpty || app.usuario == nil || enCurso)
            .sensoryFeedback(Haptics.confirmar, trigger: enCurso) { _, ahora in ahora }
            if let result {
                Text(result).font(.kith(.footnote)).foregroundStyle(Theme.blancoSuave)
            }
        } header: {
            Text("Demo")
        } footer: {
            if app.usuario?.demoEquipo == true {
                Text("«Empezar la demo otra vez» borra la carta, la quedada y la conexión con el resto del equipo y os pone una carta nueva en Home. Se puede repetir las veces que haga falta.")
            }
            Text(app.puedeSimularEvento
                 ? "«Estoy en el sitio» simula que estás en el evento (sin GPS). Emparejarnos crea la propuesta y la quedada entre los dos para probar Buscar y el tap con dos iPhone. «Isla de demo» enseña tu café confirmado en la Dynamic Island como si fuera dentro de 25 min."
                 : "Crea la propuesta y la quedada entre los dos para probar Buscar y el tap con dos iPhone. «Isla de demo» enseña tu café confirmado en la Dynamic Island como si fuera dentro de 25 min.")
        }
        .sensoryFeedback(trigger: exito) { _, ahora in
            guard let ahora else { return nil }
            return ahora ? .success : .error
        }
    }

    /// Equipo de la demo: todo a cero con el resto del equipo y una carta nueva en Home.
    private func reiniciarEquipo() async {
        guard !reiniciando else { return }
        reiniciando = true
        exito = nil
        defer { reiniciando = false }
        guard await app.intentar(silencioso: true, { try await $0.reiniciarDemoEquipo() }) != nil else {
            result = app.ultimoError ?? "No se ha podido reiniciar la demo."
            exito = false
            return
        }
        exito = true
        result = "Lista: tenéis una carta nueva en Home."
        app.recargas += 1
        app.selectedTab = .propuestas
        try? await Task.sleep(for: .milliseconds(450))
        alTerminar()
    }

    private func pair() async {
        guard let me = app.usuario?.id, !idLimpio.isEmpty, !enCurso else { return }
        enCurso = true
        exito = nil
        defer { enCurso = false }
        let other = idLimpio
        guard let r = await app.intentar(silencioso: true, { try await $0.demoPareja(a: me, b: other, match: true) }) else {
            result = app.ultimoError ?? "No se ha podido emparejar."
            exito = false
            return
        }
        exito = true
        if let q = r.quedadaId {
            result = "Hecho: ya tenéis quedada."
            app.quedadaAbierta = q
            app.selectedTab = .quedadas
        } else {
            result = "Hecho: tenéis una propuesta."
            app.selectedTab = .propuestas
        }
        try? await Task.sleep(for: .milliseconds(450))
        alTerminar()
    }
}
