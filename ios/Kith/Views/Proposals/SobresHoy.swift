import SwiftUI

/// Coreografía de los sobres de Home: qué está abierto y en qué momento de la animación va.
/// La regla de qué sobre está abierto vive en `FaseSobres`; aquí solo se reparten los tiempos.
@MainActor @Observable
final class SobresControl {
    private(set) var fase: FaseSobres = .cerrados
    /// Solapa del sobre abierto: 0 cerrada y sellada, 1 abierta.
    private(set) var abre: Double = 0
    /// Carta que se está enseñando (puede ir un paso por detrás de `fase` al cambiar).
    private(set) var cartaId: String?
    private(set) var cartaSube = false
    private(set) var animando = false
    /// "Quiero conocerte" en curso: la carta vuelve al sobre con la curva lenta.
    private(set) var guardando = false
    var reducirMovimiento = false
    /// Dónde está en pantalla el sobre abierto: de ahí sale el vuelo a la isla al decir que sí.
    var marcoAbierto: CGRect = .zero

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

    /// "Quiero conocerte": la carta vuelve despacio al sobre, la solapa se cierra y vuelve el sello.
    /// El sobre queda en su sitio; el vuelo a la isla lo lanza Home cuando el servidor confirma.
    func guardar() async {
        guard fase.abiertoId != nil else { return }
        animando = true
        guardando = true
        defer { animando = false; guardando = false }
        if reducirMovimiento {
            withAnimation(.easeOut(duration: 0.2)) { cartaSube = false; abre = 0 }
            try? await Task.sleep(for: .milliseconds(200))
            return
        }
        cartaSube = false // la curva lenta la pone la vista (`curvaCarta`)
        try? await Task.sleep(for: .milliseconds(700))
        withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.6)) { abre = 0 }
        try? await Task.sleep(for: .milliseconds(550))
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
            cartaSube = false // curva en la vista
            try? await Task.sleep(for: .milliseconds(280))
            withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.3)) { abre = 0 }
            try? await Task.sleep(for: .milliseconds(250))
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
            sinAnimar { abre = 1 }
            withAnimation(.easeOut(duration: 0.15)) { cartaSube = true }
        } else {
            withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.5)) { abre = 1 }
            withAnimation(.spring(duration: 0.6, bounce: 0.12).delay(0.25)) { cartaSube = true }
        }
        AccessibilityNotification.Announcement("Carta abierta").post()
        try? await Task.sleep(for: .milliseconds(reducirMovimiento ? 150 : 600))
    }
}

/// Los sobres de la semana: cerrados en columna; al tocar uno, su carta sale de él hacia arriba y los sobres
/// bajan a una fila, todos del mismo tamaño, con sitio para la solapa abierta (nada queda debajo de los botones).
struct SobresHoy<Carta: View>: View {
    let baraja: [Propuesta]
    let control: SobresControl
    @ViewBuilder let carta: (Propuesta) -> Carta

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    private var abierto: String? { control.fase.abiertoId }
    private var alturaFila: CGFloat { SobresMedidas.altoFila }
    /// El primer sobre con solicitud pendiente (la otra persona ya ha dicho que sí).
    private var solicitud: String? { baraja.first { $0.teLoPide == true && $0.estado == .pendiente }?.id }
    /// Lo que mide la carta abierta sin limitarla, para escalarla si no cabe.
    @State private var altoNaturalCarta: CGFloat = 0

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
        // Solicitud: si alguien de tus sobres te ha pedido un café, su sobre se abre solo y la carta lo dice.
        .onChange(of: solicitud, initial: true) { _, id in
            guard let id, control.fase.abiertoId != id else { return }
            control.abrir(id)
            AccessibilityNotification.Announcement("Te han pedido un café").post()
        }
        .sensoryFeedback(.success, trigger: solicitud) { _, nuevo in nuevo != nil }
    }

    private func tablero(_ medida: CGSize) -> some View {
        let base = SobresMedidas.anchoCerrado(pantalla: medida.width, altoLibre: medida.height)
        // 12 pt de aire por arriba: si la carta no cabe, se escala para no subirse a lo de encima (la tarjeta del evento).
        let altoCarta = max(0, medida.height - alturaFila - 16 - 12)
        let ajusteCarta = altoNaturalCarta > altoCarta && altoNaturalCarta > 0 ? max(0.6, altoCarta / altoNaturalCarta) : 1
        let layout = control.hayAbierto
            ? AnyLayout(HStackLayout(alignment: .bottom, spacing: SobresMedidas.huecoFila))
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
                let i = baraja.firstIndex(where: { $0.id == id }) ?? 0
                // La carta sale del sobre abierto y vuelve a él: crece y encoge con el ancla en ese sobre.
                let ancla = UnitPoint(x: SobresMedidas.centroFila(indice: i, total: baraja.count, pantalla: medida.width) / max(1, medida.width), y: 1)
                let fuera = control.cartaSube || reducirMovimiento
                carta(p)
                    .id(p.id)
                    .padding(.horizontal, Theme.margin)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { altoNaturalCarta = $0 }
                    .scaleEffect(ajusteCarta, anchor: .bottom)
                    .frame(height: altoCarta, alignment: .bottom)
                    .scaleEffect(fuera ? 1 : 0.18, anchor: ancla)
                    .offset(y: fuera ? 0 : alturaFila * 0.45)
                    // Atado al estado: sale con muelle y vuelve al sobre despacio, venga de donde venga el cambio.
                    .animation(curvaCarta, value: control.cartaSube)
                    // Sin fundidos (carta opaca): se ve mientras la solapa está abierta y aparece o se va de golpe,
                    // ya diminuta dentro del sobre. Solo se funde si se reduce el movimiento.
                    .opacity(control.cartaSube || (!reducirMovimiento && control.abre >= 0.5) ? 1 : 0)
                    .animation(reducirMovimiento ? .easeOut(duration: 0.2) : nil, value: control.abre >= 0.5)
            }
        }
        .frame(width: medida.width, height: medida.height)
    }

    private var curvaCarta: Animation {
        if reducirMovimiento { return .easeOut(duration: 0.2) }
        if control.cartaSube { return .spring(duration: 0.6, bounce: 0.12) }
        // Al aceptar vuelve despacio para que se vea; al cerrar o cambiar de sobre, rápida.
        return control.guardando ? .timingCurve(0.5, 0, 0.3, 1, duration: 0.8) : .easeIn(duration: 0.3)
    }

    private func sobre(_ p: Propuesta, indice i: Int, base: CGFloat) -> some View {
        let esAbierto = abierto == p.id
        let ancho = control.hayAbierto ? SobresMedidas.anchoFila : base
        let alto = ancho * SobresMedidas.proporcion
        let espera = p.estado == .aceptada
        return Button { control.toca(p.id) } label: {
            CartaKith(ancho: base, fase: esAbierto && control.abre >= 0.5 ? .abierta : .sellada)
                .scaleEffect(ancho / base, anchor: .topLeading)
                .frame(width: ancho, height: alto, alignment: .topLeading)
                .background {
                    if esAbierto {
                        Color.clear.onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { control.marcoAbierto = $0 }
                    }
                }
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
