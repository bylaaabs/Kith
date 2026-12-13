import SwiftUI

@main
struct KithApp: App {
    @UIApplicationDelegateAdaptor(AvisosDelegate.self) private var avisos
    @State private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                // Oscuro a propósito: sobre el azul, todo lo que no lleva color propio sale blanco.
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
                .onAppear { avisos.app = app }
                // La isla y la Live Activity abren kith://quedada/<id>[/ruta|/buscar]: llevan a esa quedada.
                .onOpenURL { url in
                    guard url.scheme == "kith", url.host() == "quedada",
                          let id = url.pathComponents.dropFirst().first, !id.isEmpty else { return }
                    app.abrirQuedada(id)
                }
        }
    }
}

#if DEBUG
/// Solo en DEBUG, para capturas: `-kithTab quedadas|eventos|red|yo`, `-kithAgitar 1` (agita al arrancar) y `-kithAbrir porque|aceptar|quedada|cambiar|buscar|juntos`.
enum DebugNav {
    static var abrir: String? { UserDefaults.standard.string(forKey: "kithAbrir") }
    static var tab: String? { UserDefaults.standard.string(forKey: "kithTab") }
}
#endif

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch app.paso {
            case .bienvenida: WelcomeView()
            case .alta: AltaRaiz()
            // Solo se monta de cero al cambiar de persona; tras un corte cada pestaña recarga con `app.recargas`.
            case .listo: MainTabView().id(app.generacionSesion)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { AvisoSinServidor() }
        .background(Theme.azul.ignoresSafeArea())
        // La ventana también es azul: lo que asome por debajo en una transición (push, hoja, cubierta) nunca es negro.
        .background(FondoVentana())
        .animation(.smooth, value: app.paso)
        .animation(.smooth, value: app.sinServidor)
        .task {
            await app.arrancar()
            await app.sincronizarRecordatorios()
        }
        .task { await vigilarServidor() }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active {
                Task {
                    await app.reprobarServidor(recargar: true)
                    await app.sincronizarRecordatorios()
                }
            }
        }
        .onChange(of: app.sinServidor) { antes, ahora in
            AccessibilityNotification.Announcement(ahora ? "Sin conexión con Kith." : "Conexión recuperada.").post()
            if antes, !ahora { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        }
        .onChange(of: app.errorMessage, initial: true) { _, mensaje in
            AlertaKithVentana.shared.mostrar(mensaje) { app.errorMessage = nil }
        }
    }
}

/// Pone el azul de Kith como fondo de la ventana (y de las ventanas propias, como la de agitar).
struct FondoVentana: UIViewRepresentable {
    func makeUIView(context: Context) -> Vista { Vista() }
    func updateUIView(_ uiView: Vista, context: Context) {}

    final class Vista: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window, window.windowLevel == .normal else { return }
            window.backgroundColor = UIColor(Theme.azul700)
        }
    }
}

extension RootView {
    /// Vigilante del servidor, cada 5 s: sin servidor, lo vuelve a probar cada 15 s para recuperarse sola;
    /// con servidor, si algún sondeo en segundo plano se quedó sin respuesta, comprueba `/api/salud`.
    fileprivate func vigilarServidor() async {
        var vuelta = 0
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(5))
            vuelta += 1
            if app.sinServidor {
                if vuelta % 3 == 0 { await app.reprobarServidor(recargar: true) }
            } else {
                await app.comprobarTrasFallos()
            }
        }
    }
}

/// Franja fija arriba cuando no hay servidor (en todas las pantallas): no tapa nada y se va sola al volver.
struct AvisoSinServidor: View {
    @Environment(AppModel.self) private var app
    @State private var ajustes = false
    @State private var probando = false
    @State private var sigueSin = 0

    var body: some View {
        if app.sinServidor {
            HStack(spacing: 12) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.kith(.headline))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Sin conexión con Kith")
                        .font(.kith(.subheadline, .bold))
                    Text(detalle)
                        .font(.kithTexto(13, .semibold, relativeTo: .caption))
                        .foregroundStyle(Theme.blancoSuave)
                        .contentTransition(.opacity)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 4)
                Button {
                    Task { await reintentar() }
                } label: {
                    Group {
                        if probando { ProgressView().tint(.white) } else { Text("Reintentar") }
                    }
                    .font(.kith(.footnote, .bold))
                    .padding(.horizontal, 14)
                    .frame(minHeight: 36)
                    .background(Color.white.opacity(0.18), in: .capsule)
                    .contentShape(.capsule)
                }
                .buttonStyle(.softPlain)
                .disabled(probando)
                .accessibilityLabel(probando ? "Probando la conexión" : "Reintentar")
                Button { ajustes = true } label: {
                    Image(systemName: "server.rack")
                        .font(.kith(.footnote, .bold))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.18), in: .circle)
                        .contentShape(.circle)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Servidor")
            }
            .foregroundStyle(.white)
            .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, 8)
            .kithGlass(in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
            .transition(.move(edge: .top).combined(with: .opacity))
            .sensoryFeedback(.error, trigger: sigueSin) { _, n in n > 0 }
            .sheet(isPresented: $ajustes) { HojaServidor() }
        }
    }

    private var detalle: String {
        if sigueSin > 0 { return "Sigue sin responder. Lo volvemos a probar solos." }
        if app.usandoGuardado { return "Ves lo último que cargaste." }
        return "Lo volvemos a probar cada pocos segundos."
    }

    private func reintentar() async {
        probando = true
        let volvio = await app.reprobarServidor(recargar: true, forzar: true)
        probando = false
        if !volvio {
            sigueSin += 1
            AccessibilityNotification.Announcement("Sigue sin responder.").post()
        }
    }
}

