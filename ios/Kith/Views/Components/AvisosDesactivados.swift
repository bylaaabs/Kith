import SwiftUI
import UIKit
import UserNotifications

/// Línea que sale en una quedada confirmada si los avisos de Kith están desactivados en Ajustes:
/// sin ellos no llega el recordatorio 1 h antes. Lleva directo a Ajustes › Kith › Notificaciones.
struct AvisosDesactivados: View {
    @Environment(\.scenePhase) private var escena
    @Environment(\.openURL) private var abrirURL
    @State private var denegados = false

    var body: some View {
        Group {
            if denegados {
                HStack(spacing: 12) {
                    Image(systemName: "bell.slash.fill")
                        .font(.kith(.headline))
                        .accessibilityHidden(true)
                    Text("Tienes los avisos desactivados: no te recordaremos el café 1 h antes.")
                        .font(.kithTexto(14, .semibold, relativeTo: .footnote))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Button("Activar") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { abrirURL(url) }
                    }
                    .font(.kith(.footnote, .bold))
                    .padding(.horizontal, 14)
                    .frame(minHeight: 36)
                    .background(Color.white.opacity(0.2), in: .capsule)
                    .buttonStyle(.softPlain)
                    .accessibilityHint("Abre los ajustes de notificaciones de Kith")
                }
                .foregroundStyle(.white)
                .kithFila(padding: 14)
                .transition(.opacity)
            }
        }
        .animation(.smooth, value: denegados)
        // Al volver de Ajustes se comprueba otra vez.
        .task(id: escena) {
            guard escena == .active else { return }
            denegados = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied
        }
    }
}
