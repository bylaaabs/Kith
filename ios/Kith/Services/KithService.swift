import Foundation

/// Todo lo que la app pide al servidor. Lo implementa `APIClient`; la app no tiene servicio local con datos de ejemplo.
nonisolated protocol KithService: Sendable {
    func salud() async throws -> Salud
    func alta(appleUser: String, nombre: String, email: String?, novaPerfil: String?, identityToken: String?, comunidad: String?) async throws -> Sesion
    /// Alta sin chat: lo que busca, lo que ofrece, rol, ciudad y su regla para contestar a un desconocido.
    func perfil(rol: String, ciudad: String, busca: [String], ofrece: [String], regla: String?) async throws -> RespuestaPerfil
    func yo() async throws -> Usuario
    /// `POST /api/salir`: el token deja de valer en el servidor.
    func salir() async throws
    /// v1.2: `PUT /api/yo { disponibilidad }`.
    func guardarDisponibilidad(_ franjas: [String]) async throws -> Usuario
    /// El agente decide si sigue valiendo, si añade algo o si lo sustituye (`accion`).
    func repaso(texto: String) async throws -> RespuestaRepaso
    /// Elimina la cuenta y todo lo suyo (`DELETE /api/yo`).
    func eliminarCuenta() async throws
    func propuestas() async throws -> PropuestasSemana
    /// #150: POST /api/propuestas/elegir { ids }. Devuelve la semana ya elegida.
    func elegir(ids: [String]) async throws -> PropuestasSemana
    func responder(propuesta id: String, acepta: Bool) async throws -> Propuesta
    /// Una sola propuesta, sin motor ni tope: para esperar el sí de la otra persona.
    func propuesta(id: String) async throws -> Propuesta
    /// Deshace un «Pasar»: la propuesta vuelve a pendiente.
    func deshacerPasar(propuesta id: String) async throws -> Propuesta
    func quedadas() async throws -> [Quedada]
    func quedada(id: String) async throws -> Quedada
    func proponer(quedada id: String, localId: String, hora: String) async throws -> Quedada
    func confirmar(quedada id: String) async throws -> Quedada
    func llegado(quedada id: String, niToken: String?) async throws -> Quedada
    /// `POST /api/quedadas/:id/cancelar`: "No puedo ir". Devuelve la quedada en `cancelada`.
    func cancelar(quedada id: String) async throws -> Quedada
    func tap(con otroId: String) async throws -> RespuestaTap
    func red() async throws -> [Conexion]
    /// v1.5: si ahora mismo un tap puede conectar.
    func puedoTap() async throws -> PuedoTap
    /// v1.5: guarda el contacto que das a tus kith; `nil` en un campo lo deja igual, "" lo quita.
    func guardarContacto(linkedin: String?, email: String?) async throws -> Usuario
    func valorar(conexion id: String, servido: Bool) async throws -> Conexion
    func eventoActual() async throws -> Evento?
    /// `GET /api/eventos`: en curso primero y luego próximos. Un servidor viejo (404) cae a `eventoActual`.
    func eventos() async throws -> [Evento]
    /// `GET /api/eventos/:id/posibles`: hasta 4 personas para conocer antes de que empiece el evento.
    func posibles(evento id: String) async throws -> PosiblesEvento
    /// El servidor mira que `posicion` esté dentro de la geocerca (salvo en demo). Devuelve cuántos hay ya dentro.
    func checkin(evento id: String, posicion: PosicionGPS?) async throws -> Int?
    func sala(evento id: String) async throws -> Sala
    func agitar(evento id: String, en: Date, posicion: PosicionGPS?) async throws -> RespuestaAgitar
    /// Agitar en cualquier sitio: empareja con quien agita a la vez y cerca (±5 s, ≤ 200 m o en el mismo evento).
    /// Sin posición, el servidor usa la del evento en el que estás (o en la demo, la sede); si no, 400.
    func agitarCerca(en: Date, posicion: PosicionGPS?) async throws -> RespuestaAgitar
    /// Solo demo: empareja a dos personas (por ejemplo, dos iPhone reales) para probar el flujo.
    func demoPareja(a: String, b: String, match: Bool) async throws -> ParejaDemo
    /// v1.4: presentaciones de tu red (según el papel que tengas en cada una).
    func presentaciones() async throws -> [Presentacion]
    /// v1.3: solo `presentas` (Ana). `conCafe`: además propone un café directo entre los dos.
    func presentar(presentacion id: String, conCafe: Bool) async throws -> Presentacion
    /// v1.3: solo `tePresentan` (Carla) acepta o pasa.
    func responder(presentacion id: String, acepta: Bool) async throws -> Presentacion
    /// v1.4: solo `recibes` (Bruno), mientras sea `sugerida`: avisa a Ana de que quiere esa presentación.
    func pedir(presentacion id: String) async throws -> Presentacion
    /// v1.5: bloquea a la persona de la tarjeta y la denuncia; la presentación desaparece para los tres.
    func bloquear(presentacion id: String) async throws
    /// v1.3, solo demo: retrasa 24 h la conexión (la última si es nil) para que salgan las sugerencias.
    func adelantar(conexion id: String?) async throws
    /// Equipo de la demo: borra lo que hay entre vosotros y os pone otra carta. Solo con atajos de demo.
    func reiniciarDemoEquipo() async throws
    /// v1.3: nombre y correo al final del alta de demo. `comunidad`: "nova" o "claude-community-madrid" (nil: la del alta).
    func registro(nombre: String, email: String, comunidad: String?) async throws
    /// Solo demo: entra como la persona del kit que hace ese papel (Carla = R037) y devuelve su sesión.
    func verComo(papel: PapelPresentacion) async throws -> Sesion
    /// Solo demo: entra como una persona del kit (Ana = R031, Bruno = R038) y devuelve su sesión.
    func entrarDemo(persona id: String) async throws -> Sesion
    /// v1.4: zona aproximada para los minutos andando (el servidor la redondea a ~200 m).
    func compartirZona(lat: Double, lon: Double) async throws
}

