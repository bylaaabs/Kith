import SwiftUI

/// Último paso del alta de demo: nombre y correo.
///
/// Solo usa tokens que ya existen en `Theme` (el rediseño de Ángel los cambiará de valor sin tocar este archivo).
/// Los helpers de tipografía y el color de error son privados hasta que `Theme` traiga `display/body` y `error`.
struct DatosFinalesView: View {
    /// Se llama con el nombre y el correo ya limpios. Si lanza, se enseña un aviso suave y se puede reintentar.
    let onEnviar: (_ nombre: String, _ email: String) async throws -> Void

    @State private var nombre: String
    @State private var email: String
    @State private var enviando: Bool
    @State private var errorEnvio: String?
    @State private var intentado: Bool
    @State private var aparecio = false
    @State private var saliendo = false
    @State private var exito = 0
    @State private var fallo = 0
    @FocusState private var foco: Campo?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Campo { case nombre, email }

    init(onEnviar: @escaping (_ nombre: String, _ email: String) async throws -> Void) {
        self.init(nombre: "", email: "", enviando: false, errorEnvio: nil, intentado: false, onEnviar: onEnviar)
    }

    /// Para las previews: permite arrancar en un estado concreto.
    fileprivate init(
        nombre: String, email: String, enviando: Bool, errorEnvio: String?, intentado: Bool,
        onEnviar: @escaping (_ nombre: String, _ email: String) async throws -> Void
    ) {
        _nombre = State(initialValue: nombre)
        _email = State(initialValue: email)
        _enviando = State(initialValue: enviando)
        _errorEnvio = State(initialValue: errorEnvio)
        _intentado = State(initialValue: intentado)
        self.onEnviar = onEnviar
    }

    // MARK: Validación local

    private var nombreLimpio: String { nombre.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var emailLimpio: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var emailValido: Bool { Self.correoValido(emailLimpio) }
    private var puedeEnviar: Bool { !nombreLimpio.isEmpty && emailValido && !enviando && !saliendo }

    /// a@b.co sí, a@b no. Sin espacios, una sola @, dominio con punto y extensión de 2 letras o más.
    private static func correoValido(_ texto: String) -> Bool {
        guard !texto.isEmpty, !texto.contains(where: \.isWhitespace) else { return false }
        let partes = texto.split(separator: "@", omittingEmptySubsequences: false)
        guard partes.count == 2, !partes[0].isEmpty else { return false }
        let dominio = partes[1].split(separator: ".", omittingEmptySubsequences: false)
        guard dominio.count >= 2, dominio.allSatisfy({ !$0.isEmpty }) else { return false }
        return (dominio.last?.count ?? 0) >= 2
    }

    /// El error del correo solo sale cuando ya has dejado el campo o has intentado enviar, nunca mientras escribes.
    private var mensajeCorreo: String? {
        guard !emailLimpio.isEmpty || intentado else { return nil }
        guard !emailValido, foco != .email || intentado else { return nil }
        return emailLimpio.isEmpty ? "Escribe tu correo para seguir." : "Revisa el correo, parece que le falta algo."
    }

    // MARK: Cuerpo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                puntos
                    .padding(.top, 24)
                    .aparece(aparecio, orden: 0, reduce: reduceMotion)
                Text("Último paso")
                    .font(Self.cuerpo(15, .semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.top, 24)
                    .aparece(aparecio, orden: 1, reduce: reduceMotion)
                Text("¿A quién le guardamos la mesa?")
                    .font(Self.titulo(30))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)
                    .aparece(aparecio, orden: 2, reduce: reduceMotion)

                campos
                    .padding(.top, 32)

                Text("Para avisarte de tus cafés y de la comunidad. Nada más.")
                    .font(Self.cuerpo(15))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .aparece(aparecio, orden: 5, reduce: reduceMotion)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { botonInferior }
        .scaleEffect(saliendo && !reduceMotion ? 0.94 : 1)
        .blur(radius: saliendo && !reduceMotion ? 12 : 0)
        .opacity(saliendo ? 0 : 1)
        .animation(.smooth(duration: 0.25), value: saliendo)
        .sensoryFeedback(.success, trigger: exito)
        .sensoryFeedback(.error, trigger: fallo)
        .sensoryFeedback(.selection, trigger: puedeEnviar)
        .task {
            aparecio = true
            try? await Task.sleep(for: .milliseconds(450))
            if nombre.isEmpty, !enviando { foco = .nombre }
        }
    }

    // MARK: Piezas

    /// Dos puntos (tú y la otra persona) que se acercan cuando los datos están completos.
    private var puntos: some View {
        let completo = !nombreLimpio.isEmpty && emailValido
        return HStack(spacing: completo ? -14 : 8) {
            Circle().fill(Theme.surface2).frame(width: 40, height: 40)
            Circle().fill(Theme.accent).frame(width: 40, height: 40)
        }
        .animation(reduceMotion ? .easeIn(duration: 0.2) : .spring(duration: 0.6, bounce: 0.25), value: completo)
        .accessibilityHidden(true)
    }

