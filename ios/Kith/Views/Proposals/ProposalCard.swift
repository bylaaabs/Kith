import SwiftUI

/// Una propuesta de la tirada: la carta dentro de un sobre abierto, con el sello de Poso.
/// Sin porcentajes: el porqué va en una frase. El porqué largo va en una hoja.
struct ProposalCard: View {
    let propuesta: Propuesta
    let busy: Bool
    let onPorQue: () -> Void
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(spacing: 16) {
            SobreCarta(selloAplastado: busy) { carta }
            acciones
        }
    }

    private var carta: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(propuesta.otro.rol)
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .foregroundStyle(Theme.noche)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                if !subtitulo.isEmpty {
                    Text(subtitulo).font(.kithTexto(15)).foregroundStyle(Theme.pizarra).lineLimit(1)
                }
                ComunidadChip(comunidad: propuesta.comunidadVisible).padding(.top, 6)
            }

            ConTapado()

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Os juntamos porque").font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
                    Spacer(minLength: 8)
                    Button(action: onPorQue) {
                        Text("Ver el porqué")
                            .font(.kithTexto(14, .semibold))
                            .foregroundStyle(Theme.azul700)
                            .frame(minHeight: Theme.minTouch)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.softPlain)
                    .accessibilityIdentifier("porque")
                }
                .padding(.vertical, -10)
                Text(propuesta.porqueParaTi)
                    .font(.kithDisplay(18, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.noche)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            aportes("Te aporta", propuesta.teAporta)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nivel y, si vivís en la misma ciudad, la distancia; si no, su ciudad.
    private var subtitulo: String {
        [propuesta.otro.nivel, Formato.distancia(km: propuesta.otro.distanciaKm) ?? propuesta.otro.ciudad]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    @ViewBuilder
    private func aportes(_ titulo: String, _ lista: [String]?) -> some View {
        if let lista, !lista.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(titulo).font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
                let chips = HStack(spacing: 8) {
                    ForEach(lista.prefix(3), id: \.self) { AporteTexto(texto: $0) }
                }
                ViewThatFits(in: .horizontal) {
                    chips
                    ScrollView(.horizontal) { chips.padding(.trailing, 24) }
                        .scrollIndicators(.hidden)
                        .mask(LinearGradient(stops: [.init(color: .black, location: 0.85), .init(color: .clear, location: 1)],
                                             startPoint: .leading, endPoint: .trailing))
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var acciones: some View {
        switch propuesta.estado {
        case .pendiente:
            HStack(spacing: 12) {
                Button { onAnswer(false) } label: {
                    Image(systemName: "xmark")
                        .font(.kith(.title3, .bold))
                        .foregroundStyle(Theme.noche)
                        .frame(width: 56, height: 56)
                        .background(Color.white, in: .circle)
                        .shadow(color: Theme.noche.opacity(0.18), radius: 14, y: 6)
                }
                .buttonStyle(.softPlain)
                .accessibilityLabel("Pasar")
                .accessibilityHint("Puedes deshacerlo unos segundos después")
                Button { onAnswer(true) } label: {
                    if busy {
                        ProgressView().tint(Theme.noche)
                    } else {
                        Label("Aceptar el café", systemImage: "cup.and.saucer.fill")
                    }
                }
                .buttonStyle(BotonBlancoKith())
                .frame(height: 56)
                .accessibilityIdentifier("aceptar")
            }
            .disabled(busy)
        case .aceptada:
            Label("Has dicho que sí. Si la otra persona también, lo verás aquí al momento.", systemImage: "checkmark.circle.fill")
                .font(.kithTexto(16, .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        case .match, .pasada, .caducada:
            EmptyView()
        }
    }
}

/// Chip de texto: lo que te aporta y lo que aportas, sin iconos.
private struct AporteTexto: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.kithTexto(14, .semibold))
            .foregroundStyle(Theme.noche)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minHeight: 32)
            .background(Theme.hielo, in: .capsule)
    }
}

/// Sobre abierto sobre fondo azul: forro azul hondo, la carta dentro y el frente blanco con el sello de Poso.
/// La carta sube al aparecer (solo transform). Con «Reducir movimiento» está ya en su sitio.
struct SobreCarta<Carta: View>: View {
    var selloAplastado = false
    @ViewBuilder var carta: () -> Carta

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dentro = false

    private let solapa: CGFloat = 52
    private let bolsillo: CGFloat = 92

    var body: some View {
        ZStack(alignment: .top) {
            SolapaAbierta().fill(Theme.azul700).frame(height: solapa)
            RoundedRectangle(cornerRadius: 20).fill(Theme.azul700).padding(.top, solapa - 1)
            ScrollView {
                carta().padding(.bottom, bolsillo + 8)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .background(Color.white, in: .rect(cornerRadius: 14))
            .padding(.horizontal, 12)
            .padding(.top, solapa + 8)
            .offset(y: dentro || reduceMotion ? 0 : 9)
            .clipShape(Rectangle())
            frente
        }
        .onAppear {
            guard !dentro else { return }
            withAnimation(.easeInOut(duration: 1.15).delay(0.1)) { dentro = true }
        }
    }

    private var frente: some View {
        ZStack(alignment: .top) {
            FrenteSobre(corte: 0.42).fill(Color.white)
            BordeV(corte: 0.42).stroke(Theme.cielo, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            PosoView(size: 64)
                .scaleEffect(selloAplastado ? 0.9 : 1)
                .animation(.spring(duration: 0.3, bounce: 0.35), value: selloAplastado)
                .offset(y: bolsillo * 0.42 - 32)
        }
        .frame(height: bolsillo)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }

    nonisolated private struct SolapaAbierta: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.width * 0.02, y: r.height))
            p.addLine(to: CGPoint(x: r.width * 0.5, y: 0))
            p.addLine(to: CGPoint(x: r.width * 0.98, y: r.height))
            p.closeSubpath()
            return p
        }
    }

    /// Frente del sobre: borde de arriba en V, esquinas de abajo redondas.
    nonisolated private struct FrenteSobre: Shape {
        var corte: CGFloat
        func path(in r: CGRect) -> Path {
            let radio: CGFloat = 20
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.minY))
            p.addLine(to: CGPoint(x: r.midX, y: r.minY + r.height * corte))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - radio))
            p.addArc(center: CGPoint(x: r.maxX - radio, y: r.maxY - radio), radius: radio, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
            p.addLine(to: CGPoint(x: r.minX + radio, y: r.maxY))
            p.addArc(center: CGPoint(x: r.minX + radio, y: r.maxY - radio), radius: radio, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
            p.closeSubpath()
            return p
        }
    }

    nonisolated private struct BordeV: Shape {
        var corte: CGFloat
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX + 2, y: r.minY + 1))
            p.addLine(to: CGPoint(x: r.midX, y: r.minY + r.height * corte))
            p.addLine(to: CGPoint(x: r.maxX - 2, y: r.minY + 1))
            return p
        }
    }
}

