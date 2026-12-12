import SwiftUI

/// Logo de Kith blanco, arriba a la izquierda y fijo: no se mueve al hacer scroll.
/// Se pone en la raíz de cada pestaña con `.cabeceraKith()`.
struct CabeceraKith: ViewModifier {
    var alMantener: (() -> Void)?

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                KithWordmark(tinta: .white, alto: 28)
                    .contentShape(.rect)
                    .onLongPressGesture(minimumDuration: 0.8) { alMantener?() }
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 4).padding(.bottom, 8)
            .background {
                // Velo azul que se funde: el contenido pasa por debajo sin chocar con el logo.
                LinearGradient(colors: [Theme.azul, Theme.azul.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    func cabeceraKith(alMantener: (() -> Void)? = nil) -> some View { modifier(CabeceraKith(alMantener: alMantener)) }
}
