import SwiftUI

/// 06 Tap y revelado: nombre, foto, empresa y la pregunta para empezar.
/// Antes de la persona, una ceremonia corta (~1,3 s): los dos anillos de la marca se acercan, se solapan
/// y se funden con un destello; entonces aparece la persona en escalón de 50 ms. Tiempos en `TiempoRevelado`.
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

    private static let tamano: CGFloat = 142
    private var visible: Bool { fase == .persona }

    var body: some View {
        VStack(spacing: 16) {
            Text("Conexión hecha")
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(Theme.accent)
                .padding(.top, 24)
            ZStack {
                anillos
                PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 132)
                    .padding(5)
                    .overlay(Circle().strokeBorder(Theme.accent, lineWidth: 3))
                    .blur(radius: visible || reduceMotion ? 0 : 18)
                    .scaleEffect(visible || reduceMotion ? 1 : 0.85)
                    .aparece(visible, orden: 0, reduceMotion: reduceMotion)
            }
            .frame(width: Self.tamano, height: Self.tamano)
            VStack(spacing: 4) {
                Text(conexion.otra.nombre)
                    .font(.kith(.largeTitle, .bold))
                    .multilineTextAlignment(.center)
                    .aparece(visible, orden: 1, reduceMotion: reduceMotion)
                if !conexion.otra.puesto.isEmpty {
                    Text(conexion.otra.puesto)
                        .font(.kith(.body))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .aparece(visible, orden: 2, reduceMotion: reduceMotion)
                }
                if !conexion.otra.empresa.isEmpty {
                    Text(conexion.otra.empresa)
                        .font(.kith(.body, .semibold))
                        .multilineTextAlignment(.center)
                        .aparece(visible, orden: 3, reduceMotion: reduceMotion)
                }
            }

            if let pregunta = conexion.pregunta {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Empieza por aquí").sectionLabel()
                    Text("«\(pregunta)»").font(.kith(.title3, .semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .kithCard()
                .aparece(visible, orden: 4, reduceMotion: reduceMotion)
            }

            HStack(spacing: 8) {
                InfoTile(systemImage: "mappin", text: conexion.donde)
                InfoTile(systemImage: "calendar", text: Formato.dia(conexion.cuando))
                InfoTile(systemImage: "checkmark.shield", text: "Verificado en persona")
            }
            .aparece(visible, orden: 5, reduceMotion: reduceMotion)

            Spacer(minLength: 8)
            Button("Guardar en mi red", action: onSave)
                .buttonStyle(.kithPrimary)
                .aparece(visible, orden: 6, reduceMotion: reduceMotion)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .task { await ceremonia() }
        .accessibilityElement(children: .contain)
    }

    /// Turquesa y coral, como el logo: lejos → solapados → uno solo con destello → se apagan bajo el avatar.
    private var anillos: some View {
        let separacion: CGFloat = switch fase {
        case .lejos: 92
        case .juntos: 36
        case .fundidos, .persona: 0
        }
        return ZStack {
            Circle()
                .fill(Theme.accent)
                .blur(radius: 30)
                .opacity(fase == .fundidos ? 0.55 : 0)
                .scaleEffect(fase >= .fundidos ? 1.15 : 0.6)
            Circle()
                .strokeBorder(Theme.accent, lineWidth: fase >= .fundidos ? 3 : 6)
                .offset(x: -separacion)
            Circle()
                .strokeBorder(Theme.accentAlt, lineWidth: fase >= .fundidos ? 3 : 6)
                .offset(x: separacion)
                .blendMode(.screen)
        }
        .frame(width: Self.tamano, height: Self.tamano)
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
        AccessibilityNotification.Announcement("Conexión hecha con \(conexion.otra.nombre)").post()
    }
}

private extension View {
    /// Escalón del revelado: cada pieza entra `orden × 50 ms` después de la foto. Oculta (también para
    /// VoiceOver y para tocar) hasta que le toca. Con «Reducir movimiento», fundido sin desplazamiento.
    func aparece(_ visible: Bool, orden: Int, reduceMotion: Bool) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 10)
            .animation(
                reduceMotion
                    ? .easeOut(duration: 0.35)
                    : .spring(duration: 0.5, bounce: 0.1).delay(Double(orden) * TiempoRevelado.escalon),
                value: visible)
            .allowsHitTesting(visible)
            .accessibilityHidden(!visible)
    }
}

private struct InfoTile: View {
    let systemImage: String
    let text: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage).foregroundStyle(Theme.textSecondary)
            Text(text)
                .font(.kith(.caption))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .padding(.horizontal, 6)
        .background(Theme.surface, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line))
        .accessibilityElement(children: .combine)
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
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 72)
            Text("¿Os ha servido?")
                .font(.kith(.largeTitle, .bold))
            Text("Es privado: \(conexion.otra.nombre.split(separator: " ").first.map(String.init) ?? "la otra persona") no lo verá. Sirve para afinar tus próximas propuestas.")
                .font(.kith(.callout))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 12) {
                Button("No") { Task { await valorar(false) } }
                    .buttonStyle(.kithSecondary)
                Button("Sí") { Task { await valorar(true) } }
                    .buttonStyle(.kithPrimary)
            }
            .disabled(sent != nil)
            .sensoryFeedback(.selection, trigger: sent)
            Spacer()
            Button("Más tarde", action: onDone)
                .frame(minHeight: Theme.minTouch)
                .foregroundStyle(Theme.textSecondary)
        }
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
