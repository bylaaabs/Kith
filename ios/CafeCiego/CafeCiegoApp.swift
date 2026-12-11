import SwiftUI

@main
struct CafeCiegoApp: App {
    var body: some Scene {
        WindowGroup {
            RaizView()
        }
    }
}

enum Paso: Hashable {
    case tarjetas
    case quedada(PerfilCiego)
    case faro(Quedada)
    case revelado(Quedada)
}

struct RaizView: View {
    @State private var ruta: [Paso] = []
    @State private var busco = ""
    @State private var ofrezco = ""

    var body: some View {
        NavigationStack(path: $ruta) {
            InicioView(busco: $busco, ofrezco: $ofrezco) {
                ruta.append(.tarjetas)
            }
            .navigationDestination(for: Paso.self) { paso in
                switch paso {
                case .tarjetas:
                    TarjetasView { perfil in ruta.append(.quedada(perfil)) }
                case .quedada(let perfil):
                    QuedadaView(perfil: perfil) { quedada in ruta.append(.faro(quedada)) }
                case .faro(let quedada):
                    FaroView(quedada: quedada) { ruta.append(.revelado(quedada)) }
                case .revelado(let quedada):
                    ReveladoView(quedada: quedada) { ruta.removeAll() }
                }
            }
        }
        .tint(Tema.acento)
        #if DEBUG
        .onAppear(perform: abrirPantallaDePrueba)
        #endif
    }

    #if DEBUG
    /// Para capturas: `SIMCTL_CHILD_PANTALLA=tarjetas xcrun simctl launch ...`
    private func abrirPantallaDePrueba() {
        let perfil = DatosDemo.perfiles[0]
        let quedada = Quedada(perfil: perfil, local: DatosDemo.locales[0], hora: DatosDemo.horas[0], colorFaro: .naranja)
        switch ProcessInfo.processInfo.environment["PANTALLA"] {
        case "tarjetas": ruta = [.tarjetas]
        case "quedada": ruta = [.tarjetas, .quedada(perfil)]
        case "faro": ruta = [.tarjetas, .quedada(perfil), .faro(quedada)]
        case "revelado": ruta = [.tarjetas, .quedada(perfil), .faro(quedada), .revelado(quedada)]
        default: break
        }
    }
    #endif
}
