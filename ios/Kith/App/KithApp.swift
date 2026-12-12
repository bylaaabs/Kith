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
                .tint(Theme.tintaSobreAzul)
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
        // Flota abajo: no empuja el contenido (la isla y el sobre de la bienvenida no se mueven ni un punto).
        .overlay(alignment: .bottom) {
            if app.paso != .listo {
                AvisoSinServidor()
                    .padding(.horizontal, Theme.margin)
                    .padding(.bottom, 12)
            }
        }
        // Siempre azul: ningún fotograma negro entre pantallas.
        .background(Theme.azul.ignoresSafeArea())
        .animation(.smooth, value: app.paso)
        .task { await app.arrancar() }
        .task { await vigilarServidor() }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { Task { await app.reprobarServidor(recargar: true) } }
        }
        .alert("Vaya, no ha salido", isPresented: Binding(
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

/// Aviso antes de entrar (bienvenida y alta): sin servidor no se puede seguir. Cápsula de cristal que flota abajo.
struct AvisoSinServidor: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reducir
    @State private var ajustes = false
    @State private var probando = false

    var body: some View {
        ZStack {
            if app.sinServidor {
                capsula
                    .transition(reducir ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.kith(Theme.Movimiento.entrar, reducir: reducir), value: app.sinServidor)
        .sensoryFeedback(Haptics.aviso, trigger: app.sinServidor) { _, sin in sin }
        .sheet(isPresented: $ajustes) {
            NavigationStack {
                Form { ServidorSection() }
                    .scrollContentBackground(.hidden)
                    .navigationTitle("Servidor")
            }
            .tint(Theme.tintaSobreAzul)
            .presentationDetents([.medium, .large])
            .presentationBackground { FondoKith(fondo: .datos) }
        }
    }

    private var capsula: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                etiqueta
                Spacer(minLength: 0)
                botones
            }
            VStack(spacing: 8) {
                etiqueta
                botones
            }
        }
        .font(.kith(.footnote, .bold))
        .foregroundStyle(Theme.sobreAzul)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(minHeight: Theme.minTouch)
        .kithGlass(in: Capsule(), tinte: Theme.veloNoche)
    }

    private var etiqueta: some View {
        Label("Sin conexión con Kith", systemImage: "wifi.exclamationmark")
    }

    private var botones: some View {
        HStack(spacing: 16) {
            Button(probando ? "Probando…" : "Reintentar") {
                Task { probando = true; await app.reprobarServidor(recargar: true, forzar: true); probando = false }
            }
            .disabled(probando)
            .underline()
            Button("Servidor") { ajustes = true }
                .underline()
        }
        .buttonStyle(.plain)
        .frame(minHeight: Theme.minTouch)
    }
}

/// Pestañas sin servidor: ninguna persona ni quedada, solo el aviso con Reintentar y acceso a Yo › Servidor.
struct SinServidorView: View {
    @Environment(AppModel.self) private var app
    @State private var probando = false

    var body: some View {
        VStack(spacing: 22) {
            DosTazas(size: 72)
            VStack(spacing: 10) {
                Text("No llegamos a tu café")
                    .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                    .foregroundStyle(Theme.sobreAzul)
                Text("Mira la conexión y lo probamos otra vez.")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.sobreAzulSuave)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            Button {
                Task {
                    probando = true
                    // Si vuelve, esta vista se va enseguida: la vibración va imperativa.
                    if await app.reprobarServidor(recargar: true, forzar: true) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.6)
                    }
                    probando = false
                }
            } label: {
                if probando { ProgressView().tint(Theme.noche) } else { Text("Probar otra vez") }
            }
            .buttonStyle(.kithPrimary)
            .disabled(probando)
            .padding(.top, 6)
        }
        .padding(.horizontal, Theme.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .entradaKith()
        .kithFondo(.faro)
    }
}

