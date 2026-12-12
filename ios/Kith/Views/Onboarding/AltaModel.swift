import Foundation
import Observation

/// Una respuesta de un toque: el texto del chip y la frase con contenido que se manda al motor.
nonisolated struct OpcionAlta: Hashable, Identifiable, Sendable {
    let texto: String
    let frase: String
    /// Ejemplo de lo que se puede concretar en "¿En qué?".
    let ejemplo: String
    /// Si no es nil, la frase solo vale con un área ("un mentor en %@"): sin área el motor propone gente sin relación.
    var plantilla: String? = nil
    var id: String { texto }

    /// La frase con el área puesta (o la frase a secas si no necesita área).
    func frase(area: String) -> String {
        guard let plantilla, !area.isEmpty else { return frase }
        return plantilla.replacingOccurrences(of: "%@", with: area)
    }
}

nonisolated enum OpcionesAlta {
    static let busca: [OpcionAlta] = [
        .init(texto: "Un cofundador técnico", frase: "un cofundador técnico", ejemplo: "en fintech B2B"),
        .init(texto: "Alguien que ya haya hecho lo que quiero hacer", frase: "alguien que ya haya hecho lo que quiero hacer", ejemplo: "en montar un SaaS", plantilla: "alguien que ya haya dado el salto a %@"),
        .init(texto: "Mi primer cliente", frase: "mi primer cliente", ejemplo: "en clínicas privadas"),
        .init(texto: "Contratar a alguien", frase: "contratar a alguien", ejemplo: "para producto y diseño", plantilla: "contratar a alguien de %@"),
        .init(texto: "Inversión", frase: "inversión para mi proyecto", ejemplo: "en fase pre-seed"),
        .init(texto: "Cambiar de sector", frase: "cambiar de sector", ejemplo: "a fintech", plantilla: "cambiar de sector a %@"),
        .init(texto: "Un mentor", frase: "un mentor con más recorrido", ejemplo: "en ventas B2B", plantilla: "un mentor en %@"),
        .init(texto: "Alguien con quien pensar en voz alta", frase: "alguien con quien contrastar ideas", ejemplo: "sobre IA aplicada"),
    ]

    static let ofrece: [OpcionAlta] = [
        .init(texto: "Producto y diseño", frase: "experiencia en producto y diseño", ejemplo: "apps móviles"),
        .init(texto: "Ventas y primeros clientes", frase: "experiencia en ventas y primeros clientes", ejemplo: "B2B para sanidad"),
        .init(texto: "Código e ingeniería", frase: "experiencia en código e ingeniería", ejemplo: "backend en Python"),
        .init(texto: "IA aplicada", frase: "experiencia en IA aplicada", ejemplo: "agentes de voz"),
        .init(texto: "Levantar inversión", frase: "experiencia levantando inversión", ejemplo: "una ronda seed"),
        .init(texto: "Montar un equipo", frase: "experiencia contratando y montando equipo", ejemplo: "de ingeniería"),
        .init(texto: "Marketing y marca", frase: "experiencia en marketing y marca", ejemplo: "para consumo"),
        .init(texto: "Empezar de cero", frase: "experiencia empezando un proyecto de cero", ejemplo: "sin equipo"),
    ]

    static let regla: [String] = [
        "Que vaya al grano",
        "Que me diga qué necesita",
        "Que me proponga día y hora",
        "Que sea breve y concreto",
        "Mejor por escrito que por llamada",
    ]

    /// Áreas de un toque para los chips que sin área proponen gente sin relación: (chip, palabra que entra en la frase).
    static let areas: [(texto: String, frase: String)] = [
        ("Producto", "producto"), ("Tecnología", "tecnología"), ("Datos e IA", "datos e IA"), ("Diseño", "diseño"),
        ("Ventas", "ventas"), ("Marketing", "marketing"), ("Finanzas o fintech", "finanzas o fintech"),
        ("Salud", "salud"), ("Inversión", "inversión"), ("Emprender", "emprender"),
    ]

    static let roles = ["Fundador/a", "Product manager", "Ingeniero/a", "Diseñador/a", "Inversor/a", "Estudiante"]
    static let ciudades = ["Madrid", "Barcelona", "Valencia"]
}

