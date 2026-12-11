import SwiftUI

/// Solo al veros en persona se revela quién es y la conexión pasa a contar.
struct ReveladoView: View {
    let quedada: Quedada
    let terminar: () -> Void

    @State private var visible = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(Tema.acento)
                .scaleEffect(visible ? 1 : 0.4)
                .opacity(visible ? 1 : 0)

            VStack(spacing: 6) {
                Text(quedada.perfil.nombre)
                    .font(.system(size: 44, weight: .heavy, design: .serif))
                Text(quedada.perfil.rol)
                    .font(.title3)
                    .foregroundStyle(Tema.suave)
            }
            .foregroundStyle(Tema.tinta)
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)

            Text("Conexión real: os habéis visto en \(quedada.local.nombre). Esta sí cuenta.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Tema.suave)
                .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 6) {
                Text("Para empezar")
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(Tema.acento)
                Text(quedada.perfil.primeraPregunta)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Tema.tinta)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.tarjeta, in: RoundedRectangle(cornerRadius: 18))
            .padding(.horizontal, 24)

            Spacer()
            Button(action: terminar) {
                Text("Volver al inicio").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 12)
        .background(Tema.fondo.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .sensoryFeedback(.success, trigger: visible)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15)) { visible = true }
        }
    }
}
