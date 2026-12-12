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

    var body: some View {
        @Bindable var app = app
        Group {
            switch app.paso {
            case .bienvenida: WelcomeView()
            case .perfil: ImportedProfileView()
            case .entrevista: InterviewView()
            case .listo: MainTabView()
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(.smooth, value: app.paso)
        .task { await app.arrancar() }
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
    }
}
