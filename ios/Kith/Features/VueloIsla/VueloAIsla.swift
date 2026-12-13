import SwiftUI
import UIKit

extension View {
    /// La carta que vuela a la isla: cada vez que cambia `disparo`, un sobre blanco se pliega, sube hasta la isla
    /// dinámica (o el notch) y la isla se lo traga, se ensancha con `texto` y vuelve a cerrarse.
    /// Pon `disparo += 1` como PRIMERA línea de la acción del botón, antes de la llamada de red: así arranca en menos de 100 ms.
    /// El vuelo se dibuja en una ventana propia por encima de la app, así que no lo recortan un `ScrollView`, la barra
    /// de navegación ni una hoja, y sigue aunque la vista que lo lanzó se desplace, se desvanezca o desaparezca.
    func vueloAIsla(disparo: Int, texto: String = "Enviada", alTerminar: (() -> Void)? = nil) -> some View {
        modifier(VueloAIsla(disparo: disparo, texto: texto, alTerminar: alTerminar))
    }
}

/// Solo mide de dónde sale el sobre (el marco de la vista en pantalla) y avisa al presentador.
struct VueloAIsla: ViewModifier {
    let disparo: Int
    let texto: String
    let alTerminar: (() -> Void)?

    @State private var origen: CGRect = .zero
    @Environment(\.accessibilityReduceMotion) private var reducir

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { origen = $0 }
            .onChange(of: disparo) {
                VueloIslaPresentador.shared.lanzar(desde: origen, texto: texto, reducir: reducir, alTerminar: alTerminar)
            }
    }
}

// MARK: - Presentador

/// Estado animado del vuelo. Lo pinta `EscenaVuelo` en la ventana del presentador.
@Observable
final class VueloIslaEstado {
    enum Fase: Equatable { case reposo, plegando, volando, tragando, cerrando }

    var fase: Fase = .reposo
    var texto = ""
    var tipo: IslaGeometria.Tipo = .isla
    var isla: CGRect = .zero
    var tamSobre: CGSize = .zero

    var centro: CGPoint = .zero
    var escala: CGFloat = 1
    var giro: Double = 0
    var opacidadSobre: Double = 0

    var abierta = false
    var opacidadIsla: Double = 0

    /// Marco de la isla negra: cerrada encima de la de verdad, abierta a 300×64 con el mismo centro horizontal y el mismo borde de arriba.
    var marcoIsla: CGRect {
        let base = tipo == .ninguna && !abierta ? isla.offsetBy(dx: 0, dy: -(isla.maxY + 8)) : isla
        guard abierta else { return base }
        return CGRect(x: isla.midX - 150, y: isla.minY, width: 300, height: 64)
    }
}

/// Lanza el vuelo en una ventana transparente por encima de todo (barra de estado incluida) que deja pasar los toques.
/// Solo hay un vuelo a la vez en toda la app: un segundo disparo mientras vuela se ignora.
final class VueloIslaPresentador {
    static let shared = VueloIslaPresentador()

    let estado = VueloIslaEstado()
    private var ventana: UIWindow?
    /// Nunca dos vibraciones de éxito en menos de 1 s.
    private var ultimoExito = Date.distantPast

    var enCurso: Bool { estado.fase != .reposo }

    /// Relevo 1:1 de la CartaKith sellada de Hoy por encima de la barra de navegación.
    /// No hay aviso de texto: la isla física recibe la carta sin cubrir el reloj.
    func enviarSobre(desde origen: CGRect, alDespegar: () -> Void) async {
        guard !enCurso, !origen.isEmpty, let app = IslaGeometria.ventana,
              let escena = app.windowScene else { return }
        let e = estado
        let margen = app.safeAreaInsets.top
        e.tipo = IslaGeometria.tipo(safeTop: margen)
        e.isla = IslaGeometria.marco(safeTop: margen, ancho: app.bounds.width)
        e.texto = ""
        e.opacidadIsla = 0
        e.abierta = false
        e.tamSobre = CGSize(width: 210, height: 210 * 0.645)
        e.centro = CGPoint(x: origen.midX, y: origen.midY)
        e.escala = origen.width / e.tamSobre.width
        e.giro = 0
        e.opacidadSobre = 1
        e.fase = .plegando
        mostrarVentana(en: escena, estiloBarra: escena.statusBarManager?.statusBarStyle ?? .default)
        ventana?.layoutIfNeeded()
        alDespegar()
        defer { terminar(nil) }
        await esperar(0.02)
        withAnimation(.easeOut(duration: 0.34)) {
            e.centro = CGPoint(x: app.bounds.midX, y: app.bounds.height * 0.49)
            e.escala = 1
        }
        await esperar(0.34)
        e.fase = .volando
        let destino = e.tipo == .ninguna ? -30 : e.isla.midY
        withAnimation(VueloCarta.curva) {
            e.centro = CGPoint(x: e.isla.midX, y: destino)
            e.escala = 0.045
        }
        await esperar(0.65)
        e.fase = .tragando
        e.escala = 0
        Haptics.confirmarAhora()
    }