/// Hoja "Servidor" con el estilo de Kith (la de Yo › Ajustes y la de la franja sin conexión).
struct HojaServidor: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                ServidorSection(alConectar: { dismiss() })
                    .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
            }
            .tint(.white)
            .foregroundStyle(.white)
            .scrollContentBackground(.hidden)
            .background { FondoKith(fondo: .datos) }
            .navigationTitle("Servidor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }.font(.kith(.headline))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground { FondoKith(fondo: .datos) }
        .presentationCornerRadius(Theme.cardRadius)
    }
}

/// Pestañas sin servidor y sin nada que enseñar: ninguna persona ni quedada, solo el aviso con Probar otra vez.
struct SinServidorView: View {
    @Environment(AppModel.self) private var app
    @State private var probando = false
    @State private var sigueSin = 0
    @State private var ajustes = false

    var body: some View {
        VStack(spacing: 20) {
            DosTazas(size: 72)
            VStack(spacing: 8) {
                Text("No hemos podido cargar tu café")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .accessibilityAddTraits(.isHeader)
                Text(sigueSin > 0 ? "Sigue sin responder. Lo volvemos a probar solos cada pocos segundos." : "Revisa la conexión y prueba otra vez.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .contentTransition(.opacity)
            }
            .multilineTextAlignment(.center)
            VStack(spacing: 12) {
                Button {
                    Task {
                        probando = true
                        let volvio = await app.reprobarServidor(recargar: true, forzar: true)
                        probando = false
                        if !volvio {
                            withAnimation(.smooth) { sigueSin += 1 }
                            AccessibilityNotification.Announcement("Sigue sin responder.").post()
                        }
                    }
                } label: {
                    if probando { ProgressView().tint(Theme.noche) } else { Text("Probar otra vez") }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(probando)
                Button("Servidor") { ajustes = true }
                    .font(.kith(.subheadline, .semibold))
                    .foregroundStyle(.white)
                    .frame(minHeight: Theme.minTouch)
                    .buttonStyle(.softPlain)
            }
        }
        .padding(.horizontal, Theme.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.white)
        .kithFondo(.datos)
        .sensoryFeedback(.error, trigger: sigueSin) { _, n in n > 0 }
        .sheet(isPresented: $ajustes) { HojaServidor() }
    }
}

struct MainTabView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var app = app
        TabView(selection: $app.selectedTab) {
            ConServidor { ProposalsView() }
                .tabItem { Label { Text("Home") } icon: { Image("KithPropuestas") } }
                .badge(app.selectedTab == .propuestas ? 0 : app.solicitudesPendientes)
                .tag(AppModel.Tab.propuestas)
            ConServidor { MeetupsView() }
                .tabItem { Label { Text("Quedadas") } icon: { Image("KithQuedadas") } }
                .tag(AppModel.Tab.quedadas)
            ConServidor { EventosView() }
                .tabItem { Label { Text("Eventos") } icon: { Image("KithFaro") } }
                .tag(AppModel.Tab.eventos)
            NetworkView() // sin red enseña su copia guardada y el aviso dentro de la lista
                .tabItem { Label { Text("Kith") } icon: { Image("KithRed") } }
                .badge(app.porValorar)
                .tag(AppModel.Tab.red)
            MeView()
                .tabItem { Label { Text("Yo") } icon: { Image("KithYo") } }
                .tag(AppModel.Tab.yo)
        }
        .sensoryFeedback(.selection, trigger: app.selectedTab)
        // Una solicitud nueva se nota en cualquier pestaña: vibración y la marca en Home.
        .sensoryFeedback(.success, trigger: app.solicitudesPendientes) { antes, ahora in ahora > antes }
        .task { await app.vigilarSolicitudes() }
        .task(id: app.recargas) { await app.contarPorValorar() }
        // Agitar desde cualquier pantalla, solo con la sesión hecha (el alta no monta esta vista).
        .onAppear {
            AgitarGlobal.shared.abrir = { [app] instante in Task { await AgitarVentana.shared.agitado(app, en: instante) } }
            AgitarGlobal.shared.activo = true
        }
        // Al cambiar de persona la vista nueva aparece antes de que se vaya la vieja: solo se apaga sin sesión.
        .onDisappear { if app.paso != .listo { AgitarGlobal.shared.activo = false } }
        // Agitar no tiene botón: con VoiceOver, la acción «Agitar para conectar» o el toque mágico (dos dedos, doble toque).
        .accessibilityAction(named: "Agitar para conectar") { AgitarGlobal.shared.agitado(forzado: true) }
        .accessibilityAction(.magicTap) { AgitarGlobal.shared.agitado(forzado: true) }
        #if DEBUG
        .task {
            guard AgitarEjemplo.lanzar else { return }
            try? await Task.sleep(for: .seconds(1.5))
            AgitarGlobal.shared.agitado(forzado: true)
        }
        .onAppear {
            switch DebugNav.tab {
            case "quedadas": app.selectedTab = .quedadas
            case "eventos": app.selectedTab = .eventos
            case "red": app.selectedTab = .red
            case "yo": app.selectedTab = .yo
            default: break
            }
        }
        // `-kithRecorrer 1`: pasa por todas las pestañas cada 2 s, para grabar las transiciones del fondo.
        .task {
            guard UserDefaults.standard.string(forKey: "kithRecorrer") == "1" else { return }
            for tab in [AppModel.Tab.quedadas, .eventos, .red, .yo, .propuestas, .red] {
                try? await Task.sleep(for: .seconds(2))
                app.selectedTab = tab
            }
        }
        #endif
    }
}

