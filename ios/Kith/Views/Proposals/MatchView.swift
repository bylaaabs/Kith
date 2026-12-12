import SwiftUI

/// Pantalla completa de match: las dos gotas del logo se funden en el símbolo de Kith.
/// Kith ya trae sitio y hora: Aceptar los confirma por tu parte y Cambiar abre el selector de siempre.
/// Se celebra una vez por propuesta; al volver a abrirla, ya está en su estado final.
struct MatchView: View {
    let propuesta: Propuesta
    /// Abre la quedada (después de aceptar, o si aún no hay propuesta de Kith).
    let onElegir: () -> Void
    var onCambiar: (() -> Void)?
    let onCerrar: () -> Void

    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var juntos = false
    @State private var fundidas = false
    @State private var choque = 0
    @State private var texto = false
    @State private var botones = false
    @State private var quedada: Quedada?
    @State private var ocupado = false
    /// Ids ya celebrados (separados por comas).
    @AppStorage("kith.celebrados") private var celebrados = ""

    private var propuestaKith: Quedada? {
        guard let q = quedada, q.estado == .propuesta, q.propuestaPorKith else { return nil }
        return q
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 12)
            Fusion(t: juntos ? 1 : 0, fundidas: fundidas, choque: choque, celebrar: !reduceMotion && !voiceOver)
                .frame(height: 140)
                .accessibilityHidden(true)

            VStack(spacing: 10) {
                Text("Es mutuo.")
                    .font(.kithDisplay(40, .heavy, relativeTo: .largeTitle))
                    .accessibilityAddTraits(.isHeader)
                Text(propuesta.otro.rol)
                    .font(.kithDisplay(20, .bold, relativeTo: .title3))
                    .lineLimit(2)
                Text(propuestaKith == nil
                     ? "También quiere ese café. Elige sitio y hora."
                     : "También quiere ese café. Kith ya os ha buscado sitio.")
                    .font(.kithTexto(17, .semibold))
                    .contentTransition(.opacity)
                Text("Al juntar los iPhone sabréis quién es.")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.tintaSuave)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .opacity(texto ? 1 : 0)
            .offset(y: texto || reduceMotion ? 0 : 8)
            Spacer(minLength: 12)
            VStack(spacing: 12) {
                if let q = propuestaKith {
                    PropuestaKithCard(quedada: q, ocupado: ocupado, onAceptar: { Task { await aceptar(q) } },
                                      onCambiar: onCambiar ?? onElegir)
                    if q.yoAcepto == true {
                        Button("Ver la quedada", action: onElegir).buttonStyle(.kithBlanco)
                    }
                } else {
                    Button("Elegir sitio y hora", action: onElegir)
                        .buttonStyle(.kithBlanco)
                }
                Button(action: onCerrar) {
                    Text("Más tarde")
                        .font(.kithTexto(17, .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                        .contentShape(.rect)
                }
                .buttonStyle(.softPlain)
            }
            .opacity(botones ? 1 : 0)
            .offset(y: botones || reduceMotion ? 0 : 8)
        }
        .foregroundStyle(Theme.tinta)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .kithFondo(.match)
        .sensoryFeedback(Haptics.pico, trigger: choque)
        .animation(.smooth, value: quedada)
        .task {
            guard let id = propuesta.quedadaId else { return }
            quedada = await app.intentar(silencioso: true) { try await $0.quedada(id: id) }
        }
        .task { await coreografia() }
    }

    /// Las gotas se juntan; al tocarse (0,52 s) vibra y aparece el símbolo; el texto a 0,65 s y los botones a 0,85 s.
    private func coreografia() async {
        var vistos = Set(celebrados.split(separator: ",").map(String.init))
        let yaCelebrado = vistos.contains(propuesta.id)
        if !yaCelebrado {
            vistos.insert(propuesta.id)
            celebrados = vistos.sorted().joined(separator: ",")
            AccessibilityNotification.Announcement("Es mutuo. \(propuesta.otro.rol) también quiere ese café.").post()
        }
        if yaCelebrado || reduceMotion || voiceOver {
            withAnimation(yaCelebrado ? nil : Theme.Motion.fundido) {
                juntos = true; fundidas = true; texto = true; botones = true
            }
            if !yaCelebrado { choque += 1 }
            return
        }
        try? await Task.sleep(for: .seconds(0.15))
        withAnimation(.spring(duration: 0.6, bounce: 0.3)) { juntos = true }
        try? await Task.sleep(for: .seconds(0.52))
        choque += 1
        withAnimation(Theme.Motion.pico) { fundidas = true }
        try? await Task.sleep(for: .seconds(0.13))
        withAnimation(Theme.Motion.linea) { texto = true }
        try? await Task.sleep(for: .seconds(0.2))
        withAnimation(Theme.Motion.linea) { botones = true }
    }

    private func aceptar(_ q: Quedada) async {
        ocupado = true
        defer { ocupado = false }
        guard let nueva = await app.intentar({ try await $0.confirmar(quedada: q.id) }) else { return }
        quedada = nueva
        // Confirmada (el otro ya había aceptado): a la quedada, donde está "Añadir al Calendario".
        if nueva.estado == .confirmada { onElegir() }
    }
}

