import SwiftUI
import UIKit

extension View {
    /// La carta que vuela a la isla: cada vez que cambia `disparo`, un sobre blanco se pliega, sube hasta la isla
    /// dinámica (o el notch) y la isla se lo traga, se ensancha con `texto` y vuelve a cerrarse.
    /// Pon `disparo += 1` como PRIMERA línea de la acción del botón, antes de la llamada de red: así arranca en menos de 100 ms.
    /// Va en el contenedor de la tarjeta, fuera de un `ScrollView` (que recortaría el vuelo).
    func vueloAIsla(disparo: Int, texto: String = "Enviada", alTerminar: (() -> Void)? = nil) -> some View {
        modifier(VueloAIsla(disparo: disparo, texto: texto, alTerminar: alTerminar))
    }
}

struct VueloAIsla: ViewModifier {
    enum Fase: Equatable { case reposo, plegando, volando, tragando, cerrando }

    let disparo: Int
    let texto: String
    let alTerminar: (() -> Void)?

    @State private var origen: CGRect = .zero
    @State private var fase: Fase = .reposo
    @Environment(\.accessibilityReduceMotion) private var reducir

    // Geometría del vuelo, medida al disparar.
    @State private var tipo: IslaGeometria.Tipo = .isla
    @State private var isla: CGRect = .zero
    @State private var tamSobre: CGSize = .zero

    // Estado animado del sobre.
    @State private var centro: CGPoint = .zero
    @State private var escala: CGFloat = 1
    @State private var giro: Double = 0
    @State private var opacidadSobre: Double = 0

    // Estado animado de la isla.
    @State private var abierta = false
    @State private var opacidadIsla: Double = 0

    @State private var golpesPulsar = 0
    @State private var golpesConfirmar = 0

    /// Nunca dos vibraciones de éxito en menos de 1 s, aunque haya varias tarjetas en pantalla.
    private static var ultimoExito = Date.distantPast

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { origen = $0 }
            .overlay {
                GeometryReader { geo in
                    if fase != .reposo {
                        capa(desplazamiento: geo.frame(in: .global).origin)
                    }
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            .onChange(of: disparo) { despegar() }
            .sensoryFeedback(Haptics.pulsar, trigger: golpesPulsar)
            .sensoryFeedback(Haptics.confirmar, trigger: golpesConfirmar)
    }

    // MARK: - Capa

    /// Todo se calcula en coordenadas de pantalla y se traslada al espacio local de la capa.
    private func capa(desplazamiento d: CGPoint) -> some View {
        ZStack(alignment: .topLeading) {
            sobre
                .frame(width: tamSobre.width, height: tamSobre.height)
                .scaleEffect(escala)
                .rotation3DEffect(.degrees(giro), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                .opacity(opacidadSobre)
                .position(x: centro.x - d.x, y: centro.y - d.y)

            islaKith
                .frame(width: marcoIsla.width, height: marcoIsla.height)
                .position(x: marcoIsla.midX - d.x, y: marcoIsla.midY - d.y)
                .opacity(opacidadIsla)
        }
    }

    private var sobre: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .fill(.white)
                .shadow(color: Theme.noche.opacity(0.18), radius: 14, y: 6)
            PliegueSobre()
                .stroke(Theme.accent.opacity(0.25), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .padding(1)
            KithArtwork(mark: .drop)
                .fill(Theme.accent)
                .frame(width: 36, height: 36)
                .offset(y: tamSobre.height * 0.12)
        }
    }

    /// Marco de la isla negra: cerrada encima de la de verdad, abierta a 300×64 con el mismo centro horizontal y el mismo borde de arriba.
    private var marcoIsla: CGRect {
        let base = tipo == .ninguna && !abierta ? isla.offsetBy(dx: 0, dy: -(isla.maxY + 8)) : isla
        guard abierta else { return base }
        return CGRect(x: isla.midX - 150, y: isla.minY, width: 300, height: 64)
    }

    private var formaIsla: AnyShape {
        if tipo == .notch {
            // Crece hacia abajo desde el notch: arriba recto, pegado al borde de la pantalla.
            let r = marcoIsla.height / 2
            return AnyShape(UnevenRoundedRectangle(bottomLeadingRadius: r, bottomTrailingRadius: r, style: .continuous))
        }
        return AnyShape(Capsule(style: .continuous))
    }

    private var islaKith: some View {
        // Negro puro a propósito: imita la isla física justo encima de ella, no es un elemento oscuro sobre el azul.
        formaIsla
            .fill(.black)
            .overlay {
                HStack(spacing: 10) {
                    KithArtwork(mark: .drop)
                        .fill(.white)
                        .frame(width: 20, height: 20)
                    Text(texto)
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: fase)
                }
                .padding(.horizontal, 20)
                .padding(.top, tipo == .notch ? 10 : 0)
                .opacity(abierta ? 1 : 0)
                .scaleEffect(abierta ? 1 : 0.6)
            }
            .accessibilityHidden(true)
    }