    /// Vista genérica para los envíos que muestran una confirmación.
    func lanzar(desde origen: CGRect, texto: String, reducir: Bool, alTerminar: (() -> Void)?, ritmo: Double = 1) {
        guard !enCurso else { return }
        guard let app = IslaGeometria.ventana, let escena = app.windowScene else {
            alTerminar?()
            return
        }
        let safeTop = app.safeAreaInsets.top
        let e = estado
        e.texto = texto
        e.tipo = IslaGeometria.tipo(safeTop: safeTop)
        e.isla = IslaGeometria.marco(safeTop: safeTop, ancho: app.bounds.width)
        // Si la vista aún no se había medido, el sobre sale del centro de la pantalla.
        let o = origen.isEmpty ? CGRect(x: app.bounds.midX - 120, y: app.bounds.midY - 80, width: 240, height: 160) : origen
        e.tamSobre = CGSize(width: min(max(o.width, 120), 300), height: min(max(o.height, 80), 190))
        e.centro = CGPoint(x: o.midX, y: o.midY)
        // Si sale de un sobre más pequeño que el del vuelo, empieza a su tamaño: sin salto en el primer fotograma.
        let base = min(1, o.width / e.tamSobre.width)
        e.escala = base
        e.giro = 0
        e.abierta = false
        e.opacidadIsla = 0
        e.opacidadSobre = 0
        mostrarVentana(en: escena, estiloBarra: escena.statusBarManager?.statusBarStyle ?? .default)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.4)