/// Dos gotas blancas que se acercan y se funden (metaball: desenfoque + umbral) en el símbolo de Kith,
/// con dos ondas y una ráfaga corta de burbujas blancas al tocarse.
private struct Fusion: View, Animatable {
    var t: Double
    let fundidas: Bool
    let choque: Int
    /// Ondas y burbujas: no con «Reducir movimiento» ni VoiceOver.
    let celebrar: Bool

    var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    var body: some View {
        ZStack {
            Canvas { ctx, size in
                ctx.addFilter(.alphaThreshold(min: 0.5, color: .white))
                ctx.addFilter(.blur(radius: 10))
                ctx.drawLayer { capa in
                    let dx = 130 * (1 - t) + 10
                    let centro = CGPoint(x: size.width / 2, y: size.height / 2)
                    if let a = ctx.resolveSymbol(id: 0) { capa.draw(a, at: CGPoint(x: centro.x - dx, y: centro.y)) }
                    if let b = ctx.resolveSymbol(id: 1) { capa.draw(b, at: CGPoint(x: centro.x + dx, y: centro.y)) }
                }
            } symbols: {
                GotaKith().fill(.white).frame(width: 56, height: 72).tag(0)
                GotaKith().fill(.white).frame(width: 56, height: 72).scaleEffect(x: -1).tag(1)
            }
            .opacity(fundidas ? 0 : 1)

            KithArtwork(mark: .symbol)
                .fill(.white)
                .frame(width: 96, height: 102)
                .scaleEffect(fundidas ? 1 : 1.15)
                .opacity(fundidas ? 1 : 0)

            if celebrar && choque > 0 {
                Ondas().allowsHitTesting(false)
                Rafaga().allowsHitTesting(false)
            }
        }
    }
}

/// Dos anillos blancos que se abren desde el centro; el segundo, 0,15 s después.
private struct Ondas: View {
    @State private var abiertas = false

    var body: some View {
        ZStack {
            ForEach(0..<2, id: \.self) { i in
                Circle()
                    .stroke(.white, lineWidth: 2)
                    .frame(width: 110, height: 110)
                    .scaleEffect(abiertas ? 2.2 : 0.6)
                    .opacity(abiertas ? 0 : 0.8)
                    .animation(.easeOut(duration: 0.9).delay(Double(i) * 0.15), value: abiertas)
            }
        }
        .onAppear { abiertas = true }
    }
}

/// Diez burbujas blancas que suben y se apagan en 1,1 s. Una sola vez, sin colores de confeti.
private struct Rafaga: View {
    @State private var inicio = Date.now

    private struct Burbuja {
        let tamano, opacidad, subida, deriva, retraso: Double
    }

    private static let burbujas: [Burbuja] = (0..<10).map { i in
        let s = Double(i)
        func r(_ k: Double) -> Double { (sin(s * 12.9898 + k * 78.233) * 43758.5453).truncatingRemainder(dividingBy: 1).magnitude }
        return Burbuja(tamano: 6 + 8 * r(1), opacidad: 0.5 + 0.4 * r(2), subida: 120 + 80 * r(3),
                       deriva: -40 + 80 * r(4), retraso: 0.12 * r(5))
    }

    var body: some View {
        TimelineView(.animation(paused: Date.now.timeIntervalSince(inicio) > 1.3)) { tick in
            Canvas { ctx, size in
                let pasado = tick.date.timeIntervalSince(inicio)
                for b in Self.burbujas {
                    let u = min(max((pasado - b.retraso) / 1.1, 0), 1)
                    guard u > 0, u < 1 else { continue }
                    let sube = 1 - pow(1 - u, 3)
                    let x = size.width / 2 + b.deriva * sube
                    let y = size.height / 2 - b.subida * sube
                    let rect = CGRect(x: x - b.tamano / 2, y: y - b.tamano / 2, width: b.tamano, height: b.tamano)
                    ctx.opacity = b.opacidad * (1 - u)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.white))
                }
            }
        }
        .frame(height: 400)
    }
}

/// Hoja que salta una vez al entrar en la geocerca del evento.
struct EventoAvisoSheet: View {
    let evento: Evento
    let onEntrar: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "mappin.and.ellipse")
                .font(.kith(.title, .semibold))
                .frame(width: 76, height: 76)
                .kithCristal(in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text("Estás en \(evento.nombre)")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 8) {
                    LiveDot()
                    Text("\(evento.asistentes) personas aquí")
                }
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.tintaSuave)
            }
            Text("Agita a la vez que alguien. Te decimos por qué os conviene un café.")
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Theme.tintaSuave)
                .multilineTextAlignment(.center)
            Button("Ver quién hay", action: onEntrar)
                .buttonStyle(.kithBlanco)
        }
        .foregroundStyle(Theme.tinta)
        .padding(Theme.margin)
        .padding(.top, 12)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground { FondoKith(fondo: .faro) }
    }
}
