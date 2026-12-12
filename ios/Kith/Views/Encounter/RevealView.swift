import SwiftUI

/// 06 Tap y revelado: la servilleta con "Era [nombre]", su papel y la pregunta para empezar.
/// Antes de la ficha, una ceremonia corta (~1,3 s): las dos tazas de Poso se acercan y brindan, se funden con
/// un destello y aparece la ficha en escalón de 50 ms. Tiempos en `TiempoRevelado`.
/// Con «Reducir movimiento» solo hay fundido y un pulso. VoiceOver no lee a la persona hasta que aparece.
struct RevealView: View {
    let conexion: Conexion
    var hapticos: HapticsEncuentro?
    let onSave: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var fase = Fase.lejos

    private enum Fase: Int, Comparable {
        case lejos, juntos, fundidos, persona
        static func < (a: Fase, b: Fase) -> Bool { a.rawValue < b.rawValue }
    }

    private static let tamano: CGFloat = 120
    private var visible: Bool { fase == .persona }

    var body: some View {
        ZStack {
            FondoKith(fondo: .match)
            tazas
            VStack(spacing: 20) {
                ScrollView {
                    servilleta
                        .padding(.top, 36)
                        .padding(.bottom, 12)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                Button("Guardar en mis kith", action: onSave)
                    .buttonStyle(.kithPrimarySobreClaro)
                    .aparece(visible, orden: 6, reduceMotion: reduceMotion)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 8)
        }
        .task { await ceremonia() }
        .accessibilityElement(children: .contain)
    }

    /// El papel: "Era [nombre]" grande, su papel, la pregunta y lo que sigue tapado.
    private var servilleta: some View {
        VStack(alignment: .leading, spacing: 0) {
            (Text("Era ") + Text(conexion.otra.nombre))
                .font(.kithDisplay(40, .heavy, relativeTo: .largeTitle))
                .foregroundStyle(Theme.noche)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .scaleEffect(visible || reduceMotion ? 1 : 1.12, anchor: .leading)
                .aparece(visible, orden: 1, reduceMotion: reduceMotion, muelle: true)
            if !papel.isEmpty {
                Text(papel)
                    .font(.kithTexto(17, .medium))
                    .foregroundStyle(Theme.noche)
                    .padding(.top, 6)
                    .aparece(visible, orden: 2, reduceMotion: reduceMotion)
            }
            if let pregunta = conexion.pregunta {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Empieza por aquí").font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
                    Text("«\(pregunta)»").font(.kithDisplay(18, .bold, relativeTo: .headline)).foregroundStyle(Theme.noche)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 18)
                .aparece(visible, orden: 3, reduceMotion: reduceMotion)
            }
            VStack(spacing: 0) {
                FilaTicket(etiqueta: "Dónde", divisor: false) {
                    Text(conexion.donde).font(.kithTexto(15, .medium)).foregroundStyle(Theme.noche).lineLimit(1)
                }
                FilaTicket(etiqueta: "Cuándo") {
                    Text(Formato.dia(conexion.cuando)).font(.kithDato(14, .medium, relativeTo: .footnote)).foregroundStyle(Theme.noche)
                }
                FilaTicket(etiqueta: "Teléfono") { BarraTapada(fraccion: 1).frame(width: 110) }
                FilaTicket(etiqueta: "Correo") { BarraTapada(fraccion: 1).frame(width: 138) }
            }
            .padding(.top, 14)
            .aparece(visible, orden: 4, reduceMotion: reduceMotion)
            Text("Teléfono y correo: en la app, solo si esa persona los ha querido compartir.")
                .font(.kithTexto(13))
                .foregroundStyle(Theme.pizarra)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
                .aparece(visible, orden: 5, reduceMotion: reduceMotion)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: .rect(cornerRadius: 14))
        .rotationEffect(.degrees(reduceMotion ? 0 : -0.8))
        .opacity(visible ? 1 : 0)
        .offset(y: visible || reduceMotion ? 0 : 24)
        .animation(reduceMotion ? .easeOut(duration: 0.35) : .spring(duration: 0.55, bounce: 0.2), value: visible)
        .allowsHitTesting(visible)
        .accessibilityHidden(!visible)
    }