/// Hoja del porqué: los dos porqués, la frase literal si la hay y la pregunta para romper el hielo.
struct PorQueSheet: View {
    let propuesta: Propuesta
    var demo: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Os juntamos porque").font(.kithTexto(14, .medium)).foregroundStyle(Theme.pizarra)
                    Text(propuesta.otro.rol).font(.kithDisplay(24, .heavy, relativeTo: .title2)).foregroundStyle(Theme.noche)
                }
                if demo, let cita = propuesta.citas.first(where: { $0.delOtro == true && $0.verificada == true }) {
                    CitaVerificadaView(texto: cita.texto)
                }
                bloque("Para ti", propuesta.porqueParaTi)
                bloque("Para la otra persona", propuesta.porqueParaElOtro)
                if let t = propuesta.teAporta, !t.isEmpty { bloque("Te aporta", t.joined(separator: " · ")) }
                if let l = propuesta.leAportas, !l.isEmpty { bloque("Le aportas", l.joined(separator: " · ")) }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Para romper el hielo").font(.kithTexto(14, .medium)).foregroundStyle(.white.opacity(0.9))
                    Text("«\(propuesta.pregunta)»")
                        .font(.kithDisplay(18, .bold, relativeTo: .headline))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.azul700, in: .rect(cornerRadius: Theme.cornerRadius))
            }
            .padding(Theme.margin)
            .padding(.top, 8)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.niebla)
    }

    private func bloque(_ titulo: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo).font(.kithDisplay(17, .bold, relativeTo: .headline)).foregroundStyle(Theme.noche)
            Text(texto).font(.kithTexto(16)).foregroundStyle(Theme.noche).fixedSize(horizontal: false, vertical: true)
        }
    }
}
