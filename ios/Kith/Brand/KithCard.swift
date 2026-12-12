import SwiftUI

/// El modelo de la app suministra textos, fechas y acciones. No se piden datos de identidad.
struct KithCard: View {
    enum Kind {
        case proposal, ticket, memory, introduction

        var symbol: String {
            switch self {
            case .proposal: "AvatarCiego"
            case .ticket: "KithQuedadas"
            case .memory: "SelloKith"
            case .introduction: "KithRed"
            }
        }
        var label: LocalizedStringKey {
            switch self {
            case .proposal: "Propuesta"
            case .ticket: "Quedada"
            case .memory: "Encuentro verificado"
            case .introduction: "Presentación"
            }
        }
    }

    let kind: Kind
    let title: String
    let detail: String
    let context: String
    let actionTitle: String
    let action: () -> Void
    var headline: Font = .title2.bold()
    @Environment(\.accessibilityReduceTransparency) private var solid
    @ScaledMetric private var iconSize: CGFloat = 40
    private let sky = Color(red: 170/255, green: 216/255, blue: 1)
    private let night = Color(red: 3/255, green: 25/255, blue: 46/255)
    private let primaryBlue = Color(red: 17/255, green: 147/255, blue: 1)
    private let frame = RoundedRectangle(cornerRadius: 28, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(kind.symbol).resizable().scaledToFit()
                    .frame(width: iconSize, height: iconSize).accessibilityHidden(true)
                Text(kind.label).font(.subheadline.weight(.semibold))
            }.foregroundStyle(sky)
            Text(title).font(headline).accessibilityAddTraits(.isHeader)
            Text(detail).font(.body)
            if kind == .ticket {
                KithPerforation().stroke(sky.opacity(0.45), style: StrokeStyle(lineWidth: 1, dash: [4,5]))
                    .frame(height: 1).accessibilityHidden(true)
            }
            if !context.isEmpty { Text(context).font(.callout).foregroundStyle(sky) }
            Button(action: action) {
                Text(actionTitle).font(.headline).multilineTextAlignment(.center)
                    .padding(.horizontal, 12).padding(.vertical, 12)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundStyle(night).background(primaryBlue, in: Capsule())
            }.buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(22).foregroundStyle(.white)
        .background(night.opacity(solid ? 1 : 0.88), in: frame)
        .modifier(KithSurface(solid: solid))
        .overlay(frame.stroke(sky.opacity(0.26), lineWidth: 1))
        .accessibilityElement(children: .contain)
    }
}

private nonisolated struct KithPerforation: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private struct KithSurface: ViewModifier {
    let solid: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if solid {
            content
        } else if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: 28))
        } else {
            content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
    }
}