/// Implementaciones por defecto: un servicio que no soporte v1.3 responde con un error claro y nada más cambia.
extension KithService {
    func eventos() async throws -> [Evento] { try await eventoActual().map { [$0] } ?? [] }
    func posibles(evento id: String) async throws -> PosiblesEvento { PosiblesEvento(posibles: []) }
    func salir() async throws {}
    func eliminarCuenta() async throws { throw KithError.servidor("Eliminar la cuenta no está disponible.") }
    func presentaciones() async throws -> [Presentacion] { [] }
    func cancelar(quedada id: String) async throws -> Quedada { throw KithError.servidor("No se ha podido cancelar.") }
    func presentar(presentacion id: String, conCafe: Bool) async throws -> Presentacion { throw KithError.servidor("Presentaciones no disponibles.") }
    func responder(presentacion id: String, acepta: Bool) async throws -> Presentacion { throw KithError.servidor("Presentaciones no disponibles.") }
    func pedir(presentacion id: String) async throws -> Presentacion { throw KithError.servidor("Presentaciones no disponibles.") }
    func bloquear(presentacion id: String) async throws { throw KithError.servidor("Presentaciones no disponibles.") }
    func adelantar(conexion id: String?) async throws { throw KithError.servidor("Solo disponible en la demo.") }
    func reiniciarDemoEquipo() async throws { throw KithError.servidor("Solo disponible en la demo.") }
    func registro(nombre: String, email: String, comunidad: String?) async throws { throw KithError.servidor("Registro no disponible.") }
    func alta(appleUser: String, nombre: String, email: String?, novaPerfil: String?, identityToken: String?) async throws -> Sesion {
        try await alta(appleUser: appleUser, nombre: nombre, email: email, novaPerfil: novaPerfil, identityToken: identityToken, comunidad: nil)
    }
    func registro(nombre: String, email: String) async throws {
        try await registro(nombre: nombre, email: email, comunidad: nil)
    }
    func verComo(papel: PapelPresentacion) async throws -> Sesion { throw KithError.servidor("Solo disponible en la demo.") }
    func entrarDemo(persona id: String) async throws -> Sesion { throw KithError.servidor("Solo disponible en la demo.") }
    func compartirZona(lat: Double, lon: Double) async throws {}
}

nonisolated enum KithError: LocalizedError, Sendable {
    case servidor(String)
    case sinRespuesta
    /// 401 con sesión: el token ya no vale (base de datos nueva, otra instalación o cerró sesión en el servidor).
    case sesionCaducada
    case urlInvalida

    var errorDescription: String? {
        switch self {
        case .servidor(let texto): texto
        case .sinRespuesta: "El servidor no responde."
        case .urlInvalida: "La URL del servidor no es válida."
        case .sesionCaducada: "Tu sesión ha caducado. Vuelve a entrar."
        }
    }
}
