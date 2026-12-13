import UIKit

/// Yo › Demo › «Simular el encuentro»: el encuentro se alimenta con una distancia y un rumbo simulados
/// (`SimulacionEncuentro`) en cualquier servidor, para pulir la flecha, la mesa y el tap sin el otro iPhone.
/// Dura solo mientras la app está abierta: no se guarda, para que un iPhone no se quede simulando en un café
/// real (la simulación manda sobre la distancia real). Viene apagado al abrir la app y se apaga al salir de ella.
extension AppModel {
    var simularEncuentro: Bool {
        get {
            access(keyPath: \.simularEncuentro)
            return SimularEncuentroEstado.activo
        }
        set {
            withMutation(keyPath: \.simularEncuentro) {
                SimularEncuentroEstado.activo = newValue
            }
        }
    }

    /// Yo › Demo › «Rellenar con ejemplos»: con pocos usuarios de verdad (el equipo de la demo), el grafo de Kith se
    /// completa con kith de ejemplo para enseñar cómo se ve una red. Apagado, todo es real (la demo en directo).
    var rellenarDemo: Bool {
        get {
            access(keyPath: \.rellenarDemo)
            return UserDefaults.standard.bool(forKey: "kith.rellenarDemo")
        }
        set {
            withMutation(keyPath: \.rellenarDemo) {
                UserDefaults.standard.set(newValue, forKey: "kith.rellenarDemo")
            }
        }
    }

    /// Hay simulación: la del servidor de demo sin el otro iPhone o la forzada desde Yo.
    var simulaEncuentro: Bool { encuentroSimulado || simularEncuentro }
}

@MainActor
private enum SimularEncuentroEstado {
    private static let clave = "kith.simularEncuentro"

    /// Solo se enciende al abrir con el argumento `-kith.simularEncuentro YES` (capturas en el simulador).
    /// Se borra lo que guardó la build 470, que sí lo dejaba encendido entre aperturas.
    static var activo: Bool = {
        UserDefaults.standard.removeObject(forKey: clave)
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
        ) { _ in MainActor.assumeIsolated { activo = false } }
        let argumentos = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        return (argumentos[clave] as? Bool) ?? ((argumentos[clave] as? String).map { $0 == "YES" || $0 == "1" } ?? false)
    }()
}
