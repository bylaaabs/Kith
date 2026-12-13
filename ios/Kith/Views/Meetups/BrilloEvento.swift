import SwiftUI

/// Borde de luz que recorre la tarjeta del evento en curso, despacio (una vuelta cada ~6 s) y con un resplandor que respira cada 4 s.
/// Con Reducir movimiento queda quieto: un borde claro fijo.
struct BrilloEvento: ViewModifier {
    var radio: CGFloat = Theme.cardRadius
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var vuelta = 0.0
    @State private var respira = false

    func body(content: Content) -> some View {
        let forma = RoundedRectangle(cornerRadius: radio, style: .continuous)
        content
            .overlay {
                if reduceMotion {
                    forma.strokeBorder(Color.white.opacity(0.55), lineWidth: 1.5)
                } else {
                    forma.strokeBorder(
                        AngularGradient(
                            stops: [
                                .init(color: .white.opacity(0.18), location: 0),
                                .init(color: .white.opacity(0.18), location: 0.55),
                                .init(color: Theme.cielo, location: 0.8),
                                .init(color: .white, location: 0.9),
                                .init(color: .white.opacity(0.18), location: 1),
                            ],
                            center: .center, angle: .degrees(vuelta)),
                        lineWidth: 1.8)
                }
            }
            .shadow(color: Theme.accent.opacity(reduceMotion ? 0.35 : (respira ? 0.55 : 0.22)), radius: respira ? 26 : 16, y: 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) { vuelta = 360 }
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) { respira = true }
            }
    }
}

extension View {
    func brilloEvento(radio: CGFloat = Theme.cardRadius) -> some View { modifier(BrilloEvento(radio: radio)) }
}
