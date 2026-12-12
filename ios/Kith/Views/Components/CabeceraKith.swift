import SwiftUI

/// Barra de navegación de Kith: el logo blanco va en la propia navigation bar, a la izquierda (ToolbarItem .topBarLeading).
/// Es la barra del sistema: se queda arriba al hacer scroll y, en iOS 26, el contenido se difumina bajo ella (scroll edge effect).
/// Se aplica dentro del NavigationStack, a la vista raíz de cada pestaña, con `.barraKith()`.
struct BarraKith: ViewModifier {
    var alMantener: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                if #available(iOS 26, *) {
                    ToolbarItem(placement: .topBarLeading) { logo }.sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .topBarLeading) { logo }
                }
            }
    }

    private var logo: some View {
        KithWordmark(tinta: .white, alto: 26)
            .contentShape(.rect)
            .onLongPressGesture(minimumDuration: 0.8) { alMantener?() }
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    func barraKith(alMantener: (() -> Void)? = nil) -> some View { modifier(BarraKith(alMantener: alMantener)) }
}
