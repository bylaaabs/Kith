import UIKit
import UserNotifications

/// Para que el recordatorio del café (#43) salga como banner también con la app abierta
/// (sin delegado, iOS no enseña las notificaciones locales en primer plano) y para que tocarlo abra esa quedada.
final class AvisosDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    /// Quedada del aviso tocado, hasta que la app esté lista para abrirla (también si el toque la arrancó).
    static var quedadaPendiente: String?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let id = response.notification.request.content.userInfo["quedada"] as? String else { return }
        await MainActor.run {
            Self.quedadaPendiente = id
            NotificationCenter.default.post(name: .kithAbrirQuedada, object: nil)
        }
    }
}

extension Notification.Name {
    /// Se ha tocado el recordatorio de una quedada (`AvisosDelegate.quedadaPendiente`).
    static let kithAbrirQuedada = Notification.Name("kith.abrirQuedada")
}
