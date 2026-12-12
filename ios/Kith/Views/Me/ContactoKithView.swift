import SwiftUI

/// Tu contacto para tus kith (opcional): LinkedIn y/o correo. Solo lo ven las personas con las que ya hiciste tap,
/// en su ficha de Tus kith. Antes del café nadie lo ve.
struct ContactoKithView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var linkedin = ""
    @State private var email = ""
    @State private var guardando = false
    @State private var fallo: String?
    @State private var guardado = 0
    @FocusState private var foco: Campo?

    private enum Campo { case linkedin, email }

    private var original: Contacto { app.usuario?.contacto ?? Contacto() }
    private var cambiado: Bool {
        linkedin.trimmingCharacters(in: .whitespaces) != (original.linkedin ?? "")
            || email.trimmingCharacters(in: .whitespaces).lowercased() != (original.email ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tu contacto")
                        .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                        .accessibilityAddTraits(.isHeader)
                    Text("Solo lo verán tus kith, después del tap. Antes del café nadie sabe quién eres.")
                        .font(.kithTexto(16, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }
                campo("LinkedIn", icono: "link", texto: $linkedin, ejemplo: "linkedin.com/in/tu-nombre", tipo: .URL, campo: .linkedin)
                campo("Correo", icono: "envelope.fill", texto: $email, ejemplo: "tu@correo.com", tipo: .emailAddress, campo: .email)
                if let fallo {
                    Label(fallo, systemImage: "exclamationmark.circle.fill")
                        .font(.kithTexto(15, .semibold))
                        .transition(.opacity)
                }
                Button {
                    Task { await guardar() }
                } label: {
                    if guardando { ProgressView().tint(Theme.noche) } else { Text("Guardar") }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(guardando || !cambiado)
                .padding(.top, 4)
                Text("Déjalo en blanco para dejar de compartirlo.")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .frame(maxWidth: .infinity)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.top, 28)
            .padding(.bottom, 24)
            .animation(.smooth(duration: 0.25), value: fallo)
        }
        .scrollDismissesKeyboard(.interactively)
        .sensoryFeedback(.success, trigger: guardado)
        .sensoryFeedback(.warning, trigger: fallo) { _, nuevo in nuevo != nil }
        .sensoryFeedback(Haptics.elegir, trigger: foco)
        .onAppear {
            linkedin = original.linkedin ?? ""
            email = original.email ?? ""
        }
    }

    private func campo(_ titulo: String, icono: String, texto: Binding<String>, ejemplo: String, tipo: UIKeyboardType, campo: Campo) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(titulo, systemImage: icono)
                .font(.kithTexto(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Theme.blancoSuave)
            TextField(ejemplo, text: texto, prompt: Text(ejemplo).foregroundStyle(Color.white.opacity(0.6)))
                .font(.kithTexto(17, .semibold))
                .keyboardType(tipo)
                .textContentType(tipo == .emailAddress ? .emailAddress : .URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(campo == .linkedin ? .next : .done)
                .focused($foco, equals: campo)
                .onSubmit { foco = campo == .linkedin ? .email : nil }
                .tint(.white)
                .padding(.horizontal, 16)
                .frame(minHeight: Theme.buttonHeight)
                .background(Theme.velo, in: .capsule)
                .kithGlass(in: Capsule())
                .overlay(Capsule().strokeBorder(Color.white.opacity(foco == campo ? 0.8 : 0.3), lineWidth: 1))
                .accessibilityLabel(titulo)
        }
    }

    private func guardar() async {
        guard !guardando else { return }
        foco = nil
        guardando = true
        fallo = nil
        defer { guardando = false }
        let l = linkedin.trimmingCharacters(in: .whitespaces), e = email.trimmingCharacters(in: .whitespaces)
        do {
            let u = try await app.service.guardarContacto(linkedin: l, email: e)
            app.usuario = u
            guardado += 1
            try? await Task.sleep(for: .milliseconds(350))
            dismiss()
        } catch KithError.sinRespuesta {
            fallo = "Sin conexión. No se ha guardado: prueba otra vez."
        } catch {
            fallo = error.localizedDescription
        }
    }
}
