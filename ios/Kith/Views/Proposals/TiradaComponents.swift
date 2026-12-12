import SwiftUI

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
        .font(.kith(.footnote, .semibold))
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
                    .scaleEffect(pulso ? 1.65 : 1)
                    .opacity(pulso ? 0 : 0.45)
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) { pulso = true }
            }
            .accessibilityHidden(true)
    }
}

/// Tarjeta del sitio donde estás: cristal con borde blanco sobre el azul de Hoy, texto blanco y botón blanco con tinta noche.
struct EventHeroCard: View {
    let evento: Evento
    let onEntrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                LiveDot()
                Text(evento.nombre)
                    .font(.kithDisplay(18, .bold, relativeTo: .headline))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Text("\(evento.asistentes) aquí")
                    .font(.kithDato(13, .medium, relativeTo: .footnote))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .lineLimit(1)
                    .fixedSize()
            }
            Button("Ver quién hay", action: onEntrar)
                .buttonStyle(BotonBlancoKith())
        }
        .foregroundStyle(.white)
        .padding(14)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).strokeBorder(.white, lineWidth: 1.5))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Estás en \(evento.nombre), \(evento.asistentes) personas aquí")
    }
}

/// Fuera del radio: como mucho un chip discreto de cristal, en blanco, con su flecha.
struct EventChip: View {
    let evento: Evento
    let distancia: Double?

    var body: some View {
        HStack(spacing: 6) {
            Text(evento.nombre).lineLimit(1)
            if let distancia { Text("· \(Formato.distancia(km: distancia / 1000) ?? "")").foregroundStyle(Color.white.opacity(0.9)) }
            Image(systemName: "chevron.right").font(.kithTexto(12, .bold)).accessibilityHidden(true)
        }
        .font(.kithTexto(14, .semibold))
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .frame(minHeight: Theme.minTouch)
        .kithGlass(in: Capsule())
        .contentShape(.capsule)
    }
}
