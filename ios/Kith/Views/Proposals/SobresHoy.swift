import SwiftUI

/// La decisión es explícita. Los gestos solo abren, cambian o cierran la carta.
@MainActor @Observable
final class SobresControl {
    private(set) var fase: FaseSobres = .cerrados
    private(set) var solapa: CartaKith.Fase = .sellada
    private(set) var cartaSube = false
    private(set) var animando = false
    private(set) var guardando = false
    private(set) var volando = false
    var reducirMovimiento = false
    var marcoAbierto: CGRect = .zero
    @ObservationIgnored private var transicion: Task<Void, Never>?

    var hayAbierto: Bool { fase != .cerrados }

    func toca(_ id: String) {
        ir(a: fase.reducir(.toca(id)).abiertoId)
    }

    func abrir(_ id: String) {
        guard fase.abiertoId != id else { return }
        ir(a: id)
    }

    private func ir(a destino: String?) {
        guard !animando else { return }
        animando = true
        transicion = Task {
            defer { if !Task.isCancelled { animando = false } }
            let cambio = hayAbierto && destino != nil
            if hayAbierto {
                await cerrar()
                guard !Task.isCancelled else { return }
            }
            guard let destino else {
                withAnimation(reducirMovimiento ? nil : .snappy(duration: 0.32)) { fase = .cerrados }
                return
            }
            withAnimation(reducirMovimiento ? nil : .snappy(duration: 0.3)) { fase = .abierto(destino) }
            if !cambio && !reducirMovimiento { try? await Task.sleep(for: .milliseconds(130)) }
            guard !Task.isCancelled else { return }
            await desplegar()
        }
    }

    private func desplegar() async {
        if reducirMovimiento {
            solapa = .abierta
            cartaSube = true
        } else {
            withAnimation(.easeIn(duration: 0.1)) { solapa = .vertical }
            try? await Task.sleep(for: .milliseconds(100))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.13)) { solapa = .abierta }
            // La carta ya está dentro antes de subir. Cambiar solapa y escala en
            // transacciones distintas evita animar la opacidad junto con el papel.
            try? await Task.sleep(for: .milliseconds(50))
            guard !Task.isCancelled else { return }
            withAnimation(.spring(duration: 0.36, bounce: 0.08)) { cartaSube = true }
            try? await Task.sleep(for: .milliseconds(290))
        }
        if !Task.isCancelled { AccessibilityNotification.Announcement("Carta abierta").post() }
    }

    private func cerrar() async {
        if reducirMovimiento {
            cartaSube = false
            solapa = .sellada
            return
        }
        let duracion = guardando ? 420 : 150
        withAnimation(.easeInOut(duration: Double(duracion) / 1000)) { cartaSube = false }
        try? await Task.sleep(for: .milliseconds(duracion))
        guard !Task.isCancelled else { return }
        withAnimation(.easeIn(duration: 0.1)) { solapa = .vertical }
        try? await Task.sleep(for: .milliseconds(100))
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.12)) { solapa = .sellada }
        if guardando { try? await Task.sleep(for: .milliseconds(145)) }
    }

    /// Mantiene la fila inmóvil hasta que llegue la respuesta del servidor.
    func guardar() async {
        animando = true
        guardando = true
        await cerrar()
    }

    func reabrir(_ id: String) {
        guardando = false
        guard fase.abiertoId == id else { animando = false; return }
        transicion = Task {
            await desplegar()
            if !Task.isCancelled { animando = false }
        }
    }

    func volar() async {
        guard !marcoAbierto.isEmpty else { return }
        await VueloIslaPresentador.shared.enviarSobre(desde: marcoAbierto) {
            self.volando = true
        }
    }

    func recarga(_ ids: [String]) {
        guard fase.reducir(.recarga(ids)) == .cerrados, hayAbierto else { return }
        transicion?.cancel()
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            fase = .cerrados
            solapa = .sellada
            cartaSube = false
            animando = false
            guardando = false
            volando = false
            marcoAbierto = .zero
        }
    }
}