    private var papel: String {
        [conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Las dos tazas de Poso: lejos, brindan, se funden con un destello y se apagan bajo la ficha.
    private var tazas: some View {
        let separacion: CGFloat = switch fase {
        case .lejos: 110
        case .juntos: 46
        case .fundidos, .persona: 0
        }
        return ZStack {
            Circle()
                .fill(Color.white)
                .blur(radius: 34)
                .frame(width: Self.tamano * 1.4, height: Self.tamano * 1.4)
                .opacity(fase == .fundidos ? 0.8 : 0)
                .scaleEffect(fase >= .fundidos ? 1.2 : 0.6)
            PosoView(size: Self.tamano)
                .rotationEffect(.degrees(fase == .juntos ? -5 : 0))
                .offset(x: -separacion)
            PosoView(size: Self.tamano)
                .rotationEffect(.degrees(fase == .juntos ? 5 : 0))
                .offset(x: separacion)
        }
        .frame(height: Self.tamano)
        .opacity(fase == .persona || reduceMotion ? 0 : 1)
        .scaleEffect(fase == .persona ? 1.08 : 1)
        .accessibilityHidden(true)
    }

    /// Mueve las fases con los mismos tiempos que el patrón háptico, que se programa entero de una vez.
    private func ceremonia() async {
        guard fase == .lejos else { return }
        hapticos?.revelado(reducirMovimiento: reduceMotion)
        if reduceMotion {
            fase = .persona
            anunciar()
            return
        }
        withAnimation(.spring(duration: 0.55, bounce: 0)) { fase = .juntos }
        try? await Task.sleep(for: .seconds(TiempoRevelado.fundido))
        guard !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.4, bounce: 0)) { fase = .fundidos }
        try? await Task.sleep(for: .seconds(TiempoRevelado.persona - TiempoRevelado.fundido))
        guard !Task.isCancelled else { return }
        withAnimation(.smooth(duration: 0.45)) { fase = .persona }
        anunciar()
    }

    private func anunciar() {
        AccessibilityNotification.Announcement("Era \(conexion.otra.nombre)").post()
    }
}

private extension View {
    /// Escalón del revelado: cada pieza entra `orden × 50 ms` después de la foto. Oculta (también para
    /// VoiceOver y para tocar) hasta que le toca. Con «Reducir movimiento», fundido sin desplazamiento.
    func aparece(_ visible: Bool, orden: Int, reduceMotion: Bool, muelle: Bool = false) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 10)
            .animation(
                reduceMotion
                    ? .easeOut(duration: 0.35)
                    : .spring(duration: 0.5, bounce: muelle ? 0.3 : 0.1).delay(Double(orden) * TiempoRevelado.escalon),
                value: visible)
            .allowsHitTesting(visible)
            .accessibilityHidden(!visible)
    }
}

/// Valoración privada de 2 toques: alimenta el emparejamiento, el otro no la ve.
struct RatingView: View {
    @Environment(AppModel.self) private var app
    let conexion: Conexion
    let onDone: () -> Void
    @State private var sent: Bool?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            PosoView(size: 88)
                .scaleEffect(sent == true ? 1.1 : 1)
                .animation(.spring(duration: 0.28, bounce: 0.4), value: sent)
            Text("¿Os ha servido?")
                .font(.kith(.largeTitle, .bold))
            Text("Es privado: \(conexion.otra.nombre.split(separator: " ").first.map(String.init) ?? "la otra persona") no lo verá. Sirve para afinar tus próximas propuestas.")
                .font(.kith(.callout))
                .foregroundStyle(Theme.noche)
                .multilineTextAlignment(.center)
            HStack(spacing: 12) {
                Button("No") { Task { await valorar(false) } }
                    .buttonStyle(.kithPrimarySobreClaro)
                Button("Sí") { Task { await valorar(true) } }
                    .buttonStyle(.kithPrimarySobreClaro)
            }
            .disabled(sent != nil)
            .sensoryFeedback(.selection, trigger: sent)
            Spacer()
            Button("Más tarde", action: onDone)
                .frame(minHeight: Theme.minTouch)
                .foregroundStyle(Theme.noche)
        }
        .foregroundStyle(Theme.noche)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
    }

    private func valorar(_ servido: Bool) async {
        sent = servido
        let id = conexion.id
        _ = await app.intentar { try await $0.valorar(conexion: id, servido: servido) }
        onDone()
    }
}