/// Convierte chips + detalle en frases con contenido (lo que el motor puntúa).
nonisolated enum Frases {
    private static let preposiciones = ["en", "para", "de", "del", "con", "sobre", "a", "hacia", "como", "desde"]

    /// Une la frase de un chip con lo que se concreta: "un cofundador técnico" + "fintech B2B" → "un cofundador técnico en fintech B2B".
    static func unir(_ base: String, detalle: String, coma: Bool = false) -> String {
        let d = detalle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !d.isEmpty else { return base }
        if coma { return "\(base), \(d)" }
        let primera = d.split(separator: " ").first.map { $0.lowercased() } ?? ""
        return preposiciones.contains(primera) ? "\(base) \(d)" : "\(base) en \(d)"
    }

    /// El detalle se pega a la primera opción elegida; sin chips, el detalle va solo.
    static func lista(elegidas: [OpcionAlta], detalle: String, coma: Bool = false) -> [String] {
        let d = detalle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let primera = elegidas.first else { return d.isEmpty ? [] : [d] }
        let resto = elegidas.dropFirst().map(\.frase)
        return [unir(primera.frase, detalle: d, coma: coma)] + resto
    }

    static func regla(_ elegidas: [String]) -> String? {
        elegidas.isEmpty ? nil : elegidas.joined(separator: ". ") + "."
    }
}

/// Lo que el alta guarda en el iPhone mientras no hay cuenta (se envía al firmar).
nonisolated struct BorradorAlta: Codable, Equatable, Sendable {
    var rol = ""
    var ciudad = "Madrid"
    var busca: [String] = []
    var buscaArea = ""
    var buscaDetalle = ""
    var ofrece: [String] = []
    var ofreceDetalle = ""
    var regla: [String] = []
    /// Lo que busca con sus palabras si no está en los chips (opcional en borradores viejos).
    var buscaOtro: String?
    var indice = 0

    static let clave = "kith.alta.borrador"

    static func leer(_ d: UserDefaults = .standard) -> BorradorAlta? {
        d.data(forKey: clave).flatMap { try? JSONDecoder().decode(BorradorAlta.self, from: $0) }
    }

    static func borrar(_ d: UserDefaults = .standard) { d.removeObject(forKey: clave) }
}

/// Estado del alta sin chat: qué pasos hay, qué ha contestado y por dónde va.
/// Se empieza sin cuenta: rol, busca, ofrece, regla y la carta (que se firma con Apple). La demo añade el nombre antes de firmar.
@Observable
final class AltaModel {
    enum Paso: Hashable { case rol, busca, area, ofrece, regla, carta, nombre }

    /// Segmentos de la barra de progreso (el nombre de la demo cuenta como el último).
    static let segmentos = 6

    /// El área solo sale si algún chip de busca la necesita; el nombre, solo en la demo.
    var pasos: [Paso] {
        [.rol, .busca] + (necesitaArea ? [.area] : []) + [.ofrece, .regla, .nombre, .carta]
    }
    var indice = 0 { didSet { guardar() } }

