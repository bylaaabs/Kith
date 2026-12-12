#if DEBUG
import SwiftUI

/// Escenas de demo para capturar la pantalla sin navegar. Quien integre la pantalla puede engancharla a
/// `-kithPantalla presentaciones-<caso>` (casos: lista, cargando, error, vacia, ana, bruno, bruno-espera,
/// bruno-revelado, carla, carla-pasa, detalle-ana, detalle-carla).
struct PresentacionesCaptura: View {
    let caso: String

    var body: some View {
        Group {
            switch caso {
            case "cargando": PresentacionesView(carga: .cargando)
            case "error": PresentacionesView(carga: .error)
            case "vacia": PresentacionesView(carga: .datos([]))
            case "lista":
                PresentacionesView(carga: .datos([
                    PresentacionEjemplos.ana(.sugerida),
                    PresentacionEjemplos.bruno(.sugerida),
                    PresentacionEjemplos.carla(.propuesta),
                    PresentacionEjemplos.ana(.propuesta, caducada: true),
                ]))
            case "detalle-ana": detalle(PresentacionEjemplos.ana(.sugerida))
            case "detalle-carla": detalle(PresentacionEjemplos.carla(.propuesta))
            case "detalle-bruno": detalle(PresentacionEjemplos.bruno(.sugerida))
            default: ficha
            }
        }
        .background { FondoKith(fondo: caso.hasPrefix("detalle") ? .match : .red) }
        .preferredColorScheme(.dark)
    }

    private func detalle(_ vista: PresentacionVista) -> some View {
        FondoKith(fondo: .match).sheet(isPresented: .constant(true)) { PresentacionDetalle(vista: vista) }
    }

    private var ficha: some View {
        let vista: PresentacionVista = switch caso {
        case "ana": PresentacionEjemplos.ana(.sugerida)
        case "ana-espera": PresentacionEjemplos.ana(.propuesta)
        case "bruno": PresentacionEjemplos.bruno(.sugerida)
        case "bruno-espera": PresentacionEjemplos.bruno(.propuesta)
        case "bruno-revelado": PresentacionEjemplos.bruno(.aceptada)
        case "carla-pasa": PresentacionEjemplos.carla(.rechazada)
        default: PresentacionEjemplos.carla(.propuesta)
        }
        return ScrollView { PresentacionCard(vista: vista).padding(Red.margin) }
    }
}
#endif
