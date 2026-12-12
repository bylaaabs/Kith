import Foundation
import Observation

/// Una respuesta de un toque: el texto del chip y la frase con contenido que se manda al motor.
nonisolated struct OpcionAlta: Hashable, Identifiable, Sendable {
    let texto: String
    let frase: String
    /// Ejemplo de lo que se puede concretar en "¿En qué?".
    let ejemplo: String
    var id: String { texto }
}

nonisolated enum OpcionesAlta {
    static let busca: [OpcionAlta] = [
        .init(texto: "Un cofundador técnico", frase: "un cofundador técnico", ejemplo: "en fintech B2B"),
        .init(texto: "Alguien que ya haya hecho lo que quiero hacer", frase: "alguien que ya haya hecho lo que quiero hacer", ejemplo: "en montar un SaaS"),
        .init(texto: "Mi primer cliente", frase: "mi primer cliente", ejemplo: "en clínicas privadas"),
        .init(texto: "Contratar a alguien", frase: "contratar a alguien", ejemplo: "para producto y diseño"),
        .init(texto: "Inversión", frase: "inversión para mi proyecto", ejemplo: "en fase pre-seed"),
        .init(texto: "Cambiar de sector", frase: "cambiar de sector", ejemplo: "a fintech"),
        .init(texto: "Un mentor", frase: "un mentor con más recorrido", ejemplo: "en ventas B2B"),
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

    static let roles = ["Fundador/a", "Product manager", "Ingeniero/a", "Diseñador/a", "Consultor/a", "Estudiante"]
    static let ciudades = ["Madrid", "Barcelona", "Valencia", "Sevilla"]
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

/// Estado del alta sin chat: qué pasos hay, qué ha contestado y por dónde va.
@Observable
final class AltaModel {
    enum Paso: Hashable { case nombre, perfil, rol, busca, ofrece, regla }

    private(set) var pasos: [Paso]
    var indice = 0

    var nombre = ""
    var rol: String
    var ciudad: String
    var buscaElegidas: [OpcionAlta] = []
    var buscaDetalle = ""
    var ofreceElegidas: [OpcionAlta] = []
    var ofreceDetalle = ""
    var reglaElegidas: [String] = []
    /// Error del servidor que hay que enseñar en el paso que toca.
    var errorPaso: [Paso: String] = [:]

    /// Perfil que viene de Nova (Apple): solo hay que confirmarlo.
    let importado: Usuario?

    init(tieneSesion: Bool, usuario: Usuario?) {
        let nova = usuario?.novaImportado == true ? usuario : nil
        importado = nova
        rol = usuario?.puesto ?? ""
        ciudad = (usuario?.ciudad.isEmpty == false ? usuario?.ciudad : nil) ?? "Madrid"
        var p: [Paso] = []
        if !tieneSesion { p.append(.nombre) }
        p.append(nova != nil ? .perfil : .rol)
        p += [.busca, .ofrece, .regla]
        pasos = p
    }

    var paso: Paso { pasos[min(indice, pasos.count - 1)] }
    var esUltimo: Bool { indice >= pasos.count - 1 }
    var progreso: Double { Double(indice + 1) / Double(pasos.count) }

    /// "Cambiar" en el perfil de Nova: se añade el paso de rol y ciudad justo después.
    func corregirPerfil() {
        guard let i = pasos.firstIndex(of: .perfil), !pasos.contains(.rol) else { return }
        pasos.insert(.rol, at: i + 1)
    }

    func avanzar() { if indice < pasos.count - 1 { indice += 1 } }
    func retroceder() { if indice > 0 { indice -= 1 } }

    var busca: [String] { Frases.lista(elegidas: buscaElegidas, detalle: buscaDetalle) }
    var ofrece: [String] { Frases.lista(elegidas: ofreceElegidas, detalle: ofreceDetalle, coma: true) }
    var regla: String? { Frases.regla(reglaElegidas) }
    var rolLimpio: String { rol.trimmingCharacters(in: .whitespacesAndNewlines) }
    var ciudadLimpia: String { ciudad.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Qué falta para pasar de este paso (nil si se puede seguir).
    var puedeSeguir: Bool {
        switch paso {
        case .nombre: nombre.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
        case .perfil: true
        case .rol: !rolLimpio.isEmpty && !ciudadLimpia.isEmpty
        case .busca: !busca.isEmpty
        case .ofrece: !ofrece.isEmpty
        case .regla: true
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

    /// Pasa el error 400 del servidor al paso de busca u ofrece.
    func paso(paraError texto: String) -> Paso? {
        let t = texto.lowercased()
        if t.contains("qué buscas") { return .busca }
        if t.contains("ofrecer") || t.contains("ayuda") { return .ofrece }
        return nil
    }
}
