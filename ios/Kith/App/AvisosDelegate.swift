import UIKit
import UserNotifications

/// Para que el recordatorio del café (#43) salga como banner también con la app abierta:
/// sin delegado, iOS no enseña las notificaciones locales cuando la app está en primer plano.
final class AvisosDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// Tocar "¿Qué tal el café?" abre Tus kith con la valoración de ese café.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let id = response.notification.request.content.userInfo["conexion"] as? String else { return }
        await MainActor.run {
            NotificationCenter.default.post(name: AppModel.abrirValoracion, object: nil, userInfo: ["conexion": id])
        }
    }
}
