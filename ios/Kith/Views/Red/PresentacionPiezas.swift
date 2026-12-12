import SwiftUI

/// Lo que puede pulsar la persona en una presentación.
enum PresentacionAccion: Sendable {
    case presentar, proponerCafe, pedirleAAna, aceptar, pasar, verCafe, bloquear
}

/// Persona a ciegas: silueta lisa, sin ojo tachado ni degradados.
struct SiluetaCiega: View {
    var size: CGFloat = 64
    var etiqueta = "Persona a ciegas"

    var body: some View {
        Image(systemName: "person.fill")
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(Red.textoSecundario)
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

/// Cabecera de trío: dos personas unidas por una línea. Azul = tú, blanco = la otra persona.
/// - Ana: Carla y Bruno, con un punto azul (ella) como puente en la línea.
/// - Bruno: Ana y una silueta que se convierte en Carla cuando acepta (el avatar crece al revelarse).
/// - Carla: Ana y la silueta de Bruno (a ciegas hasta el café).
struct CabeceraTrio: View {
    let vista: PresentacionVista
    /// Solo cambia para Bruno: false = silueta, true = Carla nítida.
    let revelada: Bool
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    private var animacion: Animation {
        reducirMovimiento ? .easeIn(duration: 0.3) : .spring(duration: 0.6, bounce: 0.2)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            nodo(izquierda, etiqueta: izquierdaEtiqueta)
            conector
            derecha
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(etiquetaAccesible)
    }

    // MARK: Nodos

    private var izquierda: AnyView {
        switch vista.papel {
        case .recibes: vista.otra.map { AnyView(AvatarPresentacion(persona: $0, size: 56)) } ?? AnyView(SiluetaCiega(size: 56))
        case .presentas, .tePresentan: AnyView(AvatarPresentacion(persona: vista.quien, size: 56))
        }
    }

    private var izquierdaEtiqueta: String {
        vista.papel == .recibes ? (vista.otra?.pila ?? "") : vista.quien.pila
    }

    @ViewBuilder private var derecha: some View {
        switch vista.papel {
        case .recibes:
            nodo(AnyView(AvatarPresentacion(persona: vista.quien, size: 56)), etiqueta: vista.quien.pila)
        case .presentas:
            nodo(AnyView(SiluetaCiega(size: 56, etiqueta: "\(vista.otra?.pila ?? "La otra persona"), a ciegas hasta el café")),
                 etiqueta: vista.otra?.pila ?? "A ciegas")
        case .tePresentan:
            VStack(spacing: 8) {
                ZStack {
                    SiluetaCiega(size: 56)
                        .opacity(revelada ? 0 : 1)
                    if let otra = vista.otra, vista.estaRevelada {
                        AvatarPresentacion(persona: otra, size: 80)
                            .blur(radius: revelada || reducirMovimiento ? 0 : 24)
                            .scaleEffect(revelada || reducirMovimiento ? 1 : 0.6)
                            .opacity(revelada ? 1 : 0)
                    }
                }
                .frame(width: 80, height: 80)
                .animation(animacion, value: revelada)
                Text(revelada && vista.estaRevelada ? (vista.otra?.pila ?? "") : "A ciegas")
                    .font(Red.rotulo)
                    .foregroundStyle(revelada ? Red.otro : Red.textoSecundario)
                    .contentTransition(.opacity)
                    .animation(reducirMovimiento ? .easeIn(duration: 0.3) : .smooth(duration: 0.5).delay(0.5), value: revelada)
            }
            .frame(width: 80)
        }
    }

    private func nodo(_ avatar: AnyView, etiqueta: String) -> some View {
        VStack(spacing: 8) {
            avatar.frame(height: 56)
            Text(etiqueta).font(Red.rotulo).foregroundStyle(Red.otro).lineLimit(1)
        }
        .frame(width: 80)
    }

    private var conector: some View {
        let unidos = vista.estadoVisible == .aceptada
        return ZStack {
            Capsule().fill(unidos ? Red.accion : Red.linea).frame(height: 2)
            if vista.papel == .recibes {
                Circle().fill(Red.accion).frame(width: 12, height: 12)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .animation(Red.encaje, value: unidos)
        .accessibilityHidden(true)
    }

    private var etiquetaAccesible: String {
        switch vista.papel {
        case .recibes: "\(vista.otra?.pila ?? "Alguien") y \(vista.quien.pila), y tú entre los dos"
        case .presentas: "\(vista.quien.pila) y \(vista.otra?.pila ?? "alguien"), a ciegas hasta el café"
        case .tePresentan:
            vista.estaRevelada
                ? "\(vista.quien.pila) y \(vista.otra?.pila ?? "")"
                : "\(vista.quien.pila) y una persona a ciegas"
        }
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
                .frame(width: Red.minTouch, height: Red.minTouch)
                .contentShape(.rect)
        }
        .accessibilityLabel("Más opciones")
    }
}
