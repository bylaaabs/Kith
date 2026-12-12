import SwiftUI

/// Datos de ejemplo para previews y capturas. Personajes de la demo: Ana presenta a Carla con Bruno.
enum PresentacionEjemplos {
    static let ana = PresentacionVista.Persona(nombre: "Ana", puesto: "Ingeniera de datos")
    static let bruno = PresentacionVista.Persona(nombre: "Bruno", puesto: "Fundador de una startup de logística")
    static let carla = PresentacionVista.Persona(nombre: "Carla Núñez", puesto: "Responsable de producto en Nova")
    static let brunoSoloNombre = PresentacionVista.Persona(nombre: "Bruno")

    /// Para Bruno (sin nombre ni cara de Carla hasta que acepte).
    static let porque = PresentacionVista.Porque(
        frase: "Montó desde cero el equipo de datos que buscas. Y le falta justo lo que tú ya resolviste.",
        leAportas: "Cómo escalar un primer equipo de datos sin contratar de más.",
        teAporta: "Tres años midiendo producto con pocos datos y mucha prisa.",
        cita: "Busco a alguien que haya montado un equipo de datos desde cero.",
        citaDe: "Palabras tuyas"
    )

    /// Para Carla.
    static let porqueCarla = PresentacionVista.Porque(
        frase: "Bruno busca a alguien que haya montado un equipo de datos desde cero. Tú lo hiciste.",
        leAportas: "Tres años midiendo producto con pocos datos y mucha prisa.",
        teAporta: "Cómo escalar un primer equipo de datos sin contratar de más.",
        cita: "Busco a alguien que haya montado un equipo de datos desde cero.",
        citaDe: "Lo dijo Bruno"
    )

    static let porqueAna = PresentacionVista.Porque(
        frase: "Carla montó el equipo de datos que Bruno busca. Y a ella le falta justo lo que Bruno ya resolvió.",
        cita: "Busco a alguien que haya montado un equipo de datos desde cero.",
        citaDe: "Lo dijo Bruno"
    )

    static func ana(_ estado: PresentacionVista.Estado) -> PresentacionVista {
        .init(id: "ana-\(estado)", papel: .presentas, estado: estado, quien: bruno, otra: carla, porque: porqueAna)
    }

    static func bruno(_ estado: PresentacionVista.Estado) -> PresentacionVista {
        .init(id: "bruno-\(estado)", papel: .recibes, estado: estado, quien: ana,
              otra: estado == .aceptada ? carla : nil, porque: porque)
    }

    static func carla(_ estado: PresentacionVista.Estado) -> PresentacionVista {
        .init(id: "carla-\(estado)", papel: .tePresentan, estado: estado, quien: ana, otra: brunoSoloNombre, porque: porqueCarla)
    }
}

#if DEBUG
#Preview("Ana, sugerida") { ejemplo(PresentacionEjemplos.ana(.sugerida)) }
#Preview("Ana, propuesta") { ejemplo(PresentacionEjemplos.ana(.propuesta)) }
#Preview("Ana, aceptada") { ejemplo(PresentacionEjemplos.ana(.aceptada)) }
#Preview("Ana, rechazada (se ve en espera)") { ejemplo(PresentacionEjemplos.ana(.rechazada)) }
#Preview("Bruno, sugerida") { ejemplo(PresentacionEjemplos.bruno(.sugerida)) }
#Preview("Bruno, propuesta") { ejemplo(PresentacionEjemplos.bruno(.propuesta)) }
#Preview("Bruno, revelado") { ejemplo(PresentacionEjemplos.bruno(.aceptada)) }
#Preview("Bruno, rechazada (se ve en espera)") { ejemplo(PresentacionEjemplos.bruno(.rechazada)) }
#Preview("Carla, sugerida") { ejemplo(PresentacionEjemplos.carla(.sugerida)) }
#Preview("Carla, aceptada") { ejemplo(PresentacionEjemplos.carla(.aceptada)) }
#Preview("Carla, pasó") { ejemplo(PresentacionEjemplos.carla(.rechazada)) }
#Preview("Compactas") {
    VStack(spacing: 12) {
        PresentacionCompacta(vista: PresentacionEjemplos.ana(.sugerida))
        PresentacionCompacta(vista: PresentacionEjemplos.bruno(.sugerida))
        PresentacionCompacta(vista: PresentacionEjemplos.carla(.sugerida))
    }
    .padding(Theme.margin)
    .frame(maxHeight: .infinity)
    .background(Red.fondo)
    .preferredColorScheme(.dark)
}
#Preview("Pantalla, cargando") { PresentacionesView(carga: .cargando).preferredColorScheme(.dark) }
#Preview("Pantalla, error") { PresentacionesView(carga: .error).preferredColorScheme(.dark) }
#Preview("Pantalla, vacía") { PresentacionesView(carga: .datos([])).preferredColorScheme(.dark) }
#Preview("Pantalla, con datos") {
    PresentacionesView(carga: .datos([PresentacionEjemplos.ana(.sugerida), PresentacionEjemplos.carla(.sugerida)]))
        .preferredColorScheme(.dark)
}

private func ejemplo(_ vista: PresentacionVista) -> some View {
    ScrollView { PresentacionCard(vista: vista).padding(Theme.margin) }
        .background(Red.fondo)
        .preferredColorScheme(.dark)
}
#endif