    var nombre = ""
    /// Correo para avisarte de tu café; se pide junto al nombre antes de firmar.
    var email = ""
    var emailLimpio: String { email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
    var emailValido: Bool { let e = emailLimpio; return e.contains("@") && e.split(separator: "@").last?.contains(".") == true && !e.contains(" ") }
    var rol: String { didSet { guardar() } }
    var ciudad: String { didSet { guardar() } }
    var buscaElegidas: [OpcionAlta] = [] { didSet { guardar() } }
    var buscaArea = "" { didSet { guardar() } }
    var buscaDetalle = "" { didSet { guardar() } }
    /// "Otro" en busca: hasta 10 palabras con lo que no está en los chips.
    var buscaOtro = "" { didSet { guardar() } }
    var ofreceElegidas: [OpcionAlta] = [] { didSet { guardar() } }
    var ofreceDetalle = "" { didSet { guardar() } }
    var reglaElegidas: [String] = [] { didSet { guardar() } }
    /// La carta final ya se ha abierto (hasta entonces no salen los botones de firmar).
    var cartaAbierta = false
    /// Error del servidor que hay que enseñar en el paso que toca.
    var errorPaso: [Paso: String] = [:]

    /// Perfil de Nova ya guardado en la cuenta (solo si la app se reabre con sesión).
    let importado: Usuario?
    private let almacen: UserDefaults
    private let persistir: Bool

    init(tieneSesion: Bool, usuario: Usuario?, almacen: UserDefaults = .standard, persistir: Bool = true, restaurarBorrador: Bool = false) {
        self.almacen = almacen
        self.persistir = persistir
        importado = usuario?.novaImportado == true ? usuario : nil
        rol = usuario?.puesto ?? ""
        ciudad = (usuario?.ciudad.isEmpty == false ? usuario?.ciudad : nil) ?? "Madrid"
        // Al reabrir la app el alta empieza limpia (sin chips marcados); el borrador solo se recupera si se pide.
        var recordar = persistir && !tieneSesion && restaurarBorrador
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-kithSinBorrador") { recordar = false; BorradorAlta.borrar(almacen) }
        #endif
        if recordar, let b = BorradorAlta.leer(almacen) {
            restaurar(b)
            // Ya firmada y con todo contestado: solo falta mandar la carta.
            if tieneSesion, respuestasCompletas, let carta = pasos.firstIndex(of: .carta) {
                indice = carta
                cartaAbierta = true
            }
        }
    }

    /// Todas las preguntas obligatorias contestadas.
    var respuestasCompletas: Bool {
        !rolLimpio.isEmpty && !ciudadLimpia.isEmpty && !busca.isEmpty && !ofrece.isEmpty && (!necesitaArea || !areaLimpia.isEmpty)
    }

    private func restaurar(_ b: BorradorAlta) {
        rol = b.rol
        ciudad = b.ciudad
        buscaElegidas = b.busca.compactMap { t in OpcionesAlta.busca.first { $0.texto == t } }
        buscaArea = b.buscaArea
        buscaDetalle = b.buscaDetalle
        buscaOtro = b.buscaOtro ?? ""
        ofreceElegidas = b.ofrece.compactMap { t in OpcionesAlta.ofrece.first { $0.texto == t } }
        ofreceDetalle = b.ofreceDetalle
        reglaElegidas = b.regla
        indice = min(max(b.indice, 0), pasos.count - 1)
    }

    var borrador: BorradorAlta {
        BorradorAlta(rol: rol, ciudad: ciudad, busca: buscaElegidas.map(\.texto), buscaArea: buscaArea, buscaDetalle: buscaDetalle,
                     ofrece: ofreceElegidas.map(\.texto), ofreceDetalle: ofreceDetalle, regla: reglaElegidas,
                     buscaOtro: buscaOtro.isEmpty ? nil : buscaOtro, indice: indice)
    }

    private func guardar() {
        guard persistir, let datos = try? JSONEncoder().encode(borrador) else { return }
        almacen.set(datos, forKey: BorradorAlta.clave)
    }

    /// Ya enviado: no hay nada que recordar.
    func olvidarBorrador() { BorradorAlta.borrar(almacen) }

    var paso: Paso { pasos[min(indice, pasos.count - 1)] }
    var esUltimo: Bool { indice >= pasos.count - 1 }
    /// Segmentos llenos: la barra llega con el primero ya lleno. El área cuenta como parte de busca.
    var segmentosLlenos: Int {
        min(pasos.prefix(min(indice, pasos.count - 1) + 1).filter { $0 != .area }.count, Self.segmentos)
    }

    /// Salta al paso del nombre y el correo (justo antes de la carta).
    func pedirNombre() {
        if let i = pasos.firstIndex(of: .nombre) { indice = i }
    }

    func avanzar() { if indice < pasos.count - 1 { indice += 1 } }
    func retroceder() {
        guard indice > 0 else { return }
        indice -= 1
    }

    var areaLimpia: String { buscaArea.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// Algún chip elegido necesita área: sale la fila de áreas, obligatoria.
    var necesitaArea: Bool { buscaElegidas.contains { $0.plantilla != nil } }
    /// Las elegidas con el área ya dentro de la frase ("un mentor en producto").
    private var buscaConArea: [OpcionAlta] {
        buscaElegidas.map { o in
            OpcionAlta(texto: o.texto, frase: o.frase(area: areaLimpia), ejemplo: o.ejemplo)
        }
    }
    var otroLimpio: String { buscaOtro.trimmingCharacters(in: .whitespacesAndNewlines) }
    var busca: [String] { Frases.lista(elegidas: buscaConArea, detalle: buscaDetalle) + (otroLimpio.isEmpty ? [] : [otroLimpio]) }
    var ofrece: [String] { Frases.lista(elegidas: ofreceElegidas, detalle: ofreceDetalle, coma: true) }
    var regla: String? { Frases.regla(reglaElegidas) }
    var rolLimpio: String { rol.trimmingCharacters(in: .whitespacesAndNewlines) }
    var ciudadLimpia: String { ciudad.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Lo que se enseña en la carta: las respuestas con las palabras de la persona.
    var resumenBusca: String {
        let d = buscaDetalle.trimmingCharacters(in: .whitespacesAndNewlines)
        return ([buscaConArea.map(\.frase).joined(separator: ", "), d, otroLimpio].filter { !$0.isEmpty }).joined(separator: ", ")
    }
    var resumenOfrece: String { Self.resumen(ofreceElegidas, ofreceDetalle) }
    var resumenRegla: String? { reglaElegidas.first.map { $0.prefix(1).lowercased() + $0.dropFirst() } }

    private static func resumen(_ elegidas: [OpcionAlta], _ detalle: String) -> String {
        let t = elegidas.map { $0.texto.prefix(1).lowercased() + $0.texto.dropFirst() }.joined(separator: ", ")
        let d = detalle.trimmingCharacters(in: .whitespacesAndNewlines)
        return d.isEmpty ? t : (t.isEmpty ? d : "\(t), \(d)")
    }

    /// Qué falta para pasar de este paso.
    var puedeSeguir: Bool {
        switch paso {
        case .rol: !rolLimpio.isEmpty && !ciudadLimpia.isEmpty
        case .busca: !busca.isEmpty
        case .area: !areaLimpia.isEmpty
        case .ofrece: !ofrece.isEmpty
        case .regla, .carta: true
        case .nombre: nombre.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 && emailValido
        }
    }

    func alternar(_ o: OpcionAlta, en paso: Paso) {
        switch paso {
        case .busca: buscaElegidas = Self.alternado(buscaElegidas, o)
        case .ofrece: ofreceElegidas = Self.alternado(ofreceElegidas, o)
        default: break
        }
        errorPaso[paso] = nil
    }

    func alternarRegla(_ texto: String) {
        if let i = reglaElegidas.firstIndex(of: texto) { reglaElegidas.remove(at: i) } else { reglaElegidas.append(texto) }
    }

    /// Hasta 3: la cuarta desplaza a la primera.
    static func alternado(_ lista: [OpcionAlta], _ o: OpcionAlta) -> [OpcionAlta] {
        if let i = lista.firstIndex(of: o) { return lista.enumerated().filter { $0.offset != i }.map(\.element) }
        return Array((lista + [o]).suffix(3))
    }

    static let maxPalabrasOtro = 10

    static func palabras(_ texto: String) -> Int { texto.split(whereSeparator: \.isWhitespace).count }

    /// Corta el texto en la décima palabra (deja escribir el espacio de después).
    static func recortarPalabras(_ texto: String, max: Int = maxPalabrasOtro) -> String {
        let palabras = texto.split(whereSeparator: \.isWhitespace)
        guard palabras.count > max else { return texto }
        return palabras.prefix(max).joined(separator: " ")
    }

    /// Pasa el error 400 del servidor al paso de busca u ofrece.
    func paso(paraError texto: String) -> Paso? {
        let t = texto.lowercased()
        if t.contains("qué buscas") { return .busca }
        if t.contains("ofrecer") || t.contains("ayuda") { return .ofrece }
        return nil
    }
}
