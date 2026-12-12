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
    /// Mientras la app esté en demo automático, vuelve a probar el servidor cada 15 s.
    fileprivate func vigilarServidor() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(15))
            await app.reprobarServidor(recargar: true)
        }
    }
}

/// Aviso visible en todas las pestañas mientras la app va con datos de ejemplo por falta de servidor.
struct AvisoSinServidor: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if app.demoAutomatico {
            Label("Sin servidor: lo que ves son datos de ejemplo", systemImage: "wifi.exclamationmark")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Theme.accentAlt)
        }
    }
}

struct MainTabView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var app = app
        TabView(selection: $app.selectedTab) {
            ProposalsView()
                .tabItem { Label("Propuestas", systemImage: "sparkles") }
                .tag(AppModel.Tab.propuestas)
            MeetupsView()
                .tabItem { Label("Quedadas", systemImage: "calendar") }
                .tag(AppModel.Tab.quedadas)
            NetworkView()
                .tabItem { Label("Mi red", systemImage: "person.2") }
                .tag(AppModel.Tab.red)
            MeView()
                .tabItem { Label("Yo", systemImage: "person.crop.circle") }
                .tag(AppModel.Tab.yo)
        }
        .safeAreaInset(edge: .top, spacing: 0) { AvisoSinServidor() }
    }
}
