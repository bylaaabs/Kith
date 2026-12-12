import Foundation

/// Disponibilidad por franjas (contrato v1.2): entre semana o fin de semana × mañana, comida o tarde.
/// Ids como el servidor: "lab-manana", "fin-tarde"… La hora que se propone es la de `server/api/huecos.ts`.
nonisolated enum Franjas {
    struct Dia: Hashable, Sendable { let id: String; let titulo: String }
    struct Momento: Hashable, Sendable { let id: String; let titulo: String; let horas: String; let icono: String; let hora: Int; let minuto: Int }

    static let dias = [Dia(id: "lab", titulo: "Entre semana"), Dia(id: "fin", titulo: "Fin de semana")]
    static let momentos = [
        Momento(id: "manana", titulo: "Mañana", horas: "9-12", icono: "sun.max", hora: 10, minuto: 0),
        Momento(id: "comida", titulo: "Comida", horas: "13-16", icono: "fork.knife", hora: 13, minuto: 30),
        Momento(id: "tarde", titulo: "Tarde", horas: "17-20", icono: "sunset", hora: 18, minuto: 0),
    ]
    static let todas: [String] = dias.flatMap { d in momentos.map { "\(d.id)-\($0.id)" } }

    static let zona = TimeZone(identifier: "Europe/Madrid") ?? .current

    static func id(_ dia: Dia, _ momento: Momento) -> String { "\(dia.id)-\(momento.id)" }

    /// Solo ids conocidos, sin repetir y en orden fijo.
    static func normalizar(_ ids: some Sequence<String>) -> [String] {
        let pedidos = Set(ids)
        return todas.filter(pedidos.contains)
    }

    /// "Entre semana: mañana y tarde · Fin de semana: comida".
    static func resumen(_ ids: [String]) -> String {
        let set = Set(ids)
        let partes = dias.compactMap { d -> String? in
            let m = momentos.filter { set.contains(id(d, $0)) }.map { $0.titulo.lowercased() }
            guard !m.isEmpty else { return nil }
            let lista = m.count > 1 ? m.dropLast().joined(separator: ", ") + " y " + m.last! : m[0]
            return "\(d.titulo): \(lista)"
        }
        return partes.isEmpty ? "Sin franjas" : partes.joined(separator: " · ")
    }

    /// Como el servidor: primera franja común en los próximos 7 días (al menos 1 h después);
    /// si no hay, la primera de cualquiera de los dos; si no, mañana a las 18:00.
    static func horaParaQuedada(_ a: [String], _ b: [String], desde ahora: Date) -> Date {
        let comun = Set(a).intersection(b)
        if let d = candidatos(comun, desde: ahora).first { return d }
        if let d = candidatos(Set(a).union(b), desde: ahora).first { return d }
        let cal = calendario
        let manana = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: ahora)) ?? ahora
        return cal.date(bySettingHour: 18, minute: 0, second: 0, of: manana) ?? manana
    }

    private static var calendario: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = zona
        return c
    }

    private static func candidatos(_ franjas: Set<String>, desde ahora: Date) -> [Date] {
        guard !franjas.isEmpty else { return [] }
        let cal = calendario
        let hoy = cal.startOfDay(for: ahora)
        var out: [Date] = []
        for i in 0...7 {
            guard let dia = cal.date(byAdding: .day, value: i, to: hoy) else { continue }
            let tipo = cal.isDateInWeekend(dia) ? "fin" : "lab"
            for m in momentos where franjas.contains("\(tipo)-\(m.id)") {
                if let d = cal.date(bySettingHour: m.hora, minute: m.minuto, second: 0, of: dia), d >= ahora.addingTimeInterval(3600) {
                    out.append(d)
                }
            }
        }
        return out
    }
}

extension Formato {
    /// Para "Kith os propone": "hoy 18:00", "mañana 10:00", "jueves 18:00" o "jueves 17 dic, 18:00" si es más allá de 6 días.
    static func diaYHora(_ iso: String?, ahora: Date = .now, calendario cal: Calendar = .current) -> String? {
        guard let d = fecha(iso) else { return nil }
        let es = Locale(identifier: "es_ES")
        var f = Date.FormatStyle(locale: es, calendar: cal, timeZone: cal.timeZone)
        let hora = d.formatted(f.hour(.twoDigits(amPM: .omitted)).minute())
        if cal.isDate(d, inSameDayAs: ahora) { return "hoy \(hora)" }
        if let m = cal.date(byAdding: .day, value: 1, to: ahora), cal.isDate(d, inSameDayAs: m) { return "mañana \(hora)" }
        f = Date.FormatStyle(locale: es, calendar: cal, timeZone: cal.timeZone)
        let dias = cal.dateComponents([.day], from: cal.startOfDay(for: ahora), to: cal.startOfDay(for: d)).day ?? 0
        if dias > 0, dias < 7 { return "\(d.formatted(f.weekday(.wide))) \(hora)" }
        return "\(d.formatted(f.weekday(.wide).day().month(.abbreviated))), \(hora)"
    }
}