    // MARK: - Secuencia

    private func despegar() {
        guard fase == .reposo else { return }
        let safeTop = IslaGeometria.safeTopActual
        tipo = IslaGeometria.tipo(safeTop: safeTop)
        isla = IslaGeometria.marco(safeTop: safeTop, ancho: IslaGeometria.anchoActual)
        tamSobre = CGSize(width: min(max(origen.width, 120), 300), height: min(max(origen.height, 80), 190))
        centro = CGPoint(x: origen.midX, y: origen.midY)
        escala = 1
        giro = 0
        abierta = false
        opacidadIsla = 0
        golpesPulsar += 1

        if reducir {
            fase = .tragando
            opacidadSobre = 0
            Task { await secuenciaQuieta() }
        } else {
            // Primer fotograma, ya en este mismo ciclo: el sobre aparece sobre la tarjeta y empieza a plegarse.
            fase = .plegando
            opacidadSobre = 1
            withAnimation(.spring(duration: 0.35, bounce: 0)) {
                escala = 0.6
                giro = 8
            }
            Task { await secuenciaCompleta() }
        }
    }

    private func secuenciaCompleta() async {
        await esperar(0.32)

        fase = .volando
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
            centro = CGPoint(x: isla.midX, y: isla.midY)
            escala = 0.12
            opacidadSobre = 0.9
            giro = 0
        }
        await esperar(0.45)

        fase = .tragando
        opacidadIsla = 1
        withAnimation(.easeOut(duration: 0.12)) { opacidadSobre = 0 }
        withAnimation(.spring(duration: 0.4, bounce: 0.35)) { abierta = true }
        await contacto()

        await esperar(1.2)

        fase = .cerrando
        withAnimation(.spring(duration: 0.35)) { abierta = false }
        await esperar(0.3)
        withAnimation(.easeOut(duration: 0.2)) { opacidadIsla = 0 }
        await esperar(0.2)
        terminar()
    }

    /// Reducir movimiento: sin pliegue ni vuelo, la isla abierta aparece con un fundido de 200 ms.
    private func secuenciaQuieta() async {
        abierta = true
        withAnimation(.easeInOut(duration: 0.2)) { opacidadIsla = 1 }
        await contacto()
        await esperar(1.4)
        fase = .cerrando
        withAnimation(.easeInOut(duration: 0.2)) { opacidadIsla = 0 }
        await esperar(0.2)
        terminar()
    }

    private func contacto() async {
        golpesConfirmar += 1
        AccessibilityNotification.Announcement(texto).post()
        await esperar(0.15)
        let ahora = Date()
        if ahora.timeIntervalSince(Self.ultimoExito) >= 1 {
            Self.ultimoExito = ahora
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func terminar() {
        fase = .reposo
        abierta = false
        opacidadSobre = 0
        opacidadIsla = 0
        alTerminar?()
    }

    private func esperar(_ segundos: Double) async {
        try? await Task.sleep(for: .seconds(segundos))
    }
}

/// La solapa del sobre: una V desde las esquinas de arriba hasta el centro.
nonisolated struct PliegueSobre: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 6, y: rect.minY + 6))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.48))
        p.addLine(to: CGPoint(x: rect.maxX - 6, y: rect.minY + 6))
        return p
    }
}

#Preview("Vuelo a la isla") {
    @Previewable @State var n = 0
    ZStack {
        FondoKith(fondo: .propuestas)
        VStack(spacing: 20) {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                Text("Esta semana")
                    .font(.kith(.subheadline))
                    .foregroundStyle(Theme.accent)
                Text("Alguien que ha escalado un SaaS B2B")
                    .font(.kith(.title2))
                    .foregroundStyle(Theme.noche)
                Text("jue 9:30 · Café Federal · 8 min")
                    .font(.kith(.footnote))
                    .foregroundStyle(Theme.noche.opacity(0.7))
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
            .vueloAIsla(disparo: n, texto: "¡Quedamos!")

            Button("Quedamos") { n += 1 }
                .buttonStyle(BotonBlancoKith())
            Spacer()
        }
        .padding(24)
    }
}
