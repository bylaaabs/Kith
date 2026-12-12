import SwiftUI

/// Lo que puede pulsar la persona en una presentación.
enum PresentacionAccion: Sendable {
    case presentar, proponerCafe, pedirleAAna, aceptar, pasar, bloquear
}

/// Persona a ciegas: silueta lisa, sin ojo tachado ni degradados.
struct SiluetaCiega: View {
    var size: CGFloat = 64
    var etiqueta = "Persona a ciegas"

    var body: some View {
        Image(systemName: "person.fill")
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(Red.textoTerciario)
            .frame(width: size, height: size)
            .background(Red.otroSoft, in: .circle)
            .accessibilityElement()
            .accessibilityLabel(etiqueta)
    }
}

/// Foto o iniciales en color liso (nada de .gradient).
struct AvatarPresentacion: View {
    let persona: PresentacionVista.Persona
    var size: CGFloat = 64

    private var iniciales: String {
        persona.nombre.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }

    var body: some View {
        Group {
            if let foto = persona.fotoUrl, let url = URL(string: foto) {
                AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { letras }
            } else {
                letras
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityElement()
        .accessibilityLabel("Foto de \(persona.nombre)")
    }

    private var letras: some View {
        Text(iniciales)
            .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
            .foregroundStyle(Red.sobreAccion)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Red.accion)
    }
}

/// Chip de lado: "Le aportas" (blanco) y "Te aporta" (azul), siempre en ese orden.
struct ChipLado: View {
    enum Lado { case leAportas, teAporta }
    let lado: Lado
    let texto: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lado == .leAportas ? "Le aportas" : "Te aporta")
                .font(Red.rotulo)
                .foregroundStyle(lado == .leAportas ? Red.otro : Red.sobreAccentSoft)
            Text(texto)
                .font(Red.secundario)
                .foregroundStyle(Red.texto)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(lado == .leAportas ? Red.otroSoft : Red.accentSoft, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

/// El porqué: frase, los dos lados y la cita con sello de verificada.
struct PorqueBloque: View {
    let porque: PresentacionVista.Porque

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(porque.frase)
                .font(Red.cuerpo)
                .foregroundStyle(Red.texto)
                .fixedSize(horizontal: false, vertical: true)
            if let leAportas = porque.leAportas { ChipLado(lado: .leAportas, texto: leAportas) }
            if let teAporta = porque.teAporta { ChipLado(lado: .teAporta, texto: teAporta) }
            if let cita = porque.cita {
                VStack(alignment: .leading, spacing: 4) {
                    Text("“\(cita)”")
                        .font(Red.secundario.italic())
                        .foregroundStyle(Red.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                    Label(porque.citaDe ?? "Con sus palabras", systemImage: "checkmark.seal")
                        .font(Red.rotulo)
                        .foregroundStyle(Red.textoTerciario)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Dos puntos separados que derivan despacio. Quietos con Reducir movimiento.
struct PuntosEnEspera: View {
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var deriva = false

    var body: some View {
        HStack(spacing: 28) {
            Circle().fill(Red.accion).frame(width: 12, height: 12)
                .offset(y: deriva ? -3 : 3)
            Circle().fill(Red.otro).frame(width: 12, height: 12)
                .offset(y: deriva ? 3 : -3)
        }
        .frame(height: 24)
        .onAppear {
            guard !reducirMovimiento else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { deriva = true }
        }
        .accessibilityHidden(true)
    }
}

/// Menú de seguridad accesible en cada ficha de persona.
struct MenuSeguridad: View {
    let accion: (PresentacionAccion) -> Void

    var body: some View {
        Menu {
            Button("Bloquear y denunciar", systemImage: "hand.raised", role: .destructive) { accion(.bloquear) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.body.weight(.semibold))
                .foregroundStyle(Red.textoSecundario)
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .contentShape(.rect)
        }
        .accessibilityLabel("Más opciones")
    }
}
