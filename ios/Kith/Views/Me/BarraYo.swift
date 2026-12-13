import SwiftUI

/// La barra de Kith en Yo: igual que `barraKith` (logo y degradado), pero el botón «…» abre la hoja de opciones
/// en vez de un menú desplegable. Mantener pulsado el logo abre Ajustes.
private struct BarraYo: ViewModifier {
    let alMantener: () -> Void
    let abrirOpciones: () -> Void
    @State private var mantenido = 0
    @State private var abierto = 0

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                LinearGradient(stops: [.init(color: Theme.azul700, location: 0), .init(color: Theme.azul700.opacity(0.82), location: 0.55),
                                       .init(color: Theme.azul700.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 110)
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .environment(\.marcaDePestana, true)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .modifier(BordeSuave())
            .toolbar {
                if #available(iOS 26, *) {
                    ToolbarItem(placement: .topBarLeading) { logo }.sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) { boton }.sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .topBarLeading) { logo }
                    ToolbarItem(placement: .topBarTrailing) { boton }
                }
            }
            .sensoryFeedback(Haptics.confirmar, trigger: mantenido)
            .sensoryFeedback(Haptics.pulsar, trigger: abierto)
    }

    private var logo: some View {
        KithWordmark(tinta: .white, alto: 25)
            .environment(\.marcaDePestana, true)
            .frame(minHeight: Theme.minTouch)
            .contentShape(.rect)
            .onLongPressGesture(minimumDuration: 0.8) {
                mantenido += 1
                alMantener()
            }
            .accessibilityAddTraits(.isHeader)
    }

    private var boton: some View {
        Button {
            abierto += 1
            abrirOpciones()
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .cristalInteractivo(in: Circle())
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .contentShape(.rect)
        }
        .buttonStyle(.softPlain)
        .accessibilityLabel("Opciones del perfil")
        .accessibilityIdentifier("perfil.menu")
    }
}

private struct BordeSuave: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) { content.scrollEdgeEffectStyle(.soft, for: .top) } else { content }
    }
}

extension View {
    func barraYo(alMantener: @escaping () -> Void, abrirOpciones: @escaping () -> Void) -> some View {
        modifier(BarraYo(alMantener: alMantener, abrirOpciones: abrirOpciones))
    }
}
