import Foundation

/// Un encuentro en persona: Multipeer para descubrir al otro y pasar datos, NearbyInteraction para
/// distancia y dirección, y la detección del tap. Si no hay UWB o estamos en demo, simula la distancia.
@Observable
final class Encounter {
    let finder = NearbyFinder()
    let link = PeerLink()

    private(set) var simulated = false
    private(set) var simulatedDistance: Float?
    private(set) var simulatedAngle: Double?
    private(set) var tapped = false

    /// Se llama una vez cuando se detecta el tap. Recibe el id del otro (nil si aún no llegó por Multipeer).
    var onTap: ((String?) -> Void)?

    @ObservationIgnored private var detector = TapDetector()
    @ObservationIgnored private var simulation: Task<Void, Never>?

    var peer: PeerHello? { link.connectedPeer }

    var distance: Float? { simulated && finder.distance == nil ? simulatedDistance : finder.distance }
    var angle: Double? { simulated && finder.angle == nil ? simulatedAngle : finder.angle }

    /// Sin UWB (simulador o iPhone sin chip U1/U2): solo distancia aproximada por Multipeer.
    var noUWB: Bool { !finder.supportsUWB }

    /// UWB real midiendo.
    var hasPreciseRanging: Bool { finder.running && finder.distance != nil }

    /// Se puede usar "Estamos juntos" (sin UWB, con los dos conectados por Multipeer, o en demo).
    var canConfirmManually: Bool { !hasPreciseRanging && (link.isConnected || simulated) }

    func start(myId: String, nombre: String, peerTokenFromServer: String?, simulate: Bool) {
        simulation?.cancel()
        link.stop()
        tapped = false
        detector = TapDetector()
        finder.prepare()
        let hello = PeerHello(id: myId, nombre: nombre, niToken: finder.myTokenBase64)
        link.onHello = { [weak self] peer in
            guard let self, let token = peer.niToken, !self.finder.running else { return }
            self.finder.run(peerTokenBase64: token)
        }
        link.start(hello: hello)
        if let peerTokenFromServer, !finder.running { finder.run(peerTokenBase64: peerTokenFromServer) }
        simulated = simulate
        if simulate { startSimulation() }
    }

    func stop() {
        simulation?.cancel()
        simulation = nil
        link.stop()
        finder.stop()
        simulatedDistance = nil
        simulatedAngle = nil
    }

    /// Llamar con cada lectura nueva de distancia (la vista la observa).
    func check() {
        guard !tapped else { return }
        if hasPreciseRanging, detector.update(distance: finder.distance) { fire() }
    }

    func confirmTogether() {
        guard !tapped, TapDetector.manualTap(peerConnected: link.isConnected || simulated, confirmed: true) else { return }
        fire()
    }

    func resetTap() {
        tapped = false
        detector = TapDetector()
    }

    private func fire() {
        tapped = true
        onTap?(peer?.id)
    }

    private func startSimulation() {
        simulatedDistance = 18
        simulatedAngle = 1.1
        simulation = Task { [weak self] in
            var t = 0.0
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(500))
                guard let self else { return }
                t += 0.5
                let d = max(0.4, (self.simulatedDistance ?? 18) * 0.93)
                self.simulatedDistance = d
                self.simulatedAngle = 1.1 * exp(-t / 6) + 0.15 * sin(t)
            }
        }
    }
}
