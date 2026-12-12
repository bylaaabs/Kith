import Foundation

/// Servidor falso en memoria: la app entera funciona sin red. Perfiles inventados.
actor DemoService: KithService {
    private var usuario = DemoData.usuario
    private var semana = DemoData.semana
    private var propuestas = DemoData.propuestas
    private var quedadas: [Quedada] = []
    private var conexiones = DemoData.conexiones
    private var turnos = 0
    private var tapPendiente: (con: String, en: Date)?
    /// Presentación del trío de demo (Ana = Marta, Bruno = Diego, Carla): estado compartido entre los tres papeles.
    private var trio = TrioDemo()
    /// Desde qué papel se ve el trío (la demo no tiene a los otros dos iPhone): se cambia con `verComo`.
    private var papel: PapelPresentacion
    private var registros: [(nombre: String, email: String)] = []

    /// `pantalla` (solo DEBUG, `-kithPantalla`): "quedadas…" siembra quedadas de ejemplo; "quedadas-vacia" lo deja todo vacío.
    init(pantalla: String? = nil, papel: PapelPresentacion = .recibes) {
        self.papel = papel
        guard let pantalla, pantalla.hasPrefix("quedada") else { return }
        guard pantalla != "quedadas-vacia" else { conexiones = []; return }
        quedadas = DemoData.quedadasDeEjemplo()
        for q in quedadas {
            if let i = propuestas.firstIndex(where: { $0.id == q.propuestaId }) {
                propuestas[i].estado = .match
                propuestas[i].quedadaId = q.id
            }
        }
    }

    func salud() async throws -> Salud { Salud(ok: true, demo: true, version: "demo-local") }

    func entrarDemo(personaId: String) async throws -> Sesion {
        try await pausa()
        return Sesion(token: "demo-\(personaId)", usuario: usuario)
    }

    func alta(appleUser: String, nombre: String, email: String?, novaPerfil: String?) async throws -> Sesion {
        try await pausa()
        if !nombre.isEmpty { usuario.nombre = nombre }
        return Sesion(token: "demo-\(appleUser)", usuario: usuario)
    }

    func turno(historial: [TurnoEntrevista]) async throws -> RespuestaTurno {
        try await pausa(0.6)
        let respuestas = historial.filter { $0.quien == .yo }.map(\.texto)
        let preguntas = DemoData.preguntasEntrevista
        if respuestas.count < preguntas.count {
            return RespuestaTurno(pregunta: preguntas[respuestas.count], terminado: false, usuario: nil)
        }
        if let busca = respuestas.first, !busca.isEmpty { usuario.busca = [busca] }
        if respuestas.count > 1, !respuestas[1].isEmpty { usuario.ofrece = [respuestas[1]] }
        if respuestas.count > 2, !respuestas[2].isEmpty { usuario.regla = respuestas[2] }
        return RespuestaTurno(
            pregunta: "Listo. Esta semana te busco a tres personas con las que ganéis los dos.",
            terminado: true, usuario: usuario)
    }

    func yo() async throws -> Usuario { usuario }

    func guardarDisponibilidad(_ franjas: [String]) async throws -> Usuario {
        try await pausa(0.3)
        usuario.disponibilidad = Franjas.normalizar(franjas)
        return usuario
    }

    func repaso(texto: String) async throws -> Usuario {
        try await pausa()
        let t = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { usuario.busca = [t] }
        return usuario
    }

    func propuestas() async throws -> PropuestasSemana {
        try await pausa(0.3)
        let visibles = propuestas.filter { $0.estado != .pasada && $0.estado != .caducada }
        return PropuestasSemana(semana: semana, propuestas: visibles, nadieEncaja: visibles.isEmpty)
    }

    func responder(propuesta id: String, acepta: Bool) async throws -> Propuesta {
        try await pausa(0.4)
        guard let i = propuestas.firstIndex(where: { $0.id == id }) else { throw KithError.servidor("Esa propuesta ya no existe.") }
        if !acepta {
            propuestas[i].estado = .pasada
            return propuestas[i]
        }
        // En la demo, la otra persona ya había aceptado: hay match al momento.
        let p = propuestas[i]
        let qid = "Q-\(p.id)"
        propuestas[i].estado = .match
        propuestas[i].quedadaId = qid
        if !quedadas.contains(where: { $0.id == qid }) {
            quedadas.append(DemoData.quedadaDeKith(p, yo: usuario.disponibilidad ?? []))
        }
        return propuestas[i]
    }

    func quedadas() async throws -> [Quedada] { quedadas }

    func quedada(id: String) async throws -> Quedada {
        guard let q = quedadas.first(where: { $0.id == id }) else { throw KithError.servidor("No encuentro esa quedada.") }
        return q
    }

    func proponer(quedada id: String, localId: String, hora: String) async throws -> Quedada {
        try await pausa(0.4)
        let i = try indice(id)
        quedadas[i].local = quedadas[i].locales.first { $0.id == localId }
        quedadas[i].hora = hora
        quedadas[i].propuestaPorMi = true
        quedadas[i].propuestaPor = "yo"
        quedadas[i].yoAcepto = nil
        quedadas[i].otroAcepto = nil
        // La otra persona confirma enseguida en la demo.
        quedadas[i].estado = .confirmada
        return quedadas[i]
    }

    func confirmar(quedada id: String) async throws -> Quedada {
        let i = try indice(id)
        // Propuesta de Kith: en la demo la otra persona ya ha aceptado.
        if quedadas[i].propuestaPorKith { quedadas[i].yoAcepto = true }
        quedadas[i].estado = .confirmada
        return quedadas[i]
    }

    func llegado(quedada id: String, niToken: String?) async throws -> Quedada {
        try await pausa(0.3)
        let i = try indice(id)
        quedadas[i].yoLlegado = true
        quedadas[i].otroLlegado = true
        quedadas[i].estado = .llegado
        return quedadas[i]
    }

    func tap(con otroId: String) async throws -> RespuestaTap {
        try await pausa(0.6)
        // `con` puede ser el id del otro o el de la quedada (contrato v1.1).
        let persona = DemoData.personas[otroId] ?? DemoData.personaPorDefecto(id: otroId)
        let quedada = quedadas.first { $0.id == otroId } ?? quedadas.first { $0.estado == .llegado }
        let conexion = Conexion(
            id: "C-\(UUID().uuidString.prefix(6))", otra: persona,
            donde: quedada?.local?.nombre ?? "En persona",
            cuando: ISO8601DateFormatter().string(from: .now),
            pregunta: quedada?.pregunta ?? "¿En qué estás trabajando ahora mismo?",
            servido: nil, origen: quedada == nil ? .encuentro : .quedada, comunidad: "Comunidad Nova")
        if let quedada, let i = quedadas.firstIndex(where: { $0.id == quedada.id }) {
            quedadas[i].estado = .conectados
        }
        conexiones.insert(conexion, at: 0)
        return RespuestaTap(estado: .conectados, conexion: conexion)
    }

    func red() async throws -> [Conexion] { conexiones }

    func valorar(conexion id: String, servido: Bool) async throws -> Conexion {
        guard let i = conexiones.firstIndex(where: { $0.id == id }) else { throw KithError.servidor("No encuentro esa conexión.") }
        conexiones[i].servido = servido
        return conexiones[i]
    }

    func eventoActual() async throws -> Evento? { DemoData.evento }

    func checkin(evento id: String) async throws { try await pausa(0.3) }

    func sala(evento id: String) async throws -> Sala { Sala(propuestas: DemoData.sala) }

    func agitar(evento id: String, en: Date) async throws -> RespuestaAgitar {
        try await pausa(0.8)
        let p = DemoData.sala[0]
        return RespuestaAgitar(otro: p.otro, propuesta: p)
    }

    func demoPareja(a: String, b: String, match: Bool) async throws -> ParejaDemo {
        let p = try await responder(propuesta: "P1", acepta: match)
        return ParejaDemo(propuestaId: p.id, quedadaId: p.quedadaId)
    }

    // MARK: - Presentaciones (v1.3)

    func presentaciones() async throws -> [Presentacion] {
        try await pausa(0.3)
        return trio.vista(papel).map { [$0] } ?? []
    }

    func presentar(presentacion id: String, conCafe: Bool) async throws -> Presentacion {
        try await pausa(0.4)
        guard trio.generada, id == TrioDemo.id else { throw KithError.servidor("Esa presentación ya no existe.") }
        guard trio.estado == .sugerida else { throw KithError.servidor("Esa presentación ya está en marcha.") }
        trio.estado = .propuesta
        trio.conCafe = conCafe
        return trio.vistaDelPapel(papel)
    }

    func responder(presentacion id: String, acepta: Bool) async throws -> Presentacion {
        try await pausa(0.4)
        guard trio.generada, id == TrioDemo.id else { throw KithError.servidor("Esa presentación ya no existe.") }
        guard trio.estado == .propuesta else { throw KithError.servidor("Todavía no te la han propuesto.") }
        trio.estado = acepta ? .aceptada : .rechazada
        if acepta { aceptarPresentacion() }
        return trio.vistaDelPapel(papel)
    }

    func adelantar(conexion id: String?) async throws {
        try await pausa(0.3)
        if let id, !conexiones.contains(where: { $0.id == id }) { throw KithError.servidor("No encuentro esa conexión.") }
        guard let destino = conexiones.first(where: { $0.id == id }) ?? conexiones.first else {
            throw KithError.servidor("Todavía no tienes conexiones.")
        }
        if trio.generada, trio.conexionId != destino.id { trio = TrioDemo() }
        trio.conexionId = destino.id
        trio.bruno = destino.otra
        trio.ana = usuario.nombre.split(separator: " ").first.map(String.init) ?? usuario.nombre
        trio.generada = true
    }

    func verComo(papel nuevo: PapelPresentacion) async { papel = nuevo }

    func registro(nombre: String, email: String) async throws {
        try await pausa(0.3)
        let n = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { throw KithError.servidor("Falta tu nombre.") }
        guard Validacion.correoValido(email) else { throw KithError.servidor("Ese correo no parece válido.") }
        registros.append((n, email.trimmingCharacters(in: .whitespacesAndNewlines)))
    }

    // MARK: - Ayudas

    /// Al aceptar Carla: el contacto aparece en la red (en la demo solo hay una) y, si Ana lo propuso,
    /// nace la quedada directa entre Bruno y Carla, ya con sitio y hora y sin pantalla a ciegas.
    private func aceptarPresentacion() {
        let carla = TrioDemo.carla
        conexiones.append(Conexion(
            id: "C-\(TrioDemo.id)", otra: carla, donde: "Presentada por \(trio.ana)",
            cuando: ISO8601DateFormatter().string(from: .now), pregunta: nil, servido: nil,
            origen: .encuentro, comunidad: "Comunidad Nova"))
        guard trio.conCafe else { return }
        let otra = papel == .presentas ? trio.bruno : carla
        let hora = Franjas.horaParaQuedada(usuario.disponibilidad ?? [], ["lab-tarde"], desde: .now)
        let q = Quedada(
            id: "Q-\(TrioDemo.id)", propuestaId: TrioDemo.id,
            otro: Ficha(rol: "\(otra.puesto) · \(otra.empresa)", nivel: "", ciudad: otra.ciudad, sector: "", comunidad: "Comunidad Nova"),
            locales: DemoData.locales, local: DemoData.locales.first, hora: ISO8601DateFormatter().string(from: hora),
            propuestaPorMi: false, estado: .confirmada, yoLlegado: false, otroLlegado: false, otroNiToken: nil,
            pregunta: "¿Cómo montaste un equipo de datos desde cero?", aCiegas: false)
        quedadas.append(q)
        trio.quedadaId = q.id
    }

    private func indice(_ id: String) throws -> Int {
        guard let i = quedadas.firstIndex(where: { $0.id == id }) else { throw KithError.servidor("No encuentro esa quedada.") }
        return i
    }

    private func pausa(_ s: Double = 0.4) async throws {
        try await Task.sleep(for: .seconds(s))
    }
}