struct SobresHoy<Carta: View>: View {
    let baraja: [Propuesta]
    let control: SobresControl
    let ocupado: Bool
    @ViewBuilder let carta: (Propuesta) -> Carta

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @GestureState private var arrastre: CGFloat = 0
    @Namespace private var posiciones

    private var abierto: String? { control.fase.abiertoId }
    private var solicitud: String? { baraja.first { $0.teLoPide == true }?.id }
    private var bloqueado: Bool { ocupado || control.animando }

    var body: some View {
        VStack(spacing: 8) {
            if let abierto, let indice = baraja.firstIndex(where: { $0.id == abierto }) {
                cabecera(indice, id: abierto)
            } else {
                Text(SobresMedidas.linea(sobres: baraja.count))
                    .font(.kithTexto(16, .semibold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.margin)
                    .foregroundStyle(.white)
            }
            GeometryReader { geo in tablero(geo) }
        }
        .onChange(of: reducirMovimiento, initial: true) { _, r in control.reducirMovimiento = r }
        .onChange(of: solicitud, initial: true) { _, id in
            guard let id, !bloqueado, abierto == nil else { return }
            control.abrir(id)
            AccessibilityNotification.Announcement("Te han pedido un café").post()
        }
        .sensoryFeedback(Haptics.elegir, trigger: abierto)
        .sensoryFeedback(Haptics.sello, trigger: control.solapa) { _, fase in fase == .sellada }
    }

    private func cabecera(_ i: Int, id: String) -> some View {
        HStack(spacing: 4) {
            Button { if !bloqueado { control.toca(id) } } label: {
                Image(systemName: "chevron.down")
                    .frame(width: 44, height: 44)
                    .kithCristal(in: Circle())
            }
            .accessibilityLabel("Cerrar carta")
            Spacer()
            Text("Sobre \(i + 1) de \(baraja.count)")
                .font(.kithTexto(16, .semibold))
                .contentTransition(.numericText())
            if baraja.count > 1 {
                flecha(i, paso: -1)
                flecha(i, paso: 1)
            }
        }
        .buttonStyle(.softPlain)
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.margin)
        .disabled(bloqueado)
    }