        if reducir {
            e.fase = .tragando
            Task { await secuenciaQuieta(alTerminar) }
        } else {
            // Primer fotograma, ya en este mismo ciclo: el sobre aparece sobre la tarjeta y empieza a plegarse.
            e.fase = .plegando
            e.opacidadSobre = 1
            withAnimation(.spring(duration: 0.35 * ritmo, bounce: 0)) {
                if base < 1 {
                    // Sale del sobre y sube a media pantalla creciendo hasta su tamaño.
                    e.escala = 1
                    e.centro = CGPoint(x: app.bounds.midX, y: app.bounds.height * 0.42)
                } else {
                    e.escala = 0.6
                }
                e.giro = 8
            }
            Task { await secuenciaCompleta(alTerminar, ritmo: ritmo) }
        }
    }

    private func mostrarVentana(en escena: UIWindowScene, estiloBarra: UIStatusBarStyle) {
        let host = HostVuelo(rootView: EscenaVuelo(estado: estado))
        host.estiloBarra = estiloBarra
        host.view.backgroundColor = .clear
        host.view.isUserInteractionEnabled = false
        host.view.accessibilityElementsHidden = true
        let w = VentanaPasante(windowScene: escena)
        w.windowLevel = .statusBar + 1
        w.backgroundColor = .clear
        w.isUserInteractionEnabled = false
        w.rootViewController = host
        // Visible sin hacerse ventana clave: la app sigue recibiendo el teclado y los toques.
        w.isHidden = false
        ventana = w
    }

    private func secuenciaCompleta(_ alTerminar: (() -> Void)?, ritmo: Double) async {
        let e = estado
        await esperar(0.32 * ritmo)

        e.fase = .volando
        withAnimation(.spring(response: 0.55 * ritmo, dampingFraction: 0.78)) {
            e.centro = CGPoint(x: e.isla.midX, y: e.isla.midY)
            e.escala = 0.12
            e.opacidadSobre = 0.9
            e.giro = 0
        }
        await esperar(0.45 * ritmo)

        e.fase = .tragando
        e.opacidadIsla = 1
        withAnimation(.easeOut(duration: 0.12)) { e.opacidadSobre = 0 }
        withAnimation(.spring(duration: 0.4, bounce: 0.35)) { e.abierta = true }
        await contacto()

        await esperar(1.2)

        e.fase = .cerrando
        withAnimation(.spring(duration: 0.35)) { e.abierta = false }
        await esperar(0.3)
        withAnimation(.easeOut(duration: 0.2)) { e.opacidadIsla = 0 }
        await esperar(0.2)
        terminar(alTerminar)
    }

    /// Reducir movimiento: sin pliegue ni vuelo, la isla abierta aparece con un fundido de 200 ms.
    private func secuenciaQuieta(_ alTerminar: (() -> Void)?) async {
        let e = estado
        e.abierta = true
        withAnimation(.easeInOut(duration: 0.2)) { e.opacidadIsla = 1 }
        await contacto()
        await esperar(1.4)
        e.fase = .cerrando
        withAnimation(.easeInOut(duration: 0.2)) { e.opacidadIsla = 0 }
        await esperar(0.2)
        terminar(alTerminar)
    }

    private func contacto() async {
        Haptics.confirmarAhora()
        AccessibilityNotification.Announcement(estado.texto).post()
        await esperar(0.15)
        let ahora = Date()
        if ahora.timeIntervalSince(ultimoExito) >= 1 {
            ultimoExito = ahora
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func terminar(_ alTerminar: (() -> Void)?) {
        estado.fase = .reposo
        estado.abierta = false
        estado.opacidadSobre = 0
        estado.opacidadIsla = 0
        ventana?.isHidden = true
        ventana = nil
        alTerminar?()
    }

    private func esperar(_ segundos: Double) async {
        try? await Task.sleep(for: .seconds(segundos))
    }
}

/// Ventana que nunca se queda con un toque: todo pasa a la app de debajo.
private final class VentanaPasante: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}

/// Mantiene la barra de estado como la tenía la app mientras dura el vuelo.
private final class HostVuelo: UIHostingController<EscenaVuelo> {
    var estiloBarra: UIStatusBarStyle = .default
    override var preferredStatusBarStyle: UIStatusBarStyle { estiloBarra }
}

// MARK: - Escena

/// Todo va en coordenadas de pantalla: la ventana ocupa la pantalla entera e ignora los márgenes seguros.
struct EscenaVuelo: View {
    let estado: VueloIslaEstado

    var body: some View {
        GeometryReader { geo in
            let d = geo.frame(in: .global).origin
            if estado.fase != .reposo {
                ZStack(alignment: .topLeading) {
                    sobre
                        .frame(width: estado.tamSobre.width, height: estado.tamSobre.height)
                        .scaleEffect(estado.escala)
                        .rotation3DEffect(.degrees(estado.giro), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                        .opacity(estado.opacidadSobre)
                        .position(x: estado.centro.x - d.x, y: estado.centro.y - d.y)

                    let m = estado.marcoIsla
                    islaKith
                        .frame(width: m.width, height: m.height)
                        .position(x: m.midX - d.x, y: m.midY - d.y)
                        .opacity(estado.opacidadIsla)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// La carta de Kith (`CartaKith`), cerrada y con su sello: la misma que en la bienvenida y en Home.
    private var sobre: some View {
        CartaKith(ancho: estado.tamSobre.width, fase: .sellada)
            .frame(width: estado.tamSobre.width, height: estado.tamSobre.height)
    }

    private var formaIsla: AnyShape {
        if estado.tipo == .notch {
            // Crece hacia abajo desde el notch: arriba recto, pegado al borde de la pantalla.
            let r = estado.marcoIsla.height / 2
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
                    Text(estado.texto)
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: estado.abierta)
                }
                .padding(.horizontal, 20)
                .padding(.top, estado.tipo == .notch ? 10 : 0)
                .opacity(estado.abierta ? 1 : 0)
                .scaleEffect(estado.abierta ? 1 : 0.6)
            }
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
