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
        ZStack {
            #if DEBUG
            if let p = app.pantallaDebug, p.hasPrefix("presentaciones-") {
                PresentacionesCaptura(caso: String(p.dropFirst("presentaciones-".count)))
            } else if app.pantallaDebug == "datos-finales" {
                DatosFinalesView { _, _ in }
            } else {
                pasos
            }
            #else
            pasos
            #endif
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

    @ViewBuilder private var pasos: some View {
        switch app.paso {
        case .bienvenida: WelcomeView()
        case .perfil: ImportedProfileView()
        case .entrevista: InterviewView()
        case .listo: MainTabView()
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
