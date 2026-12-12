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
}

/// Lo mínimo del centro de notificaciones que usa Kith, para poder probarlo con un falso.
protocol CentroAvisos {
    func permisoPendiente() async -> Bool
    func pedirPermiso() async -> Bool
    func programar(_ aviso: AvisoQuedada) async
    func quitar(_ ids: [String])
}

/// Recordatorio local 1 h antes de cada quedada confirmada (sin servidor ni claves de Apple).
/// Se programa en el propio iPhone y es idempotente por quedada: volver a programarla la sustituye,
/// y si se cancela, se conecta, ya has llegado o vuelve a negociarse, se quita.
/// Si faltan menos de 1 h pero más de 5 min, el aviso sale al minuto; con menos de 5 min no se avisa.
final class Recordatorios {
    static let shared = Recordatorios(centro: CentroSistema())

    static let antelacion: TimeInterval = 60 * 60
    static let margenMinimo: TimeInterval = 5 * 60
    static let avisoInmediato: TimeInterval = 60

    private let centro: any CentroAvisos
    private let ahora: () -> Date
    private let zona: TimeZone

    init(centro: any CentroAvisos, ahora: @escaping () -> Date = Date.init, zona: TimeZone = .current) {
        self.centro = centro
        self.ahora = ahora
        self.zona = zona
    }

    static func identificador(_ quedadaId: String) -> String { "kith.recordatorio.\(quedadaId)" }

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
            fecha: fecha)
    }

    /// Pone al día los avisos con el estado de las quedadas. El permiso se pide aquí, con la primera quedada confirmada.
    func sincronizar(_ quedadas: [Quedada]) async {
        let t = ahora()
        var quitar: [String] = []
        var programar: [AvisoQuedada] = []
        for q in quedadas {
            if let a = Self.aviso(para: q, ahora: t, zona: zona) { programar.append(a) } else { quitar.append(Self.identificador(q.id)) }
        }
        if !quitar.isEmpty { centro.quitar(quitar) }
        guard !programar.isEmpty else { return }
        if await centro.permisoPendiente() {
            guard await centro.pedirPermiso() else { return }
        }
        for a in programar { await centro.programar(a) }
    }

    func sincronizar(_ q: Quedada) async { await sincronizar([q]) }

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
        guard let a = Self.avisoValoracion(para: c, ahora: ahora()) else { return }
        guard await !centro.permisoPendiente() else { return }
        await centro.programar(a)
    }

    func quitarValoracion(_ conexionId: String) {
        centro.quitar([Self.identificadorValoracion(conexionId)])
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
        let partes = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: aviso.fecha)
        let disparador = UNCalendarNotificationTrigger(dateMatching: partes, repeats: false)
        let peticion = UNNotificationRequest(identifier: aviso.id, content: contenido, trigger: disparador)
        try? await UNUserNotificationCenter.current().add(peticion)
    }

    func quitar(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
}
