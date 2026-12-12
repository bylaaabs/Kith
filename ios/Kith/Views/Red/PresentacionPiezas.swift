import SwiftUI

/// Lo que puede pulsar la persona en una presentación.
enum PresentacionAccion: Sendable {
    case presentar, proponerCafe, pedirleAAna, aceptar, pasar, verCafe, bloquear
}

/// Persona a ciegas: el mismo avatar a ciegas que en el resto de la app.
struct SiluetaCiega: View {
    var size: CGFloat = 64
    var etiqueta = "Persona a ciegas"

    var body: some View {
        BlindAvatar(size: size)
            .accessibilityElement()
            .accessibilityLabel(etiqueta)
    }
}

/// Foto o iniciales: el mismo avatar que en Tus kith, para que cada persona tenga un solo color en toda la app.
struct AvatarPresentacion: View {
    let persona: PresentacionVista.Persona
    var size: CGFloat = 64

    var body: some View {
        PersonAvatar(nombre: persona.nombre, fotoUrl: persona.fotoUrl, size: size)
            .accessibilityElement()
            .accessibilityLabel("Foto de \(persona.nombre)")
    }
}

/// Ráfaga de ocho burbujas que suben y se funden (la unión de una presentación). Sin confeti: burbujas de la marca.
struct RafagaBurbujas: View {
    /// Cada vez que cambia, sale una ráfaga.
    let disparo: Int
    @State private var avance: CGFloat = 0

    private struct Burbuja {
        let tamano: CGFloat, deriva: CGFloat, subida: CGFloat, opacidad: Double, azul: Bool
    }

    private static let burbujas: [Burbuja] = [
        .init(tamano: 10, deriva: -28, subida: 96, opacidad: 0.9, azul: true),
        .init(tamano: 6, deriva: -14, subida: 70, opacidad: 0.7, azul: false),
        .init(tamano: 14, deriva: 6, subida: 118, opacidad: 0.8, azul: true),
        .init(tamano: 8, deriva: 22, subida: 84, opacidad: 0.75, azul: false),
        .init(tamano: 12, deriva: 30, subida: 104, opacidad: 0.65, azul: true),
        .init(tamano: 7, deriva: -22, subida: 112, opacidad: 0.8, azul: false),
        .init(tamano: 9, deriva: 14, subida: 62, opacidad: 0.6, azul: true),
        .init(tamano: 11, deriva: -6, subida: 90, opacidad: 0.85, azul: false),
    ]

    var body: some View {
        ZStack {
            ForEach(Self.burbujas.indices, id: \.self) { i in
                let b = Self.burbujas[i]
                Circle()
                    .fill(b.azul ? Theme.accent : Theme.cielo)
                    .frame(width: b.tamano, height: b.tamano)
                    .offset(x: b.deriva * avance, y: -b.subida * avance)
                    .opacity(disparo > 0 ? b.opacidad * Double(1 - avance) : 0)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: disparo) {
            withTransaction(Transaction(animation: nil)) { avance = 0 }
            withAnimation(.easeOut(duration: 0.8)) { avance = 1 }
        }
    }
}

/// Cabecera de trío: dos personas unidas por una línea. Azul = tú, noche = la otra persona.
/// En la unión (`unir`), el punto viaja hasta la persona de la derecha, la línea se llena de azul y,
/// al contacto (`contacto`), el avatar late una vez y salen burbujas.
/// - Ana: Carla y Bruno, con un punto azul (ella) como puente en la línea.
/// - Bruno: Ana y una silueta que se convierte en Carla cuando acepta (el avatar crece al revelarse).
/// - Carla: Ana y la silueta de Bruno (a ciegas hasta el café).
struct CabeceraTrio: View {
    let vista: PresentacionVista
    /// Solo cambia para Bruno: false = silueta, true = Carla nítida.
    let revelada: Bool
    /// La presentación se acaba de confirmar: el punto viaja y la línea se llena.
    var unir = false
    /// El punto ha llegado: late el avatar de la derecha y sale la ráfaga.
    var contacto = false
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    private var animacion: Animation {
        reducirMovimiento ? .easeIn(duration: 0.3) : .spring(duration: 0.6, bounce: 0.2)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            nodo(izquierda, etiqueta: izquierdaEtiqueta)
            conector
            derecha
                .keyframeAnimator(initialValue: 1.0, trigger: contacto && !reducirMovimiento) { vista, escala in
                    vista.scaleEffect(escala)
                } keyframes: { _ in
                    SpringKeyframe(1.08, duration: 0.15, spring: .init(duration: 0.3, bounce: 0.3))
                    SpringKeyframe(1, duration: 0.15, spring: .init(duration: 0.3, bounce: 0.3))
                }
                .overlay(alignment: .top) {
                    if !reducirMovimiento {
                        RafagaBurbujas(disparo: contacto ? 1 : 0).offset(y: 28)
                    }
                }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(etiquetaAccesible)
    }

