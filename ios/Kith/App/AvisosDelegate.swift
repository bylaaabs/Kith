import UIKit
import UserNotifications

/// Para que el recordatorio del café (#43) salga como banner también con la app abierta
/// (sin delegado, iOS no enseña las notificaciones locales en primer plano) y para que tocarlo abra la quedada.
final class AvisosDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    /// Lo pone `KithApp` al montar la escena. Un aviso tocado antes (arranque en frío) espera aquí.
    weak var app: AppModel? {
        didSet { if let id = pendiente { pendiente = nil; app?.abrirQuedada(id) } }
    }
    private var pendiente: String?
    /// Compatibilidad con `abrirQuedadaDelAviso`: ya no se usa (el aviso va por `app.abrirQuedada`).
    static var quedadaPendiente: String?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// Tocar "¿Qué tal el café?" abre Tus kith con la valoración de ese café; el recordatorio de una quedada, esa quedada.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let peticion = response.notification.request
        if let id = peticion.content.userInfo["conexion"] as? String {
            await MainActor.run {
                NotificationCenter.default.post(name: AppModel.abrirValoracion, object: nil, userInfo: ["conexion": id])
            }
            return
        }
        guard let id = Recordatorios.quedadaId(identificador: peticion.identifier, userInfo: peticion.content.userInfo) else { return }
        await abrir(id)
    }

    private func abrir(_ id: String) {
        if let app { app.abrirQuedada(id) } else { pendiente = id }
    }
}

extension Notification.Name {
    /// Se ha tocado el recordatorio de una quedada (`AvisosDelegate.quedadaPendiente`).
    static let kithAbrirQuedada = Notification.Name("kith.abrirQuedada")
}