    private func flecha(_ indice: Int, paso: Int) -> some View {
        Button { cambiar(indice, paso: paso) } label: {
            Image(systemName: paso > 0 ? "chevron.right" : "chevron.left")
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .accessibilityLabel(paso > 0 ? "Sobre siguiente" : "Sobre anterior")
        .disabled(!baraja.indices.contains(indice + paso))
    }

    private func cambiar(_ indice: Int, paso: Int) {
        guard !bloqueado, baraja.indices.contains(indice + paso) else { return }
        control.abrir(baraja[indice + paso].id)
    }

    private func deslizar(_ i: Int) -> some Gesture {
        DragGesture(minimumDistance: 16)
            .updating($arrastre) { valor, x, _ in
                let d = valor.translation
                guard !bloqueado, !reducirMovimiento, abs(d.width) > abs(d.height) * 1.5 else { return }
                let puede = baraja.indices.contains(i + (d.width < 0 ? 1 : -1))
                x = min(72, max(-72, d.width * (puede ? 0.55 : 0.12)))
            }
            .onEnded { v in
                let paso = SobresMedidas.pasoHorizontal(v.translation, previsto: v.predictedEndTranslation.width)
                if paso != 0 { cambiar(i, paso: paso) }
            }
    }

    private func tablero(_ geo: GeometryProxy) -> some View {
        let medida = geo.size
        let n = baraja.count
        let columnas = n > 3 ? 2 : 1
        let filas = max(1, (n + columnas - 1) / columnas)
        let base = max(108, min(medida.width * (columnas == 1 ? 0.62 : 0.41),
                               (medida.height / CGFloat(filas) - 16) / 0.645))
        let anchoFila = min(SobresMedidas.anchoFila, max(44, (medida.width - 32) / CGFloat(max(n, 1)) - 8))
        let altoFila = anchoFila * 1.18 + 4
        let altoCarta = max(1, medida.height - altoFila - 10)
        return ZStack(alignment: .top) {
            if let abierto, let i = baraja.firstIndex(where: { $0.id == abierto }) {
                let x = control.marcoAbierto.midX - geo.frame(in: .global).minX
                let centro = control.marcoAbierto.isEmpty ? medida.width / 2 : x
                let ancla = UnitPoint(x: centro / max(1, medida.width), y: 1)
                let fuera = control.cartaSube
                carta(baraja[i])
                    .id(abierto)
                    .padding(.horizontal, Theme.margin)
                    .frame(width: medida.width, height: altoCarta)
                    .allowsHitTesting(!bloqueado)
                    .accessibilityHidden(!fuera || bloqueado)
                    .offset(x: arrastre)
                    .animation(.snappy(duration: 0.2), value: arrastre == 0)
                    .scaleEffect(fuera || reducirMovimiento ? 1 : anchoFila * 0.78 / max(1, medida.width), anchor: ancla)
                    .offset(y: fuera || reducirMovimiento ? 0 : altoFila * 0.81)
                    .opacity(fuera || (!reducirMovimiento && control.solapa == .abierta) ? 1 : 0)
                    .animation(nil, value: control.solapa)
                    .simultaneousGesture(deslizar(i))
                    .transition(.identity)
            }

            if control.hayAbierto {
                ScrollViewReader { reader in
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(Array(baraja.enumerated()), id: \.element.id) { i, p in
                                sobre(p, indice: i, ancho: anchoFila)
                                    .id(p.id)
                            }
                        }
                        .frame(minWidth: medida.width, minHeight: altoFila)
                    }
                    .scrollIndicators(.hidden)
                    .scrollDisabled(bloqueado)
                    .scrollClipDisabled()
                    .scrollBounceBehavior(.basedOnSize)
                    .frame(height: altoFila)
                    .offset(y: medida.height - altoFila)
                    .onChange(of: abierto, initial: true) { _, id in
                        if let id { reader.scrollTo(id, anchor: .center) }
                    }
                }
                .transition(.identity)
            } else {
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(base), spacing: 16), count: columnas), spacing: 16) {
                        ForEach(Array(baraja.enumerated()), id: \.element.id) { i, p in
                            sobre(p, indice: i, ancho: base)
                        }
                    }
                    .frame(minHeight: medida.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                .transition(.identity)
            }
        }
        .frame(width: medida.width, height: medida.height, alignment: .top)
    }

    private func sobre(_ p: Propuesta, indice i: Int, ancho: CGFloat) -> some View {
        let seleccionado = abierto == p.id
        return Button {
            guard !bloqueado else { return }
            control.toca(p.id)
        } label: {
            CartaKith(ancho: 210, fase: seleccionado ? control.solapa : .sellada)
                .scaleEffect(seleccionado && control.volando ? 0 : ancho / 210)
                .frame(width: ancho, height: ancho * 0.645)
                .background {
                    if seleccionado {
                        Color.clear.onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                            control.marcoAbierto = $0
                        }
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if p.teLoPide == true && !seleccionado {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 26, height: 26)
                            .background(Theme.azul700, in: Circle())
                    }
                }
                .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
                .contentShape(.rect)
        }
        .buttonStyle(SoftPressStyle(base: LabelButtonStyle()))
        .matchedGeometryEffect(id: p.id, in: posiciones)
        .disabled(bloqueado)
        .accessibilityLabel("Sobre \(i + 1) de \(baraja.count)" + (p.teLoPide == true ? ", te ha pedido un café" : ""))
        .accessibilityValue(seleccionado ? "Abierto" : "Cerrado")
        .accessibilityHint(seleccionado ? "Toca para cerrarlo" : "Toca para abrirlo")
    }
}