    private var campos: some View {
        VStack(alignment: .leading, spacing: 20) {
            campo(titulo: "Tu nombre", orden: 3) {
                TextField("Cómo te llaman", text: $nombre)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.next)
                    .focused($foco, equals: .nombre)
                    .onSubmit { foco = .email }
            }
            VStack(alignment: .leading, spacing: 8) {
                campo(titulo: "Tu correo", orden: 4, hayError: mensajeCorreo != nil) {
                    TextField("tu@correo.com", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .focused($foco, equals: .email)
                        .onSubmit { enviar() }
                }
                if let mensajeCorreo {
                    Text(mensajeCorreo)
                        .font(Self.cuerpo(13, .medium))
                        .foregroundStyle(Self.error)
                        .transition(.opacity.combined(with: .offset(y: -4)))
                        .accessibilityLabel("Error en el correo. \(mensajeCorreo)")
                }
            }
            .animation(.smooth(duration: 0.24), value: mensajeCorreo)
        }
    }

    private func campo<C: View>(
        titulo: String, orden: Int, hayError: Bool = false, @ViewBuilder contenido: () -> C
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(Self.cuerpo(13, .semibold))
                .foregroundStyle(Theme.textSecondary)
            contenido()
                .font(Self.cuerpo(17))
                .foregroundStyle(Theme.textPrimary)
                .tint(Theme.accent)
                .padding(.horizontal, 16)
                .frame(minHeight: Theme.buttonHeight)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .strokeBorder(hayError ? Self.error : Color.clear, lineWidth: 1.5)
                )
                .disabled(enviando || saliendo)
        }
        .aparece(aparecio, orden: orden, reduce: reduceMotion)
    }

    private var botonInferior: some View {
        VStack(spacing: 12) {
            if let errorEnvio {
                Text(errorEnvio)
                    .font(Self.cuerpo(15))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            Button(action: enviar) {
                HStack(spacing: 10) {
                    if enviando { ProgressView().tint(Theme.onAccent) }
                    Text(enviando ? "Preparando tu café" : "Entrar en Kith")
                        .contentTransition(.opacity)
                }
            }
            .buttonStyle(.kithPrimary)
            .disabled(!puedeEnviar)
            .accessibilityHint(puedeEnviar ? "" : "Escribe tu nombre y un correo válido para activarlo")
        }
        .animation(.smooth(duration: 0.24), value: enviando)
        .animation(.smooth(duration: 0.24), value: errorEnvio)
        .padding(.horizontal, Theme.margin)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Theme.background)
    }

    // MARK: Acción

    private func enviar() {
        intentado = true
        guard puedeEnviar else { return }
        foco = nil
        errorEnvio = nil
        enviando = true
        let nombre = nombreLimpio, correo = emailLimpio
        Task {
            do {
                try await onEnviar(nombre, correo)
                exito += 1
                saliendo = true
            } catch {
                fallo += 1
                errorEnvio = "No hemos podido guardarlo. Comprueba la conexión y prueba otra vez."
            }
            enviando = false
        }
    }

    // MARK: Tipografía y color provisionales (ver cabecera)

    /// Estilos de texto del sistema (17 cuerpo, 15 secundario, 13 rótulo) para que respeten Dynamic Type.
    private static func titulo(_ size: CGFloat) -> Font { .system(.title, design: .rounded).weight(.bold) }
    private static func cuerpo(_ size: CGFloat, _ peso: Font.Weight = .regular) -> Font {
        let estilo: Font.TextStyle = size >= 17 ? .body : (size >= 15 ? .subheadline : .footnote)
        return .system(estilo).weight(peso)
    }
    private static let error = Color(red: 1, green: 0.42, blue: 0.447) // #FF6B72, 7,6:1 sobre el fondo
}

private extension View {
    /// Aparición escalonada de 50 ms por elemento. Con Reduce Motion solo un fundido corto.
    func aparece(_ visible: Bool, orden: Int, reduce: Bool) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible || reduce ? 0 : 16)
            .animation(
                reduce ? .easeIn(duration: 0.2) : .smooth(duration: 0.5).delay(Double(orden) * 0.05),
                value: visible
            )
    }
}

#Preview("Vacío") {
    DatosFinalesView { _, _ in }
        .preferredColorScheme(.dark)
}

#Preview("Error de correo") {
    DatosFinalesView(
        nombre: "Ana", email: "ana@kith", enviando: false, errorEnvio: nil, intentado: true, onEnviar: { _, _ in }
    )
    .preferredColorScheme(.dark)
}

#Preview("Enviando") {
    DatosFinalesView(
        nombre: "Ana", email: "ana@kith.app", enviando: true, errorEnvio: nil, intentado: true,
        onEnviar: { _, _ in try await Task.sleep(for: .seconds(60)) }
    )
    .preferredColorScheme(.dark)
}

#Preview("Fallo al enviar") {
    DatosFinalesView(
        nombre: "Ana", email: "ana@kith.app", enviando: false,
        errorEnvio: "No hemos podido guardarlo. Comprueba la conexión y prueba otra vez.", intentado: true,
        onEnviar: { _, _ in }
    )
    .preferredColorScheme(.dark)
}
