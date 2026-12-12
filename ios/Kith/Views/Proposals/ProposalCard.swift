import SwiftUI

/// Una propuesta de la tirada: visual y con poco texto. El porqué largo va en una hoja.
struct ProposalCard: View {
    let propuesta: Propuesta
    let busy: Bool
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
                    .font(.footnote.weight(.semibold))
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial, in: .circle)
                    .padding(.leading, 14)
                    .accessibilityLabel("A ciegas: sin foto ni nombre")
            }
            .clipped()
    }

    private var pie: some View {
        acciones
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .padding(.top, 4)
    }

    /// Antes del café solo se ve una frase: por qué os juntamos. Ni rol, ni nivel, ni sector (decisiones-app.md, 3b).
    private var contenido: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Por qué os juntamos")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(Theme.accent)
            Text(propuesta.porqueParaTi)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text("Quién es, cuando juntéis los iPhone.")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding([.horizontal, .top], 20)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var acciones: some View {
        switch propuesta.estado {
        case .pendiente:
            HStack(spacing: 12) {
                Button { onAnswer(false) } label: {
                    Image(systemName: "xmark")
                        .font(.title3.weight(.bold))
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
                .font(.callout).foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        case .match, .pasada, .caducada:
            EmptyView()
        }
    }
}

