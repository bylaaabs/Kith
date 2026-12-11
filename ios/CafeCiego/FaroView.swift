import SwiftUI

/// En el local, las dos pantallas se ponen del mismo color y laten. Buscas la tuya.
/// Más adelante: flecha y distancia con NearbyInteraction (iPhone 11 o posterior).
struct FaroView: View {
    let quedada: Quedada
    let nosHemosVisto: () -> Void

    @State private var latido = false

    var body: some View {
        ZStack {
            quedada.colorFaro.color
                .opacity(latido ? 1 : 0.55)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: latido)

            VStack(spacing: 18) {
                Spacer()
                Text("Busca la pantalla \(quedada.colorFaro.nombre)")
                    .font(.system(size: 34, weight: .heavy, design: .serif))
                    .multilineTextAlignment(.center)
                Text("\(quedada.local.nombre) · \(quedada.hora)")
                    .font(.headline)
                    .opacity(0.85)
                Spacer()
                Button(action: nosHemosVisto) {
                    Text("Nos hemos visto")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.white, in: Capsule())
                        .foregroundStyle(quedada.colorFaro.color)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .foregroundStyle(.white)
            .padding(24)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sensoryFeedback(.impact(weight: .heavy), trigger: latido)
        .onAppear { latido = true }
    }
}
