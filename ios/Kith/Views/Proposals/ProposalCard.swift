import SwiftUI

/// Una propuesta de la tirada: visual y con poco texto. El porqué largo va en una hoja.
struct ProposalCard: View {
    let propuesta: Propuesta
    let busy: Bool
    /// Solo en modo demo: sello "Encontrado con Nova".
    var demo: Bool = false
    let onPorQue: () -> Void
    let onAnswer: (Bool) -> Void

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: 0) {
                arte.frame(minHeight: 48, maxHeight: .infinity)
                contenido
                pie
            }
            VStack(spacing: 0) {
                arte.frame(height: 48)
                ScrollView { contenido }.scrollBounceBehavior(.basedOnSize)
                pie
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: 28))
        .clipShape(.rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.line))
    }

    private var arte: some View {
        BlindArt(semilla: propuesta.id)
            .overlay(alignment: .leading) {
                Image(systemName: "eye.slash")
                    .font(.kith(.footnote, .semibold))
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial, in: .circle)
                    .padding(.leading, 14)
                    .accessibilityLabel("A ciegas: sin foto ni nombre")
            }
            .overlay(alignment: .trailing) {
                Button(action: onPorQue) {
                    Label("Por qué", systemImage: "text.quote")
                        .font(.kith(.subheadline, .semibold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 36)
                        .background(.ultraThinMaterial, in: .capsule)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 8)
            }
            .clipped()
    }

    private var pie: some View {
        acciones
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .padding(.top, 4)
    }

    private var contenido: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(propuesta.otro.rol)
                    .font(.kith(.title2, .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitulo)
                    .font(.kith(.subheadline))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                if demo && propuesta.origen == "nova" { SelloEncontradoConNova().padding(.top, 6) }
            }

            if let mutuo = propuesta.encajeMutuo, let a = propuesta.encajeParaTi, let b = propuesta.encajeParaElOtro {
                HStack(spacing: 18) {
                    EncajeRing(paraTi: a, paraElOtro: b, mutuo: mutuo, size: 92)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ganáis los dos").font(.kith(.headline))
                        leyenda("Para ti", a, Theme.accent)
                        leyenda("Para la otra persona", b, Theme.accentAlt)
                    }
                    Spacer(minLength: 0)
                }
            } else {
                Text(propuesta.porqueParaTi)
                    .font(.kith(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(3)
            }

            aportes("Te aporta", propuesta.teAporta, Theme.accent)
            aportes("Le aportas", propuesta.leAportas, Theme.accentAlt)
        }
        .padding([.horizontal, .top], 20)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var subtitulo: String {
        [propuesta.otro.nivel, Formato.distancia(km: propuesta.otro.distanciaKm)]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func leyenda(_ titulo: String, _ valor: Int, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(titulo).font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary)
            Text("\(valor) %").font(.kith(.subheadline, .semibold)).monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func aportes(_ titulo: String, _ lista: [String]?, _ color: Color) -> some View {
        if let lista, !lista.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(titulo).font(.kith(.caption, .semibold)).textCase(.uppercase).foregroundStyle(Theme.textSecondary)
                let chips = HStack(spacing: 8) {
                    ForEach(lista.prefix(3), id: \.self) { AporteChip(texto: $0, color: color) }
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
                        .frame(width: 56, height: 56)
                        .background(Theme.surface2, in: .circle)
                        .overlay(Circle().strokeBorder(Theme.line))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Pasar")
                Button { onAnswer(true) } label: {
                    if busy {
                        ProgressView().tint(Theme.onAccent)
                    } else {
                        Label("Quiero conocerte", systemImage: "cup.and.saucer.fill")
                    }
                }
                .buttonStyle(.kithPrimary)
                .frame(height: 56)
            }
            .disabled(busy)
        case .aceptada:
            Label("Le has dicho que sí. Te avisamos si también quiere.", systemImage: "hourglass")
                .font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        case .match, .pasada, .caducada:
            EmptyView()
        }
    }
}

/// Hoja "Por qué": los dos porqués y la pregunta para romper el hielo.
struct PorQueSheet: View {
    let propuesta: Propuesta
    var demo: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(propuesta.otro.rol).font(.kith(.title3, .bold))
                bloque("Por qué te conviene", propuesta.porqueParaTi, "arrow.down.left", Theme.accent)
                bloque("Por qué le convienes", propuesta.porqueParaElOtro, "arrow.up.right", Theme.accentAlt)
                if demo, let cita = propuesta.citas.first(where: { $0.delOtro == true && $0.verificada == true }) {
                    CitaVerificadaView(texto: cita.texto)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Para romper el hielo").font(.kith(.caption, .semibold)).textCase(.uppercase).foregroundStyle(Theme.textSecondary)
                    Text("«\(propuesta.pregunta)»")
                        .font(.kith(.title3, .medium))
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface2, in: .rect(cornerRadius: Theme.cornerRadius))
                }
            }
            .padding(Theme.margin)
            .padding(.top, 8)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.surface)
    }

    private func bloque(_ titulo: String, _ texto: String, _ icono: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(titulo, systemImage: icono)
                .font(.kith(.caption, .semibold)).textCase(.uppercase).foregroundStyle(color)
            Text(texto).font(.kith(.body))
        }
    }
}
