import ActivityKit
import Foundation

/// Lleva "Tu café" a la Dynamic Island y a la pantalla de bloqueo con una Live Activity local (sin APNs).
/// Solo enseña estado real: cuenta atrás, fase y distancia. Empieza como mucho 8 h antes, termina sola
/// y no dice nada de la otra persona. Funciona sin red y con DEMO=1 porque no usa push (`pushType: nil`).
final class CafeEnVivo {
    typealias Estado = CafeAtributos.ContentState
    typealias Fase = Estado.Fase

    static let shared = CafeEnVivo()

    /// Clave del interruptor de Yo › Ajustes: finge que tu café es dentro de 25 min.
    static let claveDemo = "kith.isla.demo"
    nonisolated static let antelacion: TimeInterval = 8 * 3600
    nonisolated static let margenDespues: TimeInterval = 2 * 3600
    nonisolated static let minutosDemo: TimeInterval = 25 * 60

    var ahora: () -> Date = Date.init
    /// Lo último enviado a cada actividad, para no repetir una actualización idéntica.
    private var enviado: [String: Estado] = [:]

    static var demo: Bool { UserDefaults.standard.bool(forKey: claveDemo) }

    /// Qué debe enseñar la isla para esta quedada ahora mismo, o nil si no toca enseñar nada.
    nonisolated static func contenido(para q: Quedada, ahora: Date, demo: Bool = false) -> Estado? {
        switch q.estado {
        case .cancelada: return Estado(fase: .cancelada)
        case .conectados: return Estado(fase: .juntos)
        case .confirmada, .llegado:
            guard let hora = demo ? ahora.addingTimeInterval(minutosDemo) : Formato.fecha(q.hora) else { return nil }
            let falta = hora.timeIntervalSince(ahora)
            guard falta <= antelacion, falta > -margenDespues else { return nil }
            let fase: Fase = switch (q.yoLlegado, q.otroLlegado) {
            case (true, true): .losDos
            case (false, true): .yaEstaAlli
            case (true, false): .estoyAqui
            case (false, false): .hoy
            }
            return Estado(fase: fase)
        case .eligiendo, .propuesta: return nil
        }
    }

    /// Las dos únicas actualizaciones que avisan (sonido y la isla se abre): cuando la otra persona llega
    /// y cuando ya estáis los dos. Todo lo demás cambia en silencio.
    nonisolated static func aviso(de anterior: Fase?, a nueva: Fase) -> (titulo: String, cuerpo: String)? {
        guard anterior != nueva else { return nil }
        switch nueva {
        case .yaEstaAlli: return ("Tu café", "Ya está allí")
        case .losDos: return ("Tu café", "Los dos habéis llegado")
        default: return nil
        }
    }

