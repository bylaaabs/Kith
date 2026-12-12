import SwiftUI

/// "Avatar a ciegas": aura generativa única por propuesta (determinista a partir del id). Nada de fotos.
struct BlindArt: View {
    let semilla: String

    private var valores: [Double] {
        var h: UInt64 = 1469598103934665603
        for b in semilla.utf8 { h = (h ^ UInt64(b)) &* 1099511628211 }
        return (0..<12).map { i in
            h = h &* 6364136223846793005 &+ 1442695040888963407 &+ UInt64(i)
            return Double((h >> 33) % 10_000) / 10_000
        }
    }

    var body: some View {
        let v = valores
        let paleta = Theme.blindPalette
        let base = paleta[Int(v[0] * Double(paleta.count)) % paleta.count]
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(base.opacity(0.7)))
            ctx.addFilter(.blur(radius: min(size.width, size.height) * 0.16))
            for i in 0..<4 {
                let color = paleta[Int(v[i + 1] * Double(paleta.count)) % paleta.count]
                let r = min(size.width, size.height) * (0.45 + v[i + 5] * 0.45)
                let c = CGPoint(x: size.width * v[(i + 2) % 12], y: size.height * v[(i + 7) % 12])
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - r / 2, y: c.y - r / 2, width: r * (1 + v[i] * 0.6), height: r)),
                         with: .color(color.opacity(0.9)))
            }
        }
        .background(Theme.surface2)
        .accessibilityHidden(true)
    }
}

/// Anillo de encaje mutuo: arco exterior = lo que tú ganas, interior = lo que gana la otra persona.
struct EncajeRing: View {
    let paraTi: Int
    let paraElOtro: Int
    let mutuo: Int
    var size: CGFloat = 104

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progreso: Double = 0

    var body: some View {
        let grosor = size * 0.085
        ZStack {
            arco(valor: Double(paraTi) / 100, color: Theme.accent, inset: 0, grosor: grosor)
            arco(valor: Double(paraElOtro) / 100, color: Theme.accentAlt, inset: grosor * 1.6, grosor: grosor)
            VStack(spacing: -2) {
                Text("\(mutuo)")
                    .font(.kith(size: size * 0.3, weight: .bold))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text("%").font(.kith(.caption2).weight(.semibold)).foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            if reduceMotion { progreso = 1 } else { withAnimation(.spring(duration: 1.1, bounce: 0.2).delay(0.15)) { progreso = 1 } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Encaje mutuo \(mutuo) por ciento. Tú ganas \(paraTi), la otra persona \(paraElOtro).")
    }

    private func arco(valor: Double, color: Color, inset: CGFloat, grosor: CGFloat) -> some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: grosor)
            Circle()
                .trim(from: 0, to: valor * progreso)
                .stroke(color, style: StrokeStyle(lineWidth: grosor, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(inset + grosor / 2)
    }
}

/// Chip corto con icono SF Symbol elegido por la etiqueta.
struct AporteChip: View {
    let texto: String
    var color: Color = Theme.accent

    var body: some View {
        Label {
            Text(texto).lineLimit(1)
        } icon: {
            Image(systemName: Self.icono(texto)).foregroundStyle(color)
        }
        .font(.kith(.footnote).weight(.semibold))
        .padding(.horizontal, 11)
        .frame(minHeight: 32)
        .background(color.opacity(0.14), in: .capsule)
    }

    private static let iconos: [(String, String)] = [
        ("mentor", "graduationcap"), ("trabajo", "briefcase"), ("talento", "person.badge.plus"),
        ("entrevista", "bubble.left.and.bubble.right"), ("cv", "doc.text.magnifyingglass"), ("contacto", "person.2"),
        ("inversi", "eurosign.circle"), ("startup", "lightbulb"), ("salto", "arrow.up.forward"), ("cliente", "cart"),
        ("partner", "link"), ("cofundador", "person.2.circle"), ("aprender", "books.vertical"), ("público", "building.columns.circle"), ("sector", "arrow.triangle.swap"), ("ciudad", "mappin.and.ellipse"),
        ("internacional", "globe.europe.africa"), ("aquí", "mappin.and.ellipse"),
        ("liderar", "person.3"), ("como tú", "figure.2"), ("mirada", "eye"), ("visibilidad", "megaphone"),
        ("feedback", "text.bubble"), ("piloto", "testtube.2"), ("research", "magnifyingglass"), ("onboarding", "hand.wave"),
        ("dashboard", "chart.bar.xaxis"), ("marketplace", "storefront"),
        ("tecnolog", "chevron.left.forwardslash.chevron.right"), ("datos", "cpu"), ("producto", "cube"),
        ("diseño", "paintpalette"), ("marketing", "chart.line.uptrend.xyaxis"), ("ventas", "banknote"),
        ("finanzas", "building.columns"), ("derecho", "scroll"), ("personas", "person.crop.rectangle.stack"),
        ("salud", "heart.text.square"), ("educación", "book"), ("industria", "bolt"), ("logística", "shippingbox"),
        ("turismo", "fork.knife"), ("cultura", "film"), ("inmobiliaria", "building.2"), ("agro", "leaf"),
        ("investigación", "flask"), ("retail", "bag"),
    ]

    static func icono(_ texto: String) -> String {
        let t = texto.lowercased()
        return iconos.first { t.contains($0.0) }?.1 ?? "sparkle"
    }
}

/// Punto "en directo" con pulso (quieto con Reduce Motion).
struct LiveDot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulso = false

    var body: some View {
        Circle()
            .fill(.white)
            .frame(width: 8, height: 8)
            .background {
                Circle().fill(.white.opacity(0.5))
                    .scaleEffect(pulso ? 2.6 : 1)
                    .opacity(pulso ? 0 : 0.8)
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulso = true }
            }
            .accessibilityHidden(true)
    }
}

/// Tarjeta héroe del evento: solo aparece si estás dentro de la geocerca. Misma pantalla, va primero.
struct EventHeroCard: View {
    let evento: Evento
    let onEntrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                LiveDot()
                Text(evento.nombre)
                    .font(.kith(.headline))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Label("\(evento.asistentes) aquí", systemImage: "person.2.fill")
                    .font(.kith(.caption).weight(.semibold))
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.white.opacity(0.18), in: .capsule)
            }
            Button(action: onEntrar) {
                Label("Agita para descubrir", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.kith(.headline))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(Theme.onAccent)
                    .background(.white, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.white)
        .padding(14)
        .background(
            LinearGradient(colors: [Theme.accent, Theme.accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: Theme.cardRadius))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Estás en \(evento.nombre), \(evento.asistentes) personas aquí")
    }
}

/// Fuera del radio: como mucho un chip discreto.
struct EventChip: View {
    let evento: Evento
    let distancia: Double?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "mappin.and.ellipse").foregroundStyle(Theme.accent)
            Text(evento.nombre).lineLimit(1)
            if let distancia { Text("· \(Formato.distancia(km: distancia / 1000) ?? "")").foregroundStyle(Theme.textSecondary) }
        }
        .font(.kith(.footnote).weight(.medium))
        .padding(.horizontal, 12)
        .frame(minHeight: 32)
        .background(Theme.surface, in: .capsule)
    }
}

/// Indicador de página "1 de 3" con puntos.
struct PageIndicator: View {
    let actual: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i == actual ? Theme.accent : Theme.line)
                    .frame(width: i == actual ? 18 : 6, height: 6)
            }
        }
        .animation(.snappy, value: actual)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(actual + 1) de \(total)")
    }
}
