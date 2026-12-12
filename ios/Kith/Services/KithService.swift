import Foundation

/// Todo lo que la app pide al servidor. Lo implementa `APIClient`; la app no tiene servicio local con datos de ejemplo.
nonisolated protocol KithService: Sendable {
    func salud() async throws -> Salud
    func alta(appleUser: String, nombre: String, email: String?, novaPerfil: String?, identityToken: String?) async throws -> Sesion
    /// Alta sin chat: lo que busca, lo que ofrece, rol, ciudad y su regla para contestar a un desconocido.
    func perfil(rol: String, ciudad: String, busca: [String], ofrece: [String], regla: String?) async throws -> RespuestaPerfil
    func yo() async throws -> Usuario
    /// v1.2: `PUT /api/yo { disponibilidad }`.
    func guardarDisponibilidad(_ franjas: [String]) async throws -> Usuario
    func repaso(texto: String) async throws -> Usuario
    func propuestas() async throws -> PropuestasSemana
    func responder(propuesta id: String, acepta: Bool) async throws -> Propuesta
    func quedadas() async throws -> [Quedada]
    func quedada(id: String) async throws -> Quedada
    func proponer(quedada id: String, localId: String, hora: String) async throws -> Quedada
    func confirmar(quedada id: String) async throws -> Quedada
    func llegado(quedada id: String, niToken: String?) async throws -> Quedada
    func tap(con otroId: String) async throws -> RespuestaTap
    func red() async throws -> [Conexion]
    func valorar(conexion id: String, servido: Bool) async throws -> Conexion
    func eventoActual() async throws -> Evento?
    func checkin(evento id: String) async throws
    func sala(evento id: String) async throws -> Sala
    func agitar(evento id: String, en: Date) async throws -> RespuestaAgitar
    /// Solo demo: empareja a dos personas (por ejemplo, dos iPhone reales) para probar el flujo.
    func demoPareja(a: String, b: String, match: Bool) async throws -> ParejaDemo
}

nonisolated enum KithError: LocalizedError, Sendable {
    case servidor(String)
    case sinRespuesta
    case urlInvalida

    var errorDescription: String? {
        switch self {
        case .servidor(let texto): texto
        case .sinRespuesta: "El servidor no responde."
        case .urlInvalida: "La URL del servidor no es válida."
        }
    }
}
