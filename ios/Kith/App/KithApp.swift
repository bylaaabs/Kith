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
                .tabItem { Label { Text("Propuestas") } icon: { Image("KithPropuestas") } }
                .tag(AppModel.Tab.propuestas)
            MeetupsView()
                .tabItem { Label { Text("Quedadas") } icon: { Image("KithQuedadas") } }
                .tag(AppModel.Tab.quedadas)
            NetworkView()
                .tabItem { Label { Text("Mi red") } icon: { Image("KithRed") } }
                .tag(AppModel.Tab.red)
            MeView()
                .tabItem { Label { Text("Yo") } icon: { Image("KithYo") } }
                .tag(AppModel.Tab.yo)
        }
    }
}
