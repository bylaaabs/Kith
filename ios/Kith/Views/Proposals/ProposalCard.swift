import SwiftUI

/// Sin porcentajes: el porqué va en una línea y sin scroll. Entero, en la hoja de "Ver el porqué".
struct ProposalCard: View {
    let propuesta: Propuesta
    let busy: Bool
    let onPorQue: () -> Void
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(spacing: 16) {
            carta
                .padding(.bottom, 20)
                .background(.white, in: .rect(cornerRadius: Theme.cardRadius))
                .shadow(color: Theme.noche.opacity(0.12), radius: 16, y: 8)
            acciones
        }
    }

    private var carta: some View {
        VStack(alignment: .leading, spacing: 14) {
            if propuesta.teLoPide == true {
                // Solicitud: esta persona ya ha dicho que sí. Basta con tu sí para quedar.
                Label("Te ha pedido un café", systemImage: "cup.and.saucer.fill")
                    .font(.kithTexto(15, .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Theme.noche, in: Capsule())
                    .accessibilityAddTraits(.isHeader)
            }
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
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.noche)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            aportes("Te aporta", propuesta.teAporta)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nivel y distancia, como en la build 135. Su ciudad no: antes del café, lo mínimo (decisión 3b).
    private var subtitulo: String {
        [propuesta.otro.nivel, Formato.distancia(km: propuesta.otro.distanciaKm)]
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
                .accessibilityLabel("Ahora no")
                .accessibilityHint("Puedes deshacerlo unos segundos después")
                Button { onAnswer(true) } label: {
                    if busy {
                        ProgressView().tint(Theme.noche)
                    } else {
                        Label("Quiero conocerte", systemImage: "cup.and.saucer.fill")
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

/// Hoja del porqué: arriba la pregunta para romper el hielo; debajo los dos porqués y la frase literal si la hay.
struct PorQueSheet: View {
    let propuesta: Propuesta
    var demo: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Lo primero que ves: la pregunta para romper el hielo, lista para usar.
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
                // v1.5: cómo ha llegado el motor a esta persona y cuánto ha decidido Nova (con el Con/Sin Nova).
                BotonTrazaNova(propuestaId: propuesta.id)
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