    // MARK: Nodos

    private var izquierda: AnyView {
        switch vista.papel {
        case .presentas: vista.otra.map { AnyView(AvatarPresentacion(persona: $0, size: 56)) } ?? AnyView(SiluetaCiega(size: 56))
        case .tePresentan, .recibes: AnyView(AvatarPresentacion(persona: vista.quien, size: 56))
        }
    }

    private var izquierdaEtiqueta: String {
        vista.papel == .presentas ? (vista.otra?.pila ?? "") : vista.quien.pila
    }

    @ViewBuilder private var derecha: some View {
        switch vista.papel {
        case .presentas:
            nodo(AnyView(AvatarPresentacion(persona: vista.quien, size: 56)), etiqueta: vista.quien.pila)
        case .tePresentan:
            nodo(AnyView(SiluetaCiega(size: 56, etiqueta: "\(vista.otra?.pila ?? "La otra persona"), a ciegas hasta el café")),
                 etiqueta: vista.otra?.pila ?? "A ciegas")
        case .recibes:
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
        let unidos = vista.estadoVisible == .aceptada || unir
        let conPunto = vista.papel == .presentas || unir
        // El punto sale del centro (tú, entre los dos) o de la izquierda si no había punto, y llega a la derecha.
        let salida: CGFloat = vista.papel == .presentas ? 0.5 : 0
        return GeometryReader { geo in
            let ancho = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Red.linea).frame(height: 2)
                Capsule().fill(Red.accion).frame(height: 2)
                    .scaleEffect(x: reducirMovimiento ? 1 : (unidos ? 1 : 0), anchor: .leading)
                    .opacity(reducirMovimiento ? (unidos ? 1 : 0) : 1)
                if conPunto {
                    let x = (unir && !reducirMovimiento ? 1 : salida) * ancho
                    Circle().fill(Red.accion).frame(width: 12, height: 12)
                        .offset(x: min(max(x - 6, 0), ancho - 12))
                }
            }
            .frame(width: ancho, height: geo.size.height)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .animation(reducirMovimiento ? .easeInOut(duration: 0.2) : (unir ? .spring(duration: 0.55, bounce: 0.15) : Red.encaje), value: unidos)
        .animation(reducirMovimiento ? .easeInOut(duration: 0.2) : .spring(duration: 0.55, bounce: 0.15), value: unir)
        .accessibilityHidden(true)
    }

    private var etiquetaAccesible: String {
        switch vista.papel {
        case .presentas: "\(vista.otra?.pila ?? "Alguien") y \(vista.quien.pila), y tú entre los dos"
        case .tePresentan: "\(vista.quien.pila) y \(vista.otra?.pila ?? "alguien"), a ciegas hasta el café"
        case .recibes:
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
                .offset(y: deriva ? -1.5 : 1.5)
            Circle().fill(Red.otro).frame(width: 12, height: 12)
                .offset(y: deriva ? 1.5 : -1.5)
        }
        .frame(height: 24)
        .onAppear {
            guard !reducirMovimiento else { return }
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) { deriva = true }
        }
        .accessibilityHidden(true)
    }
}

/// Menú de seguridad accesible en cada ficha de persona. Bloquear pide confirmación: no tiene vuelta atrás.
struct MenuSeguridad: View {
    /// Nombre de pila de la persona a la que se bloquea, si se ve.
    var nombre: String?
    let accion: (PresentacionAccion) -> Void

    @State private var confirmar = false
    @State private var abierto = 0

    var body: some View {
        Menu {
            Button("Bloquear y denunciar", systemImage: "hand.raised", role: .destructive) {
                abierto += 1
                confirmar = true
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.kith(.body).weight(.semibold))
                .foregroundStyle(Red.textoSecundario)
                .frame(width: Red.minTouch, height: Red.minTouch)
                .contentShape(.rect)
        }
        .accessibilityLabel("Más opciones")
        .sensoryFeedback(Haptics.aviso, trigger: abierto)
        .confirmationDialog(nombre.map { "¿Bloquear a \($0)?" } ?? "¿Bloquear a esta persona?", isPresented: $confirmar, titleVisibility: .visible) {
            Button("Bloquear y denunciar", role: .destructive) { accion(.bloquear) }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("La presentación desaparece, se cancela el café que tuvierais por ella y no os volveremos a presentar. Revisamos la denuncia; nadie sabrá que has sido tú.")
        }
    }
}
