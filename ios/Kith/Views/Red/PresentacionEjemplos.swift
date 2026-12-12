import SwiftUI

/// Datos de ejemplo para previews y capturas. Personajes de la demo: Ana presenta a Carla con Bruno.
/// Cada lado dice algo concreto y distinto: Carla montó un equipo de datos; Bruno puede darle tiendas donde probar.
enum PresentacionEjemplos {
    static let ana = PresentacionVista.Persona(nombre: "Ana")
    static let bruno = PresentacionVista.Persona(nombre: "Bruno")
    static let carla = PresentacionVista.Persona(nombre: "Carla Núñez")

    /// Para Ana: solo el porqué, en una línea. Sin citas de Bruno (se las dijo a Kith, no a ella).
    static let porqueAna = PresentacionVista.Porque(
        frase: "Carla montó un equipo de datos de 0 a 5 personas sin contratar de más. Bruno quiere hacer lo mismo en su empresa de logística."
    )

    /// Para Bruno (sin nombre ni cara de Carla hasta que acepte). La cita son palabras suyas.
    static let porqueBruno = PresentacionVista.Porque(
        frase: "Montó un equipo de datos de 0 a 5 personas sin contratar de más. Justo lo que quieres hacer.",
        leAportas: "Acceso a 40 tiendas donde probar su producto.",
        teAporta: "Cómo se organizó para crecer el equipo sin perder el ritmo.",
        cita: "Quiero montar un equipo de datos sin contratar de más.",
        citaDe: "Palabras tuyas"
    )

    /// Para Carla. La cita son palabras suyas, no de Bruno.
    static let porqueCarla = PresentacionVista.Porque(
        frase: "Bruno quiere montar un equipo de datos sin contratar de más. Tú ya lo hiciste.",
        leAportas: "Cómo organizaste el equipo de 0 a 5 sin contratar de más.",
        teAporta: "Acceso a 40 tiendas donde probar tu producto.",
        cita: "Monté el equipo de datos de 0 a 5 sin contratar de más.",
        citaDe: "Palabras tuyas"
    )

    private static let jueves = Calendar.current.date(byAdding: .day, value: 2, to: .now)
    private static let ayer = Calendar.current.date(byAdding: .day, value: -1, to: .now)

    static func ana(_ estado: PresentacionVista.Estado, conCafe: Bool = true, caducada: Bool = false) -> PresentacionVista {
        .init(id: "ana-\(estado)-\(conCafe)\(caducada ? "-caducada" : "")", papel: .presentas, estado: estado,
              quien: bruno, otra: carla, porque: porqueAna, conCafe: conCafe,
              plazo: "el jueves", venceEl: caducada ? ayer : jueves)
    }

    static func bruno(_ estado: PresentacionVista.Estado, conCafe: Bool = true) -> PresentacionVista {
        .init(id: "bruno-\(estado)-\(conCafe)", papel: .recibes, estado: estado, quien: ana,
              otra: estado == .aceptada ? carla : nil, porque: porqueBruno, conCafe: conCafe,
              quedadaId: estado == .aceptada && conCafe ? "q1" : nil)
    }

    static func carla(_ estado: PresentacionVista.Estado, conCafe: Bool = true) -> PresentacionVista {
        .init(id: "carla-\(estado)-\(conCafe)", papel: .tePresentan, estado: estado, quien: ana, otra: bruno,
              porque: porqueCarla, conCafe: conCafe, quedadaId: estado == .aceptada && conCafe ? "q1" : nil,
              plazo: "el jueves", venceEl: jueves)
    }
}

#if DEBUG
#Preview("Ana, sugerida") { ejemplo(PresentacionEjemplos.ana(.sugerida)) }
#Preview("Ana, propuesta") { ejemplo(PresentacionEjemplos.ana(.propuesta)) }
#Preview("Ana, aceptada") { ejemplo(PresentacionEjemplos.ana(.aceptada)) }
#Preview("Bruno, sugerida") { ejemplo(PresentacionEjemplos.bruno(.sugerida)) }
#Preview("Bruno, propuesta") { ejemplo(PresentacionEjemplos.bruno(.propuesta)) }
#Preview("Bruno, revelado") { ejemplo(PresentacionEjemplos.bruno(.aceptada)) }
#Preview("Carla, propuesta") { ejemplo(PresentacionEjemplos.carla(.propuesta)) }
#Preview("Carla, aceptada") { ejemplo(PresentacionEjemplos.carla(.aceptada)) }
#Preview("Carla, pasó") { ejemplo(PresentacionEjemplos.carla(.rechazada)) }
#Preview("Pantalla, cargando") { PresentacionesView(carga: .cargando).background { FondoKith(fondo: .red) }.preferredColorScheme(.dark) }
#Preview("Pantalla, error") { PresentacionesView(carga: .error).background { FondoKith(fondo: .red) }.preferredColorScheme(.dark) }
#Preview("Pantalla, vacía") { PresentacionesView(carga: .datos([])).background { FondoKith(fondo: .red) }.preferredColorScheme(.dark) }
#Preview("Pantalla, con datos") {
    PresentacionesView(carga: .datos([PresentacionEjemplos.ana(.sugerida), PresentacionEjemplos.carla(.propuesta)]))
        .background { FondoKith(fondo: .red) }
        .preferredColorScheme(.dark)
}

private func ejemplo(_ vista: PresentacionVista) -> some View {
    ScrollView { PresentacionCard(vista: vista).padding(Red.margin) }
        .background { FondoKith(fondo: .match) }
        .preferredColorScheme(.dark)
}
#endif
