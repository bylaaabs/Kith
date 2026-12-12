import Foundation
import NearbyInteraction
import simd

/// Distancia y dirección al otro iPhone con NearbyInteraction (UWB).
/// Sin UWB (simulador, iPhone antiguo) `supportsUWB` es `false` y la interfaz usa una distancia aproximada.
@Observable
final class NearbyFinder: NSObject {
    private(set) var distance: Float?
    private(set) var angle: Double?
    private(set) var running = false
    private(set) var lastError: String?

    @ObservationIgnored private var session: NISession?

    var supportsUWB: Bool {
        NISession.deviceCapabilities.supportsPreciseDistanceMeasurement
    }

    /// Token propio, en base64, para mandarlo al servidor o por Multipeer.
    var myTokenBase64: String? {
        guard let token = session?.discoveryToken,
              let data = try? NSKeyedArchiver.archivedData(withRootObject: token, requiringSecureCoding: true)
        else { return nil }
        return data.base64EncodedString()
    }

    /// Crea la sesión (para tener token propio) sin empezar a medir.
    func prepare() {
        guard supportsUWB, session == nil else { return }
        let s = NISession()
        s.delegate = self
        s.delegateQueue = .main
        session = s
    }

    /// Empieza a medir contra el token del otro (base64 de `NIDiscoveryToken`).
    func run(peerTokenBase64: String) {
        prepare()
        guard let session,
              let data = Data(base64Encoded: peerTokenBase64),
              let token = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NIDiscoveryToken.self, from: data)
        else { return }
        session.run(NINearbyPeerConfiguration(peerToken: token))
        running = true
    }

    func stop() {
        session?.invalidate()
        session = nil
        running = false
        distance = nil
        angle = nil
    }

    fileprivate func apply(distance: Float?, direction: simd_float3?) {
        if let distance { self.distance = distance }
        if let d = direction { angle = Bearing.arrowAngle(x: d.x, y: d.y, z: d.z) }
    }

    fileprivate func failed(_ message: String) {
        lastError = message
        running = false
        session = nil
    }
}

extension NearbyFinder: @preconcurrency NISessionDelegate {
    func session(_ session: NISession, didUpdate nearbyObjects: [NINearbyObject]) {
        guard let object = nearbyObjects.first else { return }
        apply(distance: object.distance, direction: object.direction)
    }

    func session(_ session: NISession, didRemove nearbyObjects: [NINearbyObject], reason: NINearbyObject.RemovalReason) {
        distance = nil
    }

    func sessionWasSuspended(_ session: NISession) {}

    func sessionSuspensionEnded(_ session: NISession) {
        if let config = session.configuration { session.run(config) }
    }

    func session(_ session: NISession, didInvalidateWith error: any Error) {
        failed(error.localizedDescription)
    }
}
