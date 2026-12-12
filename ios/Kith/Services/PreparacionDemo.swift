import AVFoundation
import Foundation
import MultipeerConnectivity
import NearbyInteraction
import Speech
import UserNotifications

/// Yo › "Preparar este iPhone para la demo": pide los permisos en orden, con la persona delante,
/// para que no salten por sorpresa en Buscar delante del jurado.
@Observable
final class PreparacionDemo {
    struct Paso: Identifiable {
        let id: String
        let nombre: String
        var estado: String
        /// nil: pidiéndolo o solo informativo; true: concedido; false: denegado (hay que ir a Ajustes).
        var bien: Bool?
        /// Permiso denegado: la fila ofrece "Abrir Ajustes" (la única salida de la app que se permite).
        var denegado: Bool { bien == false }
    }

    /// Algún permiso denegado: Yo › Ajustes enseña "Abrir Ajustes".
    var hayDenegados: Bool { pasos.contains { $0.bien == false } }
    /// Sube con cada paso terminado (vibra en la vista).
    private(set) var terminados = 0

    private(set) var pasos: [Paso] = []
    private(set) var preparando = false

    @ObservationIgnored private var sesiones: [NISession] = []
    @ObservationIgnored private var advertiser: MCNearbyServiceAdvertiser?
    @ObservationIgnored private var browser: MCNearbyServiceBrowser?

    func preparar(ubicacion: UbicacionEvento) async {
        guard !preparando else { return }
        preparando = true
        defer { preparando = false }
        pasos = []
        terminados = 0

        // 1. Red local: la alerta sale al anunciar y buscar por Bonjour.
        marcar("red", "Red local (ver el otro iPhone)", "Pidiendo…")
        let peer = MCPeerID(displayName: "kith-preparar")
        let a = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: nil, serviceType: PeerLink.serviceType)
        let b = MCNearbyServiceBrowser(peer: peer, serviceType: PeerLink.serviceType)
        a.startAdvertisingPeer()
        b.startBrowsingForPeers()
        advertiser = a
        browser = b
        try? await Task.sleep(for: .seconds(4))
        a.stopAdvertisingPeer()
        b.stopBrowsingForPeers()
        advertiser = nil
        browser = nil
        marcar("red", "Red local (ver el otro iPhone)", "Pedido. Si dijiste que no: Ajustes › Kith › Red local.")

        // 2. Dispositivos cercanos (NearbyInteraction): la alerta sale al arrancar una sesión.
        let caps = NISession.deviceCapabilities
        if caps.supportsPreciseDistanceMeasurement {
            marcar("ni", "Dispositivos cercanos (distancia)", "Pidiendo…")
            let s1 = NISession(), s2 = NISession()
            if let t = s2.discoveryToken { s1.run(NINearbyPeerConfiguration(peerToken: t)) }
            sesiones = [s1, s2]
            try? await Task.sleep(for: .seconds(4))
            sesiones.forEach { $0.invalidate() }
            sesiones = []
            let flecha = caps.supportsDirectionMeasurement ? "con flecha por UWB" : "flecha con ayuda de la cámara"
            marcar("ni", "Dispositivos cercanos (distancia)", "Pedido (\(flecha)). Si dijiste que no: Ajustes › Kith.")
        } else {
            marcar("ni", "Dispositivos cercanos (distancia)", "Este iPhone no tiene UWB: se usará «Estamos juntos».")
        }

        // 3. Cámara: en iPhone 14 y posteriores orienta la flecha.
        let camara: String
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: camara = "Permitida."
        case .notDetermined: camara = await AVCaptureDevice.requestAccess(for: .video) ? "Permitida." : "Denegada: la flecha no se orientará en iPhone 14+."
        default: camara = "Denegada: actívala en Ajustes, en Cámara."
        }
        marcar("cam", "Cámara (orientar la flecha)", camara)

        // 4. Micrófono y reconocimiento de voz: la entrevista y el repaso por voz.
        let microfono: String
        switch AVAudioApplication.shared.recordPermission {
        case .granted: microfono = "Permitido."
        case .undetermined: microfono = await AVAudioApplication.requestRecordPermission() ? "Permitido." : "Denegado: actívalo en Ajustes, en Micrófono."
        default: microfono = "Denegado: actívalo en Ajustes, en Micrófono."
        }
        marcar("mic", "Micrófono (hablar con tu agente)", microfono)
        let voz: String
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized: voz = "Permitido."
        case .notDetermined:
            let ok = await VoiceBridge.requestSpeechAuthorization()
            voz = ok ? "Permitido." : "Denegado: actívalo en Ajustes, en Reconocimiento de voz."
        default: voz = "Denegado: actívalo en Ajustes, en Reconocimiento de voz."
        }
        marcar("voz", "Reconocimiento de voz", voz)

        // 5. Ubicación: para saber si estás en el sitio del evento.
        ubicacion.vigilar()
        try? await Task.sleep(for: .seconds(1))
        marcar("loc", "Ubicación (estás en el evento)", ubicacion.denegada ? "Denegada: activa «Estoy en el sitio» en Demo, más abajo." : "Pedida.")

        // 6. Notificaciones: el recordatorio 1 h antes de la quedada. Si no, se pediría al confirmar la primera.
        let centro = UNUserNotificationCenter.current()
        let avisos: String
        switch await centro.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: avisos = "Permitidas."
        case .notDetermined:
            let ok = (try? await centro.requestAuthorization(options: [.alert, .sound])) ?? false
            avisos = ok ? "Permitidas." : "Denegadas: actívalas en Ajustes, en Notificaciones."
        default: avisos = "Denegadas: actívalas en Ajustes, en Notificaciones."
        }
        marcar("avisos", "Notificaciones (recordatorio de la quedada)", avisos)
    }

    private func marcar(_ id: String, _ nombre: String, _ estado: String) {
        // El resultado sale del propio texto: "Permitid…" o "Pedido" es bien; "Denegad…" es mal.
        let bien: Bool? = estado.hasPrefix("Denegad") ? false
            : (estado.hasPrefix("Permitid") || estado.hasPrefix("Pedid")) ? true : nil
        if let i = pasos.firstIndex(where: { $0.id == id }) {
            pasos[i].estado = estado
            pasos[i].bien = bien
        } else {
            pasos.append(Paso(id: id, nombre: nombre, estado: estado, bien: bien))
        }
        if estado != "Pidiendo…" { terminados += 1 }
    }
}
