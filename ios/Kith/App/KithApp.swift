import SwiftUI

@main
struct KithApp: App {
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

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var app = app
        Group {
            switch app.paso {
            case .bienvenida: WelcomeView()
            case .perfil: ImportedProfileView()
            case .entrevista: InterviewView()
            case .listo: MainTabView().id(app.recargas)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if app.paso != .listo { AvisoSinServidor() }
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(.smooth, value: app.paso)
        .task { await app.arrancar() }
        .task { await vigilarServidor() }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { Task { await app.reprobarServidor(recargar: true) } }
        }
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

/// Franja de aviso antes de entrar (bienvenida, perfil, entrevista): sin servidor no se puede seguir.
struct AvisoSinServidor: View {
    @Environment(AppModel.self) private var app
    @State private var ajustes = false
    @State private var probando = false

    var body: some View {
        if app.sinServidor {
            VStack(spacing: 8) {
                Label("No hay conexión con el servidor", systemImage: "wifi.exclamationmark")
                    .font(.footnote.weight(.semibold))
                HStack(spacing: 16) {
                    Button(probando ? "Probando…" : "Reintentar") {
                        Task { probando = true; await app.reprobarServidor(recargar: true, forzar: true); probando = false }
                    }
                    .disabled(probando)
                    Button("Servidor") { ajustes = true }
                }
                .font(.footnote.weight(.bold))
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
            ContentUnavailableView(
                "No hay conexión con el servidor", systemImage: "wifi.exclamationmark",
                description: Text("Comprueba que el Mac y el iPhone están en la misma wifi y que el servidor está arrancado."))
            Button {
                Task { probando = true; await app.reprobarServidor(recargar: true, forzar: true); probando = false }
            } label: {
                if probando { ProgressView().tint(Theme.onAccent) } else { Text("Reintentar") }
            }
            .buttonStyle(.kithPrimary)
            .disabled(probando)
            Button("Yo › Servidor") { app.selectedTab = .yo }
                .buttonStyle(.kithSecondary)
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
                .tabItem { Label("Propuestas", systemImage: "sparkles") }
                .tag(AppModel.Tab.propuestas)
            ConServidor { MeetupsView() }
                .tabItem { Label("Quedadas", systemImage: "calendar") }
                .tag(AppModel.Tab.quedadas)
            ConServidor { NetworkView() }
                .tabItem { Label("Mi red", systemImage: "person.2") }
                .tag(AppModel.Tab.red)
            MeView()
                .tabItem { Label("Yo", systemImage: "person.crop.circle") }
                .tag(AppModel.Tab.yo)
        }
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
