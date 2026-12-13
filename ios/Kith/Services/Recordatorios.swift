import Foundation
import UserNotifications

/// Un aviso local ya decidido: qué decir y cuándo. Nunca lleva datos de la otra persona.
nonisolated struct AvisoQuedada: Equatable, Sendable {
    let id: String
    let titulo: String
    let cuerpo: String
    let fecha: Date
    /// Lo que lee `AvisosDelegate` al tocarlo (p. ej. `conexion` para abrir la valoración).
    var datos: [String: String] = [:]
    /// La quedada que abre al tocarlo ("" si es otro aviso).
    var quedadaId: String { datos["quedada"] ?? "" }
}

/// Lo mínimo del centro de notificaciones que usa Kith, para poder probarlo con un falso.
protocol CentroAvisos {
    func permisoPendiente() async -> Bool
    func pedirPermiso() async -> Bool
    func programar(_ aviso: AvisoQuedada) async
    func quitar(_ ids: [String])
    /// Quita todos los pendientes cuyo identificador empieza por `prefijo` (también los que no recordamos).
    func quitarTodos(prefijo: String) async
}

extension CentroAvisos {
    func quitarTodos(prefijo: String) async {}
}

/// Recordatorio local 1 h antes de cada quedada confirmada (sin servidor ni claves de Apple).
/// Se programa en el propio iPhone y es idempotente por quedada: uno por quedada y por sitio y hora.
/// Si ya se programó (aunque ya haya sonado) no se vuelve a programar al abrir Quedadas otra vez;
/// si cambian sitio u hora se sustituye, y si se cancela, se conecta, ya has llegado o vuelve a negociarse, se quita.
/// Si faltan menos de 1 h pero más de 5 min, el aviso sale al minuto; con menos de 5 min no se avisa.
final class Recordatorios {
    static let shared = Recordatorios(centro: CentroSistema(), memoria: .standard)
    static let prefijo = "kith.recordatorio."
    /// Con la galería de pantallas abierta (datos de muestra) no se programa, quita ni sincroniza nada, ni la isla.
    static var enGaleria = false
    private static let claveMemoria = "kith.recordatorios.programados"

    static let antelacion: TimeInterval = 60 * 60
    static let margenMinimo: TimeInterval = 5 * 60
    static let avisoInmediato: TimeInterval = 60

    private let centro: any CentroAvisos
    private let ahora: () -> Date
    private let zona: TimeZone
    /// Dónde se recuerda lo ya programado (nil: solo en memoria, para las pruebas).
    private let memoria: UserDefaults?
    /// Identificador → firma (sitio y hora) de lo que ya se programó, haya sonado o no.
    private var programados: [String: String]

    init(centro: any CentroAvisos, ahora: @escaping () -> Date = Date.init, zona: TimeZone = .current, memoria: UserDefaults? = nil) {
        self.centro = centro
        self.ahora = ahora
        self.zona = zona
        self.memoria = memoria
        programados = memoria?.dictionary(forKey: Self.claveMemoria) as? [String: String] ?? [:]
    }

    static func identificador(_ quedadaId: String) -> String { prefijo + quedadaId }

    /// Lo que identifica un aviso: si sitio y hora no cambian, es el mismo aviso.
    private static func firma(_ q: Quedada) -> String { "\(q.local?.id ?? "")|\(q.hora ?? "")" }

    private func guardarMemoria() { memoria?.set(programados, forKey: Self.claveMemoria) }