    /// Pone la isla al día con el estado de las quedadas. Se llama desde Recordatorios.sincronizar,
    /// así sigue cada cambio de la quedada sin tocar las pantallas.
    /// Con `completa` en false (el detalle de una sola quedada), no se cierran las islas de las demás.
    func sincronizar(_ quedadas: [Quedada], completa: Bool = true) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let t = ahora()
        let demo = Self.demo
        // Solo las vivas: una que ya terminó ("Disfrutad del café" en la pantalla de bloqueo) no se vuelve a
        // terminar, que alargaría su despedida en cada refresco.
        let vivas = Activity<CafeAtributos>.activities.filter { $0.activityState == .active || $0.activityState == .stale }
        var empezadas = vivas.count
        for q in quedadas {
            let actividad = vivas.first { $0.attributes.quedadaId == q.id }
            let nuevo = Self.contenido(para: q, ahora: t, demo: demo)
            guard let actividad else {
                // Solo una isla a la vez: en la demo, la primera quedada que toque.
                guard let nuevo, nuevo.fase != .cancelada, nuevo.fase != .juntos, empezadas == 0 else { continue }
                if empezar(q, estado: nuevo, ahora: t, demo: demo) { empezadas += 1 }
                continue
            }
            await actualizar(actividad, con: nuevo)
        }
        // Quedadas que ya no vienen en la lista (borradas o de otra sesión): se cierran.
        guard completa else { return }
        let ids = Set(quedadas.map(\.id))
        for a in vivas where !ids.contains(a.attributes.quedadaId) {
            enviado[a.attributes.quedadaId] = nil
            await Self.aplicar(.terminar(nil, inmediata: true), a: a.attributes.quedadaId)
        }
    }

    /// Cierra todas las islas al momento. Al cambiar la isla de demo, la hora fingida va en los atributos
    /// (no se pueden cambiar), así que se empieza de cero.
    func terminarTodas() async {
        for a in Activity<CafeAtributos>.activities {
            enviado[a.attributes.quedadaId] = nil
            await Self.aplicar(.terminar(nil, inmediata: true), a: a.attributes.quedadaId)
        }
    }

    /// Distancia andando que mandará la ruta cuando haya seguimiento en segundo plano. Nunca avisa.
    func actualizarRuta(quedadaId: String, metros: Int, minutos: Int?) async {
        guard let a = Activity<CafeAtributos>.activities.first(where: { $0.attributes.quedadaId == quedadaId }) else { return }
        var estado = enviado[quedadaId] ?? a.content.state
        guard estado.fase != .juntos, estado.fase != .cancelada else { return }
        estado.metros = metros
        estado.minutosAndando = minutos
        guard estado != enviado[quedadaId] else { return }
        enviado[quedadaId] = estado
        await Self.aplicar(.actualizar(estado, caduca: a.attributes.hora.addingTimeInterval(Self.margenDespues), aviso: nil), a: quedadaId)
    }

    // MARK: - Privado

    private func empezar(_ q: Quedada, estado: Estado, ahora t: Date, demo: Bool) -> Bool {
        guard let hora = demo ? t.addingTimeInterval(Self.minutosDemo) : Formato.fecha(q.hora) else { return false }
        let atributos = CafeAtributos(
            quedadaId: q.id,
            local: q.local?.nombre ?? "Tu café",
            barrio: q.local?.barrio,
            hora: hora,
            aCiegas: q.esACiegas)
        let contenido = ActivityContent(state: estado, staleDate: hora.addingTimeInterval(Self.margenDespues))
        do {
            _ = try Activity.request(attributes: atributos, content: contenido, pushType: nil)
            enviado[q.id] = estado
            return true
        } catch {
            return false
        }
    }

    private func actualizar(_ a: Activity<CafeAtributos>, con nuevo: Estado?) async {
        let id = a.attributes.quedadaId
        guard let nuevo else {
            enviado[id] = nil
            await Self.aplicar(.terminar(nil, inmediata: true), a: id)
            return
        }
        let anterior = enviado[id] ?? a.content.state
        // La distancia la pone la ruta: un cambio de fase no la borra.
        var estado = nuevo
        if estado.metros == nil { estado.metros = anterior.metros }
        if estado.minutosAndando == nil { estado.minutosAndando = anterior.minutosAndando }
        guard estado != enviado[id] else { return }
        enviado[id] = estado
        switch estado.fase {
        case .juntos:
            enviado[id] = nil
            await Self.aplicar(.terminar(Estado(fase: .juntos), inmediata: false), a: id)
        case .cancelada:
            // Nunca se dice quién la ha cancelado.
            enviado[id] = nil
            await Self.aplicar(.terminar(Estado(fase: .cancelada), inmediata: true), a: id)
        default:
            let caduca = a.attributes.hora.addingTimeInterval(Self.margenDespues)
            await Self.aplicar(.actualizar(estado, caduca: caduca, aviso: Self.aviso(de: anterior.fase, a: estado.fase)), a: id)
        }
    }

    /// Lo que se le hace a una actividad. Solo datos Sendable: la actividad se busca fuera del actor principal.
    nonisolated enum Operacion: Sendable {
        case actualizar(Estado, caduca: Date, aviso: (titulo: String, cuerpo: String)?)
        case terminar(Estado?, inmediata: Bool)
    }

    @concurrent
    nonisolated private static func aplicar(_ op: Operacion, a quedadaId: String) async {
        guard let a = Activity<CafeAtributos>.activities.first(where: { $0.attributes.quedadaId == quedadaId }) else { return }
        switch op {
        case let .actualizar(estado, caduca, aviso):
            let contenido = ActivityContent(state: estado, staleDate: caduca)
            if let aviso {
                let alerta = AlertConfiguration(
                    title: LocalizedStringResource(stringLiteral: aviso.titulo),
                    body: LocalizedStringResource(stringLiteral: aviso.cuerpo),
                    sound: .default)
                await a.update(contenido, alertConfiguration: alerta)
            } else {
                await a.update(contenido)
            }
        case let .terminar(estado, inmediata):
            let final = estado.map { ActivityContent(state: $0, staleDate: nil) }
            // Juntos: se queda 15 min en la pantalla de bloqueo ("Disfrutad del café") y se va sola.
            await a.end(final, dismissalPolicy: inmediata ? .immediate : .after(.now + 15 * 60))
        }
    }
}
