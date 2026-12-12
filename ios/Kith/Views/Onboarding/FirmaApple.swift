import AuthenticationServices
import SwiftUI

/// Lo que devuelve Sign in with Apple, listo para `/api/alta`.
nonisolated struct CredencialApple: Equatable, Sendable {
    let user: String
    var nombre: String
    let email: String?
    let token: String?
}

/// Firmar con Apple: la credencial, el nombre que Apple solo da la primera vez y el alta en el servidor.
enum FirmaApple {
    enum Resultado {
        case sesion(Sesion)
        /// Cuenta nueva y Apple no ha dado el nombre: hay que pedirlo y volver a llamar con la misma credencial.
        case faltaNombre(CredencialApple)
        /// Cancelado o error ya avisado.
        case nada
    }

    /// Apple manda `fullName` solo la primera vez: se guarda en el Llavero para las siguientes (reinstalar, otro intento).
    private static func claveNombre(_ user: String) -> String { "kith.apple.nombre.\(user)" }

    /// Saca la credencial del resultado del botón. `nil` si se canceló; si falla, deja el aviso en `app`.
    static func credencial(_ result: Result<ASAuthorization, any Error>, app: AppModel) -> CredencialApple? {
        switch result {
        case .success(let auth):
            guard let c = auth.credential as? ASAuthorizationAppleIDCredential else { return nil }
            var nombre = [c.fullName?.givenName, c.fullName?.familyName].compactMap { $0 }
                .joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
            if nombre.isEmpty { nombre = Keychain.read(claveNombre(c.user)) ?? "" } else { Keychain.save(nombre, for: claveNombre(c.user)) }
            return CredencialApple(user: c.user, nombre: nombre, email: c.email,
                                   token: c.identityToken.flatMap { String(data: $0, encoding: .utf8) })
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code == .canceled { return nil }
            app.errorMessage = "No se ha podido firmar con Apple. Vuelve a probar en un momento."
            return nil
        }
    }

    /// `/api/alta` con la credencial. Una cuenta que ya existe vuelve sin nombre; una nueva sin nombre pide el nombre.
    static func alta(_ c: CredencialApple, app: AppModel) async -> Resultado {
        let nombre = c.nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            let sesion = try await app.service.alta(appleUser: c.user, nombre: nombre, email: c.email, novaPerfil: nil, identityToken: c.token, comunidad: nil)
            if !nombre.isEmpty { Keychain.save(nombre, for: claveNombre(c.user)) }
            app.sinServidor = false
            return .sesion(sesion)
        } catch KithError.servidor(let texto) where texto == "Falta tu nombre." {
            return .faltaNombre(c)
        } catch KithError.sinRespuesta {
            app.sinServidor = true
            app.errorMessage = "No hay conexión con el servidor. Revisa la wifi y vuelve a firmar."
        } catch {
            app.errorMessage = error.localizedDescription
        }
        return .nada
    }

    /// Perfil ya enviado otra vez (otro iPhone, reinstalar): no hace falta volver a escribir la carta.
    static func perfilCompleto(_ u: Usuario?) -> Bool {
        guard let u else { return false }
        return !u.busca.isEmpty && !u.ofrece.isEmpty
    }
}

/// El botón de sistema de Apple, blanco sobre el azul (como `BotonBlancoKith`), con su etiqueta oficial.
struct BotonApple: View {
    var etiqueta: SignInWithAppleButton.Label = .continue
    let alTerminar: (Result<ASAuthorization, any Error>) -> Void

    var body: some View {
        SignInWithAppleButton(etiqueta) { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            alTerminar(result)
        }
        .signInWithAppleButtonStyle(.white)
        .frame(height: Theme.buttonHeight)
        .clipShape(.capsule)
        .shadow(color: Theme.noche.opacity(0.18), radius: 14, y: 6)
        .simultaneousGesture(TapGesture().onEnded { Haptics.confirmarAhora() })
    }
}

/// Sign in with Apple sin el botón de sistema, para un enlace pequeño de texto. Guarda la petición mientras dura.
@MainActor
final class PeticionApple: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var alTerminar: ((Result<ASAuthorization, any Error>) -> Void)?
    private var controlador: ASAuthorizationController?

    func pedir(_ completar: @escaping (Result<ASAuthorization, any Error>) -> Void) {
        let peticion = ASAuthorizationAppleIDProvider().createRequest()
        peticion.requestedScopes = [.fullName, .email]
        let c = ASAuthorizationController(authorizationRequests: [peticion])
        c.delegate = self
        c.presentationContextProvider = self
        alTerminar = completar
        controlador = c
        c.performRequests()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        terminar(.success(authorization))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: any Error) {
        terminar(.failure(error))
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first ?? ASPresentationAnchor()
    }

    private func terminar(_ resultado: Result<ASAuthorization, any Error>) {
        alTerminar?(resultado)
        alTerminar = nil
        controlador = nil
    }
}
