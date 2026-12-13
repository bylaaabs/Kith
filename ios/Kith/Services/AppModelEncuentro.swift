import Foundation

/// Yo › Demo › «Simular el encuentro»: el encuentro se alimenta con una distancia y un rumbo simulados
/// (`SimulacionEncuentro`) en cualquier servidor, para pulir la flecha, la mesa y el tap sin el otro iPhone.
/// Se guarda en UserDefaults y viene apagado.
extension AppModel {
    private static let claveSimularEncuentro = "kith.simularEncuentro"

    var simularEncuentro: Bool {
        get {
            access(keyPath: \.simularEncuentro)
            return UserDefaults.standard.bool(forKey: Self.claveSimularEncuentro)
        }
        set {
            withMutation(keyPath: \.simularEncuentro) {
                UserDefaults.standard.set(newValue, forKey: Self.claveSimularEncuentro)
            }
        }
    }

    /// Hay simulación: la del servidor de demo sin el otro iPhone o la forzada desde Yo.
    var simulaEncuentro: Bool { encuentroSimulado || simularEncuentro }
}
