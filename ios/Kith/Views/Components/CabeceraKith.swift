import SwiftUI

/// Barra de navegación de Kith: logo blanco a la izquierda y un botón redondo a la derecha, en la navigation bar del sistema.
/// Sin fondo sólido: debajo va un degradado azul que se funde, como antes, y el contenido pasa por debajo al hacer scroll.
/// Se aplica dentro del NavigationStack, a la vista raíz de cada pestaña, con `.barraKith()`.
struct BarraKith: ViewModifier {
    @Environment(AppModel.self) private var app
    var alMantener: (() -> Void)?
    /// En Yo, el botón de la derecha abre Ajustes; en el resto, lleva a Yo.
    var ajustes: (() -> Void)?
    /// Cuenta los toques que abren Ajustes (mantener el logo o el engranaje) para la háptica.
    @State private var abreAjustes = 0

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                LinearGradient(stops: [.init(color: Theme.azul, location: 0), .init(color: Theme.azul.opacity(0.85), location: 0.55),
                                       .init(color: Theme.azul.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 110)
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .modifier(SinBordeDeScroll())
            .toolbar {
                if #available(iOS 26, *) {
                    ToolbarItem(placement: .topBarLeading) { logo }.sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) { boton }.sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .topBarLeading) { logo }
                    ToolbarItem(placement: .topBarTrailing) { boton }
                }
            }
    }

    private var logo: some View {
        KithWordmark(tinta: .white, alto: 26)
            .contentShape(.rect)
            .onLongPressGesture(minimumDuration: 0.8) {
                guard let alMantener else { return }
                abreAjustes += 1
                alMantener()
            }
            .sensoryFeedback(Haptics.confirmar, trigger: abreAjustes)
            .accessibilityAddTraits(.isHeader)
    }

    /// Círculo de cristal blanco: tu inicial (lleva a Yo) o el engranaje en Yo (abre Ajustes).
    private var boton: some View {
        Button {
            if let ajustes { abreAjustes += 1; ajustes() } else { app.selectedTab = .yo }
        } label: {
            ZStack {
                Circle().fill(Color.white.opacity(0.18))
                Circle().strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
                if ajustes != nil {
                    Image(systemName: "gearshape.fill").font(.system(size: 15, weight: .semibold))
                } else {
                    Text(inicial).font(.kithDisplay(15, .heavy, relativeTo: .headline))
                }
            }
            .foregroundStyle(.white)
            .frame(width: 34, height: 34)
            .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: app.selectedTab)
        .accessibilityLabel(ajustes != nil ? "Ajustes" : "Tu perfil")
    }

    private var inicial: String { String((app.usuario?.nombre ?? "").trimmingCharacters(in: .whitespaces).prefix(1)).uppercased().isEmpty ? "Yo" : String((app.usuario?.nombre ?? "").prefix(1)).uppercased() }
}

/// En iOS 26 el borde de scroll se difumina suave bajo la barra, sin línea dura.
private struct SinBordeDeScroll: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) { content.scrollEdgeEffectStyle(.soft, for: .top) } else { content }
    }
}

extension View {
    func barraKith(alMantener: (() -> Void)? = nil, ajustes: (() -> Void)? = nil) -> some View {
        modifier(BarraKith(alMantener: alMantener, ajustes: ajustes))
    }
}