    /// El aviso que toca para esta quedada, o nil si no hay que avisar.
    static func aviso(para q: Quedada, ahora: Date, zona: TimeZone = .current) -> AvisoQuedada? {
        guard q.estado == .confirmada, !q.yoLlegado, let local = q.local, let inicio = Formato.fecha(q.hora) else { return nil }
        let falta = inicio.timeIntervalSince(ahora)
        guard falta > margenMinimo else { return nil }
        let fecha = falta > antelacion + avisoInmediato ? inicio.addingTimeInterval(-antelacion) : ahora.addingTimeInterval(avisoInmediato)
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "es_ES")
        formato.timeZone = zona
        formato.dateFormat = "HH:mm"
        let hora = formato.string(from: inicio)
        let que = q.esACiegas ? "Tu café a ciegas" : "Tu café"
        return AvisoQuedada(
            id: identificador(q.id),
            titulo: "Kith",
            cuerpo: "\(que) en \(local.nombre) a las \(hora)",
            fecha: fecha,
            datos: ["quedada": q.id])
    }

    /// Pone al día los avisos con la lista completa de quedadas (la de la pestaña Quedadas): además quita
    /// los de quedadas que ya no están.
    /// El permiso solo se pide con `pedirPermiso` (la persona ha pulsado "Avisarme" con la explicación delante);
    /// si aún no lo ha dado, no se programa nada y no salta ninguna alerta del sistema a destiempo.
    func sincronizar(_ quedadas: [Quedada], pedirPermiso: Bool = false) async {
        await sincronizar(quedadas, completa: true, pedirPermiso: pedirPermiso)
    }

    /// Una sola quedada (el detalle): no toca las demás.
    func sincronizar(_ q: Quedada, pedirPermiso: Bool = false) async { await sincronizar([q], completa: false, pedirPermiso: pedirPermiso) }

    private func sincronizar(_ quedadas: [Quedada], completa: Bool, pedirPermiso: Bool) async {
        if Self.enGaleria, self === Self.shared { return }
        // La isla primero: va aunque los avisos estén denegados (el return de abajo no la salta).
        if self === Self.shared { await CafeEnVivo.shared.sincronizar(quedadas, completa: completa) }
        let t = ahora()
        var quitar: [String] = []
        var programar: [(AvisoQuedada, String)] = []
        for q in quedadas {
            let id = Self.identificador(q.id)
            if let a = Self.aviso(para: q, ahora: t, zona: zona) {
                // Ya programado con el mismo sitio y hora (pendiente o ya entregado): no se repite ni se aplaza.
                let f = Self.firma(q)
                if programados[id] != f { programar.append((a, f)) }
            } else {
                quitar.append(id)
            }
        }
        if completa {
            let vivas = Set(quedadas.map { Self.identificador($0.id) })
            quitar += programados.keys.filter { !vivas.contains($0) }
        }
        if !quitar.isEmpty {
            centro.quitar(quitar)
            quitar.forEach { programados[$0] = nil }
            guardarMemoria()
        }
        guard !programar.isEmpty else { return }
        if await centro.permisoPendiente() {
            guard pedirPermiso, await centro.pedirPermiso() else { return }
        }
        for (a, f) in programar {
            await centro.programar(a)
            programados[a.id] = f
        }
        guardarMemoria()
    }

    /// Al cerrar sesión o cambiar de cuenta: fuera todos los avisos de Kith de este iPhone.
    func olvidarTodo() async {
        if Self.enGaleria, self === Self.shared { return }
        centro.quitar(Array(programados.keys))
        programados = [:]
        guardarMemoria()
        await centro.quitarTodos(prefijo: Self.prefijo)
        await centro.quitarTodos(prefijo: "kith.valorar.")
    }

    // MARK: Valorar el café

    /// Cuánto después del revelado se pregunta "¿Qué tal el café?": el café ya ha terminado.
    static let esperaValoracion: TimeInterval = 60 * 60

    static func identificadorValoracion(_ conexionId: String) -> String { "kith.valorar.\(conexionId)" }

    /// El aviso para valorar un café: 1 h después de la conexión (o al minuto si ya ha pasado). Sin el nombre del otro.
    static func avisoValoracion(para c: Conexion, ahora: Date) -> AvisoQuedada? {
        guard c.servido == nil else { return nil }
        let inicio = Formato.fecha(c.cuando) ?? ahora
        let fecha = max(inicio.addingTimeInterval(esperaValoracion), ahora.addingTimeInterval(avisoInmediato))
        return AvisoQuedada(
            id: identificadorValoracion(c.id),
            titulo: "¿Qué tal el café?",
            cuerpo: "Valóralo en dos toques. Solo lo ves tú y afina tus próximos cafés.",
            fecha: fecha,
            datos: ["conexion": c.id])
    }

    /// Programa el aviso de valorar. No pide permiso: el revelado no se interrumpe con una alerta del sistema.
    func programarValoracion(_ c: Conexion) async {
        if Self.enGaleria, self === Self.shared { return }
        guard let a = Self.avisoValoracion(para: c, ahora: ahora()) else { return }
        guard await !centro.permisoPendiente() else { return }
        await centro.programar(a)
    }

    func quitarValoracion(_ conexionId: String) {
        centro.quitar([Self.identificadorValoracion(conexionId)])
    }

    /// Al cerrar sesión: fuera los recordatorios de esa cuenta (pendientes y ya entregados).
    static func olvidarTodos() {
        guard !enGaleria else { return }
        let centro = UNUserNotificationCenter.current()
        Task {
            let ids = await centro.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix("kith.recordatorio.") }
            centro.removePendingNotificationRequests(withIdentifiers: ids)
            let entregados = await centro.deliveredNotifications().map(\.request.identifier).filter { $0.hasPrefix("kith.recordatorio.") }
            centro.removeDeliveredNotifications(withIdentifiers: entregados)
        }
    }

    /// La quedada de un recordatorio (va en `userInfo["quedada"]`; si no, sale del identificador).
    nonisolated static func quedadaId(identificador: String, userInfo: [AnyHashable: Any]) -> String? {
        if let id = userInfo["quedada"] as? String { return id }
        let prefijo = "kith.recordatorio."
        return identificador.hasPrefix(prefijo) ? String(identificador.dropFirst(prefijo.count)) : nil
    }
}

/// El centro de notificaciones de verdad.
struct CentroSistema: CentroAvisos {
    func permisoPendiente() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .notDetermined
    }

    func pedirPermiso() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func programar(_ aviso: AvisoQuedada) async {
        let contenido = UNMutableNotificationContent()
        contenido.title = aviso.titulo
        contenido.body = aviso.cuerpo
        contenido.sound = .default
        contenido.userInfo = aviso.datos
        if aviso.id.hasPrefix("kith.recordatorio.") { contenido.threadIdentifier = "kith.quedadas" }
        let partes = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: aviso.fecha)
        let disparador = UNCalendarNotificationTrigger(dateMatching: partes, repeats: false)
        let peticion = UNNotificationRequest(identifier: aviso.id, content: contenido, trigger: disparador)
        try? await UNUserNotificationCenter.current().add(peticion)
    }

    func quitar(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    func quitarTodos(prefijo: String) async {
        let centro = UNUserNotificationCenter.current()
        let ids = await centro.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefijo) }
        if !ids.isEmpty { centro.removePendingNotificationRequests(withIdentifiers: ids) }
    }
}

/// Si los avisos del café están activos, para explicarlo antes de pedir permiso o, si los quitó, llevar a Ajustes.
enum PermisoAvisos: Equatable {
    case pendiente, activos, desactivados

    static func actual() async -> PermisoAvisos {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined: .pendiente
        case .denied: .desactivados
        default: .activos
        }
    }
}
