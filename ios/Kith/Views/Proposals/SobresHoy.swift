import SwiftUI

/// Coreografía de los sobres de Home: qué está abierto y en qué momento de la animación va.
/// La regla de qué sobre está abierto vive en `FaseSobres`; aquí solo se reparten los tiempos.
@MainActor @Observable
final class SobresControl {
    private(set) var fase: FaseSobres = .cerrados
    /// Solapa del sobre abierto: 0 cerrada, 0,5 abierta.
    private(set) var abre: Double = 0
    /// Carta que se está enseñando (puede ir un paso por detrás de `fase` al cambiar).
    private(set) var cartaId: String?
    private(set) var cartaSube = false
    private(set) var animando = false
    var reducirMovimiento = false

    var hayAbierto: Bool { fase != .cerrados }

    func toca(_ id: String) {
        guard !animando else { return }
        let previo = fase.abiertoId
        let destino = fase.reducir(.toca(id)).abiertoId
        Task { await ir(de: previo, a: destino) }
    }

    /// Abre `id` desde cerrados o desde otro abierto (aceptar pasa al siguiente así).
    func abrir(_ id: String) {
        guard fase.abiertoId != id else { return }
        let previo = fase.abiertoId
        Task { await ir(de: previo, a: id) }
    }

    /// La carta ya se ha ido (aceptada o pasada): se limpia sin animar y, si hay otra, se abre.
    func relevo(a siguiente: String?) {
        sinAnimar { cartaSube = false; abre = 0; cartaId = nil }
        guard let siguiente else {
            sinAnimar { fase = .cerrados }
            return
        }
        Task { await ir(de: nil, a: siguiente, layoutAbierto: true) }
    }

    func sale(_ id: String) { aplicar(fase.reducir(.sale(id))) }
    func recarga(_ ids: [String]) { aplicar(fase.reducir(.recarga(ids))) }

    private func aplicar(_ nueva: FaseSobres) {
        guard nueva != fase else { return }
        if nueva == .cerrados, !animando {
            sinAnimar { fase = .cerrados; cartaId = nil; cartaSube = false; abre = 0 }
        } else {
            fase = nueva
        }
    }

    private func sinAnimar(_ cambio: () -> Void) {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t, cambio)
    }

    private func ir(de previo: String?, a destino: String?, layoutAbierto: Bool = false) async {
        animando = true
        defer { animando = false }
        if previo != nil { await cerrarCarta(dejaLayoutAbierto: destino != nil) }
        if let destino { await abrirCarta(destino, layoutYaAbierto: previo != nil || layoutAbierto) }
    }

    private func cerrarCarta(dejaLayoutAbierto: Bool) async {
        if reducirMovimiento {
            withAnimation(.easeOut(duration: 0.15)) { cartaSube = false }
            sinAnimar { abre = 0 }
            try? await Task.sleep(for: .milliseconds(150))
        } else {
            withAnimation(.easeIn(duration: 0.28)) { cartaSube = false }
            withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.3).delay(0.15)) { abre = 0 }
            try? await Task.sleep(for: .milliseconds(450))
        }
        if !dejaLayoutAbierto {
            withAnimation(reducirMovimiento ? nil : .spring(duration: 0.5, bounce: 0.1)) {
                fase = .cerrados
                cartaId = nil
            }
            try? await Task.sleep(for: .milliseconds(reducirMovimiento ? 0 : 300))
        }
    }

    private func abrirCarta(_ id: String, layoutYaAbierto: Bool) async {
        if layoutYaAbierto {
            sinAnimar { fase = .abierto(id); cartaId = id }
        } else {
            withAnimation(reducirMovimiento ? nil : .spring(duration: 0.5, bounce: 0.1)) {
                fase = .abierto(id)
                cartaId = id
            }
            try? await Task.sleep(for: .milliseconds(reducirMovimiento ? 0 : 200))
        }
        if reducirMovimiento {
            sinAnimar { abre = 0.5 }
            withAnimation(.easeOut(duration: 0.15)) { cartaSube = true }
        } else {
            withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.4)) { abre = 0.5 }
            withAnimation(.spring(duration: 0.55, bounce: 0.12).delay(0.18)) { cartaSube = true }
        }
        AccessibilityNotification.Announcement("Carta abierta").post()
        try? await Task.sleep(for: .milliseconds(reducirMovimiento ? 150 : 600))
    }
}

