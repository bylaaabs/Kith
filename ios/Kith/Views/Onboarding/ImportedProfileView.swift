import SwiftUI

/// Perfil importado de Nova, antes de la entrevista.
struct ImportedProfileView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var aparecido = false
    /// Se acaba de entrar desde la bienvenida (no al reabrir la app con la sesión guardada).
    @State private var entrada = false
    /// Bloques de la tarjeta ya visibles, para la cascada.
    @State private var bloques = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            OnboardingProgress(step: 1)
                .entradaSuave(aparecido, orden: 0)
            Text("Tu perfil")
                .font(.kith(.largeTitle, .bold))
                .entradaSuave(aparecido, orden: 1)
            if let u = app.usuario {
                ProfileCard(usuario: u, revelados: bloques)
                    .entradaSuave(aparecido, orden: 2)
                Text(u.novaImportado
                     ? "Lo hemos importado de Nova para que tu agente te conozca sin formularios. Nadie lo ve hasta que os juntéis en persona."
                     : "No hemos encontrado tu perfil en Nova. Tu agente te preguntará lo necesario.")
                    .font(.kith(.callout))
                    .foregroundStyle(Theme.textSecondary)
                    .entradaSuave(aparecido, orden: 3)
            } else {
                ProgressView().frame(maxWidth: .infinity)
            }
            Spacer()
            Button("Hablar con mi agente") {
                Haptics.confirmarAhora()
                app.paso = .entrevista
            }
            .buttonStyle(SoftPressStyle(base: .kithPrimary))
            .entradaSuave(aparecido, orden: 4)
            Button("Volver") { app.cerrarSesion() }
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .foregroundStyle(Theme.textSecondary)
                .entradaSuave(aparecido, orden: 5)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .transicionPaso()
        .onAppear {
            aparecido = true
            if Haptics.vieneDeBienvenida {
                Haptics.vieneDeBienvenida = false
                entrada = true
            }
        }
        // Llega la sesión: éxito. Luego un tick muy suave por cada bloque del perfil que aparece.
        .sensoryFeedback(.success, trigger: entrada) { _, ahora in ahora }
        .sensoryFeedback(trigger: bloques) { antes, ahora in
            ahora > antes && !reduceMotion ? Haptics.bloquePerfil(ahora - 1) : nil
        }
        .task {
            if app.usuario == nil { app.usuario = await app.intentar { try await $0.yo() } }
        }
        .task(id: app.usuario?.id) { await cascada() }
    }

    private func cascada() async {
        guard let u = app.usuario, bloques == 0 else { return }
        let total = ProfileCard.numeroBloques(u)
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.3)) { bloques = total }
            return
        }
        // Deja respirar el "éxito" y la entrada de la tarjeta antes de rellenarla.
        try? await Task.sleep(for: .milliseconds(380))
        for i in 1...total {
            withAnimation(.spring(duration: 0.45, bounce: 0.15)) { bloques = i }
            try? await Task.sleep(for: .milliseconds(110))
        }
    }
}

struct OnboardingProgress: View {
    let step: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Capsule()
                    .fill(i <= step ? Theme.accent : Theme.surface2)
                    .frame(height: 4)
            }
        }
        .padding(.top, 8)
        .accessibilityLabel("Paso \(step + 1) de 3")
    }
}

/// Tarjeta del perfil (Nova) con busca / ofrece.
struct ProfileCard: View {
    let usuario: Usuario
    /// Cuántos bloques se ven (cabecera, busca, ofrece, cómo escribirte). Por defecto, todos.
    var revelados = Int.max
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func numeroBloques(_ u: Usuario) -> Int {
        1 + (u.busca.isEmpty ? 0 : 1) + (u.ofrece.isEmpty ? 0 : 1) + ((u.regla ?? "").isEmpty ? 0 : 1)
    }

    var body: some View {
        let iBusca = 1
        let iOfrece = iBusca + (usuario.busca.isEmpty ? 0 : 1)
        let iRegla = iOfrece + (usuario.ofrece.isEmpty ? 0 : 1)
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                PersonAvatar(nombre: usuario.nombre, fotoUrl: usuario.fotoUrl, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(usuario.nombre).font(.kith(.headline))
                    Text([usuario.puesto, usuario.empresa, usuario.ciudad].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.kith(.subheadline))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                if usuario.novaImportado {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Theme.accent)
                        .accessibilityLabel("Importado de Nova")
                }
            }
            .modifier(bloque(0))
            if !usuario.busca.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Busca").sectionLabel()
                    Text(usuario.busca.joined(separator: " · ")).font(.kith(.callout))
                }
                .modifier(bloque(iBusca))
            }
            if !usuario.ofrece.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ofrece").sectionLabel()
                    Text(usuario.ofrece.joined(separator: " · ")).font(.kith(.callout))
                }
                .modifier(bloque(iOfrece))
            }
            if let regla = usuario.regla, !regla.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cómo escribirte").sectionLabel()
                    Text(regla).font(.kith(.callout))
                }
                .modifier(bloque(iRegla))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCard()
    }

    /// Oculto sin cambiar el alto de la tarjeta, para que la cascada no la haga saltar.
    private func bloque(_ indice: Int) -> BloqueRevelado {
        BloqueRevelado(visible: indice < revelados, desplaza: !reduceMotion)
    }
}

private struct BloqueRevelado: ViewModifier {
    let visible: Bool
    let desplaza: Bool

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || !desplaza ? 0 : 6)
    }
}
