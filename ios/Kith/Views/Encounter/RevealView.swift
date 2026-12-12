import SwiftUI

/// 06 Tap y revelado: nombre, foto, empresa y la pregunta para empezar.
struct RevealView: View {
    let conexion: Conexion
    let onSave: () -> Void
    @State private var revealed = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Conexión hecha")
                .font(.kith(.subheadline).weight(.semibold))
                .foregroundStyle(Theme.accent)
                .padding(.top, 24)
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 132)
                .padding(5)
                .overlay(Circle().strokeBorder(Theme.accent, lineWidth: 3))
                .blur(radius: revealed ? 0 : 24)
                .scaleEffect(revealed ? 1 : 0.6)
            VStack(spacing: 4) {
                Text(conexion.otra.nombre)
                    .font(.kith(.largeTitle).weight(.bold))
                    .multilineTextAlignment(.center)
                Text([conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.kith(.body))
                    .foregroundStyle(Theme.textSecondary)
            }
            .opacity(revealed ? 1 : 0)
            .offset(y: revealed ? 0 : 12)

            if let pregunta = conexion.pregunta {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Empieza por aquí").sectionLabel()
                    Text("«\(pregunta)»").font(.kith(.title3).weight(.semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .kithCard()
                .opacity(revealed ? 1 : 0)
            }

            HStack(spacing: 8) {
                InfoTile(systemImage: "mappin", text: conexion.donde)
                InfoTile(systemImage: "calendar", text: Formato.dia(conexion.cuando))
                InfoTile(systemImage: "checkmark.shield", text: "Verificado en persona")
            }
            .opacity(revealed ? 1 : 0)

            Spacer(minLength: 8)
            Button("Guardar en mi red", action: onSave)
                .buttonStyle(.kithPrimary)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .onAppear {
            withAnimation(.spring(duration: 0.9, bounce: 0.3).delay(0.1)) { revealed = true }
        }
        .accessibilityElement(children: .contain)
    }
}

private struct InfoTile: View {
    let systemImage: String
    let text: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage).foregroundStyle(Theme.textSecondary)
            Text(text)
                .font(.kith(.caption))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .padding(.horizontal, 6)
        .background(Theme.surface, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line))
        .accessibilityElement(children: .combine)
    }
}

/// Valoración privada de 2 toques: alimenta el emparejamiento, el otro no la ve.
struct RatingView: View {
    @Environment(AppModel.self) private var app
    let conexion: Conexion
    let onDone: () -> Void
    @State private var sent: Bool?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 72)
            Text("¿Os ha servido?")
                .font(.kith(.largeTitle).weight(.bold))
            Text("Es privado: \(conexion.otra.nombre.split(separator: " ").first.map(String.init) ?? "la otra persona") no lo verá. Sirve para afinar tus próximas propuestas.")
                .font(.kith(.callout))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 12) {
                Button("No") { Task { await valorar(false) } }
                    .buttonStyle(.kithSecondary)
                Button("Sí") { Task { await valorar(true) } }
                    .buttonStyle(.kithPrimary)
            }
            .disabled(sent != nil)
            .sensoryFeedback(.selection, trigger: sent)
            Spacer()
            Button("Más tarde", action: onDone)
                .frame(minHeight: Theme.minTouch)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
    }

    private func valorar(_ servido: Bool) async {
        sent = servido
        let id = conexion.id
        _ = await app.intentar { try await $0.valorar(conexion: id, servido: servido) }
        onDone()
    }
}