/// Los sobres de la semana: cerrados en columna; al tocar uno, su carta arriba y los sobres en fila abajo.
struct SobresHoy<Carta: View>: View {
    let baraja: [Propuesta]
    let control: SobresControl
    @ViewBuilder let carta: (Propuesta) -> Carta

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    private var abierto: String? { control.fase.abiertoId }
    private var alturaFila: CGFloat { SobresMedidas.anchoAbierto * SobresMedidas.proporcion }

    var body: some View {
        VStack(spacing: 8) {
            if !control.hayAbierto {
                Text(SobresMedidas.linea(sobres: baraja.count))
                    .font(.kithTexto(15, .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .transition(.opacity)
            }
            GeometryReader { geo in tablero(geo.size) }
                .padding(.top, 6)
        }
        .onChange(of: reducirMovimiento, initial: true) { _, r in control.reducirMovimiento = r }
    }

    private func tablero(_ medida: CGSize) -> some View {
        let base = SobresMedidas.anchoCerrado(pantalla: medida.width, altoLibre: medida.height)
        let altoCarta = max(0, medida.height - alturaFila - 12)
        let layout = control.hayAbierto
            ? AnyLayout(HStackLayout(alignment: .bottom, spacing: 16))
            : AnyLayout(VStackLayout(spacing: SobresMedidas.hueco))
        return ZStack(alignment: .top) {
            layout {
                ForEach(Array(baraja.enumerated()), id: \.element.id) { i, p in
                    sobre(p, indice: i, base: base)
                        .transition(.scale(scale: 0.01))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: control.hayAbierto ? .bottom : .center)

            if control.hayAbierto, let id = control.cartaId, let p = baraja.first(where: { $0.id == id }) {
                carta(p)
                    .id(p.id)
                    .padding(.horizontal, Theme.margin)
                    .offset(y: control.cartaSube || reducirMovimiento ? 0 : altoCarta)
                    // Sube desde detrás de la máscara ya opaca; solo se funde si se reduce el movimiento.
                    .opacity(control.cartaSube || !reducirMovimiento ? 1 : 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: altoCarta)
                    // Recorta por abajo (de ahí sube la carta) pero deja salir por arriba el vuelo de "Quiero conocerte".
                    .mask { Rectangle().padding(.top, -1500).padding(.horizontal, -40) }
            }
        }
        .frame(width: medida.width, height: medida.height)
    }

    private func sobre(_ p: Propuesta, indice i: Int, base: CGFloat) -> some View {
        let esAbierto = abierto == p.id
        let ancho = control.hayAbierto ? (esAbierto ? SobresMedidas.anchoAbierto : SobresMedidas.anchoPequeno) : base
        let alto = ancho * SobresMedidas.proporcion
        let espera = p.estado == .aceptada
        return Button { control.toca(p.id) } label: {
            CartaKith(ancho: base, fase: esAbierto && control.abre >= 0.5 ? .abierta : .sellada)
                .scaleEffect(ancho / base, anchor: .topLeading)
                .frame(width: ancho, height: alto, alignment: .topLeading)
                .overlay(alignment: .top) {
                    if espera && ancho > 100 {
                        Text("Esperando su sí")
                            .font(.kithTexto(13, .semibold))
                            .foregroundStyle(Theme.noche)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Theme.hielo, in: .capsule)
                            .padding(.top, 10)
                            .transition(.opacity)
                    }
                }
                .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
                .contentShape(.rect)
        }
        .buttonStyle(.softPlain)
        .accessibilityLabel("Sobre \(i + 1) de \(baraja.count)" + (espera ? ", esperando su sí" : ""))
        .accessibilityValue(esAbierto ? "Abierto" : "Cerrado")
        .accessibilityHint(esAbierto ? "Toca para cerrarlo" : "Toca para abrirlo")
    }
}
