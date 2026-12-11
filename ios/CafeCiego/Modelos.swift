import SwiftUI

/// Lo que ves de alguien antes de conoceros: qué hace, qué busca y qué ofrece. Sin nombre ni foto.
struct PerfilCiego: Identifiable, Hashable {
    let id: String
    let area: String
    let seniority: String
    let busca: String
    let ofrece: String
    let porque: String
    let cita: String
    let primeraPregunta: String
    /// Solo se enseña cuando los dos confirmáis que os habéis visto.
    let nombre: String
    let rol: String
}

/// Local que paga por aparecer como sitio de la quedada.
struct Local: Identifiable, Hashable {
    let id: String
    let nombre: String
    let barrio: String
    let minutosAndando: Int
    let destacado: Bool
}

struct Quedada: Hashable {
    let perfil: PerfilCiego
    let local: Local
    let hora: String
    /// Color que compartís las dos pantallas para encontraros en el local.
    let colorFaro: ColorFaro
}

enum ColorFaro: String, CaseIterable, Hashable {
    case naranja, azul, verde, amarillo

    var color: Color {
        switch self {
        case .naranja: Color(red: 0.91, green: 0.35, blue: 0.05)
        case .azul: Color(red: 0.11, green: 0.42, blue: 0.86)
        case .verde: Color(red: 0.13, green: 0.56, blue: 0.33)
        case .amarillo: Color(red: 0.96, green: 0.76, blue: 0.10)
        }
    }

    var nombre: String { rawValue }
}

enum Tema {
    static let fondo = Color(red: 0.965, green: 0.945, blue: 0.914)
    static let tinta = Color(red: 0.17, green: 0.11, blue: 0.08)
    static let suave = Color(red: 0.45, green: 0.38, blue: 0.33)
    static let tarjeta = Color.white
    static let acento = Color(red: 0.91, green: 0.35, blue: 0.05)
}