/// Barra de pestañas. En iOS 26: una barra de cristal para todo (Hoy · Quedadas · Kith) y una burbuja aparte
/// para la persona (Yo); al bajar se encoge y el accesorio "Tu café" se mete en línea. En iOS 17-18, la barra de siempre.
struct MainTabView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        pestañas
            .tint(Theme.tintaSobreAzul)
            .sensoryFeedback(Haptics.pestaña, trigger: app.selectedTab)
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

    @ViewBuilder private var pestañas: some View {
        @Bindable var app = app
        if #available(iOS 18.0, *) {
            TabView(selection: $app.selectedTab) {
                Tab("Hoy", image: "KithPropuestas", value: AppModel.Tab.propuestas) {
                    ConServidor { ProposalsView() }
                }
                Tab("Quedadas", image: "KithQuedadas", value: AppModel.Tab.quedadas) {
                    ConServidor { MeetupsView() }
                }
                Tab("Kith", image: "KithRed", value: AppModel.Tab.red) {
                    ConServidor { NetworkView() }
                }
                // iOS 26: el rol .search es la forma pública de llevar una pestaña a su propia burbuja a la derecha
                // (la barra de la persona). No lleva `.searchable`: es Yo, no una búsqueda.
                Tab(value: AppModel.Tab.yo, role: .search) {
                    MeView()
                } label: {
                    Label("Yo", image: "KithYo")
                }
            }
            .modifier(BarraKith26())
        } else {
            TabView(selection: $app.selectedTab) {
                ConServidor { ProposalsView() }
                    .tabItem { Label { Text("Hoy") } icon: { Image("KithPropuestas") } }
                    .tag(AppModel.Tab.propuestas)
                ConServidor { MeetupsView() }
                    .tabItem { Label { Text("Quedadas") } icon: { Image("KithQuedadas") } }
                    .tag(AppModel.Tab.quedadas)
                ConServidor { NetworkView() }
                    .tabItem { Label { Text("Kith") } icon: { Image("KithRed") } }
                    .tag(AppModel.Tab.red)
                MeView()
                    .tabItem { Label { Text("Yo") } icon: { Image("KithYo") } }
                    .tag(AppModel.Tab.yo)
            }
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarBackground(Theme.azul700.opacity(0.85), for: .tabBar)
        }
    }
}

/// iOS 26: la barra se encoge al bajar y se expande al subir; encima, el accesorio que lleva a tu café.
private struct BarraKith26: ViewModifier {
    @Environment(AppModel.self) private var app

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content
                .tabBarMinimizeBehavior(.onScrollDown)
                // En Hoy sobra: ya estás en tu café.
                .tabViewBottomAccessory(isEnabled: app.selectedTab != .propuestas) { AccesorioCafe() }
        } else if #available(iOS 26.0, *) {
            content
                .tabBarMinimizeBehavior(.onScrollDown)
                .tabViewBottomAccessory { AccesorioCafe() }
        } else {
            content
        }
    }
}

/// La barra que se expande: lleva a Hoy. Texto fijo a propósito (el modelo no guarda el próximo café; nada inventado).
@available(iOS 26.0, *)
private struct AccesorioCafe: View {
    @Environment(AppModel.self) private var app
    @Environment(\.tabViewBottomAccessoryPlacement) private var lugar

    private var enHoy: Bool { app.selectedTab == .propuestas }

    var body: some View {
        Button {
            app.selectedTab = .propuestas
        } label: {
            HStack(spacing: 10) {
                KithArtwork(mark: .symbol).fill(Theme.sobreAzul).frame(width: 18, height: 18)
                if lugar == .inline {
                    Text("Tu café").font(.kith(.subheadline, .semibold))
                } else if enHoy {
                    Text("Esta semana · Kith").font(.kith(.subheadline, .semibold))
                    Spacer(minLength: 4)
                } else {
                    Text("Tu café de esta semana").font(.kith(.subheadline, .semibold))
                    Spacer(minLength: 4)
                    Text("Ver").font(.kith(.subheadline, .bold))
                }
            }
            .lineLimit(1)
            .padding(.horizontal, 16)
            .foregroundStyle(Theme.sobreAzul)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tu café de esta semana")
        .accessibilityHint("Abre Hoy")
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
