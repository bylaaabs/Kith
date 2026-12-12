import SwiftUI

@main
struct KithApp: App {
    @UIApplicationDelegateAdaptor(AvisosDelegate.self) private var avisos
    @State private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }
}

#if DEBUG
/// Solo en DEBUG, para capturas: `-kithTab quedadas|red|yo` y `-kithAbrir porque|aceptar|quedada|cambiar|buscar|juntos`.
enum DebugNav {
    static var abrir: String? { UserDefaults.standard.string(forKey: "kithAbrir") }
    static var tab: String? { UserDefaults.standard.string(forKey: "kithTab") }
}
#endif

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var app = app
        Group {
            switch app.paso {
            case .bienvenida: WelcomeView()
            case .alta: AltaRaiz()
            case .listo: MainTabView().id(app.recargas)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if app.paso != .listo { AvisoSinServidor() }
        }
        .background(Theme.azul.ignoresSafeArea())
        .animation(.smooth, value: app.paso)
        .task {
            await app.arrancar()
            app.abrirQuedadaDelAviso()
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
        .onReceive(NotificationCenter.default.publisher(for: .kithAbrirQuedada)) { _ in app.abrirQuedadaDelAviso() }
        .alert("Algo ha fallado", isPresented: Binding(
            get: { app.errorMessage != nil },
            set: { if !$0 { app.errorMessage = nil } }
        )) {
            Button("Vale", role: .cancel) {}
        } message: {
            Text(app.errorMessage ?? "")
        }
    }
}

extension RootView {
    /// Mientras no haya servidor, lo vuelve a probar cada 15 s para recuperarse sola.
    fileprivate func vigilarServidor() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(15))
            await app.reprobarServidor(recargar: true)
        }
    }
}

/// Franja de aviso antes de entrar (bienvenida y alta): sin servidor no se puede seguir.
struct AvisoSinServidor: View {
    @Environment(AppModel.self) private var app
    @State private var ajustes = false
    @State private var probando = false

    var body: some View {
        if app.sinServidor {
            VStack(spacing: 8) {
                Label("No hay conexión con el servidor", systemImage: "wifi.exclamationmark")
                    .font(.kith(.footnote, .semibold))
                HStack(spacing: 16) {
                    Button(probando ? "Probando…" : "Reintentar") {
                        Task { probando = true; await app.reprobarServidor(recargar: true, forzar: true); probando = false }
                    }
                    .disabled(probando)
                    Button("Servidor") { ajustes = true }
                }
                .font(.kith(.footnote, .bold))
            }
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Theme.accentAlt)
            .sheet(isPresented: $ajustes) {
                NavigationStack { Form { ServidorSection() }.navigationTitle("Servidor") }
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

/// Pestañas sin servidor: ninguna persona ni quedada, solo el aviso con Reintentar y acceso a Yo › Servidor.
struct SinServidorView: View {
    @Environment(AppModel.self) private var app
    @State private var probando = false

    var body: some View {
        VStack(spacing: 20) {
            DosTazas(size: 72)
            VStack(spacing: 8) {
                Text("No hemos podido cargar tu café").font(.kithDisplay(24, .heavy, relativeTo: .title2))
                Text("Comprueba la conexión y prueba otra vez.")
                    .font(.kithTexto(16)).foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)
            Button {
                Task { probando = true; await app.reprobarServidor(recargar: true, forzar: true); probando = false }
            } label: {
                if probando { ProgressView().tint(Theme.onAccent) } else { Text("Probar otra vez") }
            }
            .buttonStyle(.kithPrimary)
            .disabled(probando)
        }
        .padding(.horizontal, Theme.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(Theme.textPrimary)
    }
}

struct MainTabView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var app = app
        TabView(selection: $app.selectedTab) {
            ConServidor { ProposalsView() }
                .tabItem { Label { Text("Hoy") } icon: { Image("KithPropuestas") } }
                .tag(AppModel.Tab.propuestas)
            ConServidor { MeetupsView() }
                .tabItem { Label { Text("Quedadas") } icon: { Image("KithQuedadas") } }
                .tag(AppModel.Tab.quedadas)
            NetworkView() // sin red enseña su copia guardada y el aviso dentro de la lista
                .tabItem { Label { Text("Kith") } icon: { Image("KithRed") } }
                .badge(app.porValorar)
                .tag(AppModel.Tab.red)
            MeView()
                .tabItem { Label { Text("Yo") } icon: { Image("KithYo") } }
                .tag(AppModel.Tab.yo)
        }
        .sensoryFeedback(.selection, trigger: app.selectedTab)
        .task(id: app.recargas) { await app.contarPorValorar() }
        #if DEBUG
        .onAppear {
            switch DebugNav.tab {
            case "quedadas": app.selectedTab = .quedadas
            case "red": app.selectedTab = .red
            case "yo": app.selectedTab = .yo
            default: break
            }
        }
        #endif
    }
}

/// Enseña la pestaña o, si el servidor no responde, el aviso (nunca datos de ejemplo).
private struct ConServidor<Contenido: View>: View {
    @Environment(AppModel.self) private var app
    @ViewBuilder var contenido: () -> Contenido

    var body: some View {
        if app.sinServidor { SinServidorView() } else { contenido() }
    }
}
