import MessageUI
import SafariServices
import SwiftUI

/// LinkedIn dentro de Kith (Safari en hoja): se mira el perfil sin salir de la app.
struct NavegadorEnApp: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let c = SFSafariViewController.Configuration()
        c.barCollapsingEnabled = true
        let vc = SFSafariViewController(url: url, configuration: c)
        vc.preferredControlTintColor = UIColor(Theme.azul700)
        vc.dismissButtonStyle = .close
        return vc
    }

    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}

/// Correo redactado dentro de Kith. Solo se presenta si `MFMailComposeViewController.canSendMail()`.
struct CorreoEnApp: UIViewControllerRepresentable {
    let para: String
    let asunto: String
    let cuerpo: String
    let terminado: (MFMailComposeResult) -> Void

    static var disponible: Bool { MFMailComposeViewController.canSendMail() }

    func makeCoordinator() -> Coordinador { Coordinador(terminado: terminado) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([para])
        vc.setSubject(asunto)
        vc.setMessageBody(cuerpo, isHTML: false)
        return vc
    }

    func updateUIViewController(_ vc: MFMailComposeViewController, context: Context) {}

    final class Coordinador: NSObject, MFMailComposeViewControllerDelegate {
        let terminado: (MFMailComposeResult) -> Void
        init(terminado: @escaping (MFMailComposeResult) -> Void) { self.terminado = terminado }

        nonisolated func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            MainActor.assumeIsolated { terminado(result) } // quien lo presenta cierra la hoja
        }
    }
}