nonisolated enum DemoData {
    static let personaDemoId = "R007"
    static let semana = "2026-W50"

    static let usuario = Usuario(
        id: "R007", nombre: "Marta Ruiz", puesto: "Product Designer", empresa: "ex-Glovo", ciudad: "Madrid",
        fotoUrl: nil,
        busca: ["Pasar a producto en una startup de logística"],
        ofrece: ["Diseño de producto y research con usuarios"],
        regla: "Directa y por la mañana", novaImportado: true,
        disponibilidad: ["lab-manana", "lab-tarde", "fin-manana"],
        comunidades: ["Comunidad Nova"])

    /// Disponibilidad fija de la otra persona de cada propuesta (como el kit en el servidor).
    static let disponibilidadDe: [String: [String]] = [
        "P1": ["lab-tarde", "fin-comida"], "P2": ["lab-comida", "fin-manana"], "P3": ["lab-manana", "lab-tarde"],
    ]

    /// Al hacer match Kith ya trae sitio (el primero: patrocinado) y la primera franja común.
    static func quedadaDeKith(_ p: Propuesta, yo: [String], ahora: Date = .now) -> Quedada {
        let hora = Franjas.horaParaQuedada(yo, disponibilidadDe[p.id] ?? ["lab-tarde"], desde: ahora)
        return Quedada(
            id: "Q-\(p.id)", propuestaId: p.id, otro: p.otro, locales: locales,
            local: locales.first, hora: ISO8601DateFormatter().string(from: hora), propuestaPorMi: false, estado: .propuesta,
            yoLlegado: false, otroLlegado: false, otroNiToken: nil, pregunta: p.pregunta,
            propuestaPor: "kith", yoAcepto: false, otroAcepto: true)
    }

    static let preguntasEntrevista = [
        "Ya sé de dónde vienes. Si mañana pudieras tomarte un café con alguien que te desbloquee algo, ¿quién sería y para qué?",
        "Y al revés: ¿en qué te suele pedir consejo la gente? Lo que a ti te sale fácil y a otros les cuesta.",
        "Última: cuando te escribe alguien que no conoces, ¿qué hace que le contestes?",
    ]

    static let locales = [
        Local(id: "L1", nombre: "Café Comercial", barrio: "Glorieta de Bilbao", minutosA: 6, minutosB: 6,
              patrocinado: true, oferta: "Primera consumición −20 %", fotoUrl: nil, lat: 40.4290, lon: -3.7020),
        Local(id: "L2", nombre: "La Bicicleta", barrio: "Malasaña", minutosA: 8, minutosB: 9,
              patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.4262, lon: -3.7048),
        Local(id: "L3", nombre: "Federal Café", barrio: "Pl. Comendadoras", minutosA: 11, minutosB: 10,
              patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.4275, lon: -3.7090),
    ]

    static let propuestas = [
        Propuesta(
            id: "P1",
            otro: Ficha(rol: "Product Lead en logística", nivel: "Senior", ciudad: "Madrid", sector: "Logística", distanciaKm: 1.2),
            porqueParaTi: "Lleva 4 años haciendo producto en una startup de última milla: te cuenta cómo es por dentro.",
            porqueParaElOtro: "Busca diseñadores para su equipo este trimestre: tú encajas con lo que pide.",
            pregunta: "¿Qué separa a un buen PM de logística de uno de e-commerce?",
            citas: [Cita(campo: "experiencia", texto: "Product Lead · 4 años en última milla")],
            estado: .pendiente, quedadaId: nil, semana: semana,
            encajeParaTi: 92, encajeParaElOtro: 84,
            teAporta: ["Producto", "Logística", "Mentoría"], leAportas: ["Diseño y UX", "Research"], comunidad: "Comunidad Nova"),
        Propuesta(
            id: "P2",
            otro: Ficha(rol: "Fundadora · SaaS para restaurantes", nivel: "Fundador/a", ciudad: "Madrid", sector: "SaaS", distanciaKm: 3),
            porqueParaTi: "Ha pasado de diseño a fundar: sabe qué cuesta dar el salto a producto.",
            porqueParaElOtro: "Necesita a alguien que le revise el onboarding antes de su próxima ronda.",
            pregunta: "¿Qué fue lo primero que dejaste de diseñar al fundar?",
            citas: [Cita(campo: "busca", texto: "Feedback de diseño en el onboarding")],
            estado: .pendiente, quedadaId: nil, semana: semana,
            encajeParaTi: 81, encajeParaElOtro: 88,
            teAporta: ["Dar el salto", "Asesorar startup"], leAportas: ["Onboarding", "Diseño y UX", "Mirada fresca"], comunidad: "Comunidad Nova"),
        Propuesta(
            id: "P3",
            otro: Ficha(rol: "Ingeniero de datos", nivel: "Mid", ciudad: "Madrid", sector: "Movilidad", distanciaKm: 0.8),
            porqueParaTi: "Trabaja con datos de rutas en tiempo real: te da el lado técnico de la logística.",
            porqueParaElOtro: "Quiere aprender research con usuarios para sus dashboards internos.",
            pregunta: "¿Qué dato de una ruta dice más de lo que parece?",
            citas: [Cita(campo: "ofrece", texto: "Datos de rutas en tiempo real")],
            estado: .pendiente, quedadaId: nil, semana: semana,
            encajeParaTi: 74, encajeParaElOtro: 79,
            teAporta: ["Datos e IA", "Logística"], leAportas: ["Research", "Dashboards"], comunidad: "Comunidad Nova"),
    ]

    static let personas: [String: PersonaRevelada] = [
        "R112": PersonaRevelada(id: "R112", nombre: "Lucía Ferrer", fotoUrl: nil, puesto: "Product Lead", empresa: "Paack", ciudad: "Madrid"),
    ]

    /// En la demo, la persona del otro lado de la quedada.
    static let otroDeLaQuedada = "R112"

    static func personaPorDefecto(id: String) -> PersonaRevelada {
        personas[otroDeLaQuedada] ?? PersonaRevelada(id: id, nombre: "Persona de demo", fotoUrl: nil, puesto: "", empresa: "", ciudad: "Madrid")
    }

    static let conexiones = [
        Conexion(id: "C1", otra: PersonaRevelada(id: "R045", nombre: "Diego Martín", fotoUrl: nil, puesto: "Engineering Manager", empresa: "Cabify", ciudad: "Madrid"),
                 donde: "La Bicicleta", cuando: "2026-12-03T09:30:00Z", pregunta: "¿Cómo montas un equipo de cero?", servido: true, origen: .quedada, comunidad: "Comunidad Nova"),
        Conexion(id: "C2", otra: PersonaRevelada(id: "R088", nombre: "Irene Sanz", fotoUrl: nil, puesto: "UX Researcher", empresa: "Idealista", ciudad: "Madrid"),
                 donde: "South Summit", cuando: "2026-11-20T17:00:00Z", pregunta: nil, servido: nil, origen: .evento, comunidad: "Comunidad Nova"),
    ]

    /// Solo para `-kithPantalla quedadas…`: una confirmada para mañana, una eligiendo sitio y otra propuesta.
    static func quedadasDeEjemplo(now: Date = .now) -> [Quedada] {
        let cal = Calendar.current
        let iso = ISO8601DateFormatter()
        func en(_ dias: Int, _ h: Int, _ m: Int) -> String {
            let dia = cal.date(byAdding: .day, value: dias, to: now) ?? now
            return iso.string(from: cal.date(bySettingHour: h, minute: m, second: 0, of: dia) ?? dia)
        }
        func quedada(_ p: Propuesta, _ estado: EstadoQuedada, local: Local?, hora: String?, porMi: Bool?) -> Quedada {
            Quedada(id: "Q-\(p.id)", propuestaId: p.id, otro: p.otro, locales: locales, local: local, hora: hora,
                    propuestaPorMi: porMi, estado: estado, yoLlegado: false, otroLlegado: false, otroNiToken: nil, pregunta: p.pregunta)
        }
        return [
            quedada(propuestas[0], .confirmada, local: locales[0], hora: en(1, 9, 0), porMi: true),
            quedada(propuestas[1], .eligiendo, local: nil, hora: nil, porMi: nil),
            quedadaDeKith(propuestas[2], yo: usuario.disponibilidad ?? [], ahora: now),
        ]
    }

    static let evento = Evento(id: "E001", nombre: "Hackathon Claude × Nova", lugar: "Nova House", asistentes: 38,
                              lat: 40.459, lon: -3.7, radioM: 250)

    static let sala = [
        Propuesta(
            id: "PE1",
            otro: Ficha(rol: "Diseñadora de producto · Karumi", nivel: "Senior", ciudad: "Madrid", sector: "Marketplaces", distanciaKm: 0.006),
            porqueParaTi: "Busca a alguien con tu experiencia en marketplaces.",
            porqueParaElOtro: "Le puedes contar cómo se diseña para repartidores.",
            pregunta: "¿Qué pantalla de un marketplace rehaces siempre?",
            citas: [], estado: .pendiente, quedadaId: nil, semana: semana,
            encajeParaTi: 86, encajeParaElOtro: 80, teAporta: ["Marketplaces"], leAportas: ["Diseño y UX"], comunidad: "Comunidad Nova"),
        Propuesta(
            id: "PE2",
            otro: Ficha(rol: "Fundador · HR tech", nivel: "Fundador/a", ciudad: "Madrid", sector: "HR tech", distanciaKm: 0.012),
            porqueParaTi: "Quiere probar su piloto con perfiles como el tuyo.",
            porqueParaElOtro: "Le das feedback de diseño honesto en diez minutos.",
            pregunta: "¿Qué te haría cambiar de trabajo mañana?",
            citas: [], estado: .pendiente, quedadaId: nil, semana: semana,
            encajeParaTi: 72, encajeParaElOtro: 83, teAporta: ["Piloto"], leAportas: ["Feedback"], comunidad: "Comunidad Nova"),
    ]
}