/// Enseña la pestaña. Sin servidor, solo cambia al aviso a pantalla completa si la pestaña aún no ha podido
/// cargar nada y tampoco hay nada guardado: una pestaña con datos se queda (y lo que tenga abierto encima, como
/// el encuentro), con la franja arriba. Nunca datos de ejemplo.
private struct ConServidor<Contenido: View>: View {
    @Environment(AppModel.self) private var app
    @ViewBuilder var contenido: () -> Contenido
    @State private var conDatos = false

    var body: some View {
        Group {
            if app.sinServidor, !conDatos, !app.hayGuardado { SinServidorView() } else { contenido() }
        }
        .onChange(of: app.servidorVisto && !app.sinServidor, initial: true) { _, ok in
            if ok { conDatos = true }
        }
    }
}

/// "Algo ha fallado" con la marca de Kith (cristal sobre azul, texto blanco, botón blanco), en su propia ventana
/// para que salga también encima de hojas y del encuentro a pantalla completa, como una alerta del sistema.
@MainActor
final class AlertaKithVentana {
    static let shared = AlertaKithVentana()
    private var ventana: UIWindow?
    private let modelo = Modelo()

    @Observable final class Modelo {
        var mensaje: String?
        var cerrar: () -> Void = {}
    }

    func mostrar(_ mensaje: String?, cerrar: @escaping () -> Void) {
        modelo.cerrar = cerrar
        guard let mensaje else {
            withAnimation(.smooth(duration: 0.2)) { modelo.mensaje = nil }
            Task { try? await Task.sleep(for: .milliseconds(250)); if modelo.mensaje == nil { ventana?.isHidden = true } }
            return
        }
        if ventana == nil {
            let escena = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
                .first { $0.activationState == .foregroundActive } ?? UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
            guard let escena else { return }
            let v = UIWindow(windowScene: escena)
            v.windowLevel = .alert
            v.backgroundColor = .clear
            let host = UIHostingController(rootView: AlertaKith(modelo: modelo))
            host.view.backgroundColor = .clear
            v.rootViewController = host
            ventana = v
        }
        ventana?.isHidden = false
        withAnimation(.spring(duration: 0.35, bounce: 0.2)) { modelo.mensaje = mensaje }
    }
}

private struct AlertaKith: View {
    let modelo: AlertaKithVentana.Modelo

    var body: some View {
        ZStack {
            if let mensaje = modelo.mensaje {
                Theme.azul.opacity(0.45)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .accessibilityHidden(true)
                VStack(spacing: 14) {
                    Image(systemName: "exclamationmark.bubble.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .accessibilityHidden(true)
                    Text("Algo ha fallado")
                        .font(.kithDisplay(22, .heavy, relativeTo: .title3))
                        .accessibilityAddTraits(.isHeader)
                    Text(mensaje)
                        .font(.kithTexto(16, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Vale") { modelo.cerrar() }
                        .buttonStyle(BotonBlancoKith())
                        .padding(.top, 6)
                }
                .foregroundStyle(.white)
                .padding(24)
                .frame(maxWidth: 360)
                .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                .padding(.horizontal, 28)
                .transition(.scale(scale: 0.92).combined(with: .opacity))
                .accessibilityElement(children: .contain)
                .accessibilityAddTraits(.isModal)
                .accessibilityAction(.escape) { modelo.cerrar() }
                .sensoryFeedback(Haptics.aviso, trigger: mensaje)
                .onAppear {
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                    AccessibilityNotification.Announcement("Algo ha fallado. \(mensaje)").post()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }
}
