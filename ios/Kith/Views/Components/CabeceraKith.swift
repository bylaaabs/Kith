import SwiftUI

/// Barra de navegación de Kith: logo blanco a la izquierda y un botón redondo a la derecha, en la navigation bar del sistema.
/// Sin fondo sólido: debajo va un degradado azul que se funde, como antes, y el contenido pasa por debajo al hacer scroll.
/// Se aplica dentro del NavigationStack, a la vista raíz de cada pestaña, con `.barraKith()`.
private struct BarraKith<Acciones: View>: ViewModifier {
    @Environment(AppModel.self) private var app
    var alMantener: (() -> Void)?
    var menuPerfil: (() -> Acciones)?
    /// Botón «…» que hace algo directamente (en Yo abre la hoja de opciones) en vez de un menú.
    var alPulsarOpciones: (() -> Void)? = nil
    /// Botón propio a la derecha en vez del avatar (en Kith, la campana de presentaciones). Uno solo por pestaña.
    var botonPropio: AnyView? = nil
    @State private var abreAjustes = 0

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
            .modifier(SinBordeDeScroll())
            .toolbar {
                if #available(iOS 26, *) {
                    ToolbarItem(placement: .topBarLeading) { logo }.sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) { boton.environment(\.cristalEnBarra, true) }.sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .topBarLeading) { logo }
                    ToolbarItem(placement: .topBarTrailing) { boton }
                }
            }
    }

    private var logo: some View {
        KithWordmark(tinta: .white, alto: 25)
            .environment(\.marcaDePestana, true)
            .frame(minHeight: Theme.minTouch)
            .contentShape(.rect)
            .onLongPressGesture(minimumDuration: 0.8) {
                guard let alMantener else { return }
                abreAjustes += 1
                alMantener()
            }
            .sensoryFeedback(Haptics.confirmar, trigger: abreAjustes)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var boton: some View {
        if let botonPropio {
            botonPropio
        } else if let menuPerfil {
            Menu {
                menuPerfil()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .kithCristal(in: Circle())
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .contentShape(.rect)
            }
            .menuOrder(.fixed)
            .accessibilityLabel("Opciones del perfil")
            .accessibilityIdentifier("perfil.menu")
        } else if let alPulsarOpciones {
            Button(action: alPulsarOpciones) {
                Image(systemName: "ellipsis").font(.system(size: 17, weight: .bold))
            }
            .buttonStyle(BotonRedondoKith(tamano: 40))
            .accessibilityLabel("Opciones del perfil")
            .accessibilityIdentifier("perfil.menu")
        } else {
            Button { app.selectedTab = .yo } label: {
                // Anillo de cristal alrededor de la foto, como el resto de botones redondos de la barra.
                PersonAvatar(nombre: nombre, fotoUrl: app.usuario?.fotoUrl, size: 32)
                    .padding(4)
                    .kithCristal(in: Circle())
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .contentShape(.rect)
            }
            .buttonStyle(.softPlain)
            .accessibilityLabel("Tu perfil")
        }
    }

    private var nombre: String {
        let nombre = app.usuario?.nombre.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return nombre.isEmpty ? "Yo" : nombre
    }
}

/// En iOS 26 el borde de scroll se difumina suave bajo la barra, sin línea dura.
private struct SinBordeDeScroll: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) { content.scrollEdgeEffectStyle(.soft, for: .top) } else { content }
    }
}

extension View {
    func barraKith() -> some View {
        modifier(BarraKith<EmptyView>(alMantener: nil, menuPerfil: nil))
    }

    func barraKith<Acciones: View>(alMantener: (() -> Void)? = nil,
                                   @ViewBuilder menuPerfil: @escaping () -> Acciones) -> some View {
        modifier(BarraKith(alMantener: alMantener, menuPerfil: menuPerfil))
    }

    /// Con un botón «…» a la derecha que llama a `opciones` (sin menú desplegable).
    func barraKith(alMantener: (() -> Void)? = nil, opciones: @escaping () -> Void) -> some View {
        modifier(BarraKith<EmptyView>(alMantener: alMantener, menuPerfil: nil, alPulsarOpciones: opciones))
    }

    /// Con un botón propio a la derecha (p. ej. la campana de Kith) en lugar del avatar.
    func barraKith<Boton: View>(@ViewBuilder boton: () -> Boton) -> some View {
        modifier(BarraKith<EmptyView>(alMantener: nil, menuPerfil: nil, botonPropio: AnyView(boton())))
    }
}
