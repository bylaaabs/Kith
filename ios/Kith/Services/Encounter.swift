import Foundation

/// Un encuentro en persona: Multipeer para descubrir al otro y pasar datos, NearbyInteraction para
/// distancia y dirección, y la detección del tap. Nunca inventa la distancia: sin medida real, la vista
/// enseña el estado honesto ("Cerca" con el par conectado, si no "—") y los botones «Ya nos vemos» / «Estamos juntos».
@Observable
final class Encounter {
    let finder = NearbyFinder()
    let link = PeerLink()

    private(set) var tapped = false
    /// Cuándo empezó a buscar: la vista da una pista si a los pocos segundos no hay nadie.
    private(set) var empezo: Date?

    /// Se llama una vez cuando se detecta el tap (aquí o en el otro iPhone). Recibe el id del otro (nil si aún no llegó por Multipeer).
    @ObservationIgnored var onTap: ((String?) -> Void)?
    /// Token propio de NearbyInteraction nuevo: la vista lo sube al servidor (`/llegado`).
    @ObservationIgnored var onMyToken: ((String) -> Void)?

    @ObservationIgnored private var detector = TapDetector()
    @ObservationIgnored private var hello: PeerHello?

    var peer: PeerHello? { link.connectedPeer }

    var distance: Float? { finder.distance }
    var angle: Double? { finder.angle }

    /// Sin UWB (simulador o iPhone sin chip U1/U2): solo distancia aproximada por Multipeer.
    var noUWB: Bool { !finder.supportsUWB }

    /// UWB real midiendo.
    var hasPreciseRanging: Bool { finder.running && finder.distance != nil }

    /// - Parameter grupo: id de la quedada; con él Multipeer solo conecta con el iPhone de esa quedada.
    func start(myId: String, grupo: String?, peerTokenFromServer: String?) {
        link.stop()
        empezo = .now
        tapped = false
        detector = TapDetector()
        finder.onUpdate = { [weak self] d in self?.reading(d) }
        finder.onLost = { [weak self] in self?.lost() }
        finder.onMyTokenChanged = { [weak self] token in self?.myTokenChanged(token) }
        finder.prepare()
        let hello = PeerHello(id: myId, niToken: finder.myTokenBase64)
        self.hello = hello
        link.onHello = { [weak self] peer in
            guard let self, let token = peer.niToken else { return }
            self.finder.run(peerTokenBase64: token, fromPeer: true)
        }
        link.onRemoteTap = { [weak self] in self?.fire(remote: true) }
        link.onPeerLost = { [weak self] in self?.finder.peerLinkLost() }
        link.start(hello: hello, grupo: grupo)
        if let token = hello.niToken { onMyToken?(token) }
        if let peerTokenFromServer { finder.run(peerTokenBase64: peerTokenFromServer, fromPeer: false) }
    }

    /// Token del otro leído del servidor (la quedada). Solo se usa si no ha llegado uno por Multipeer.
    func serverToken(_ token: String?) {
        guard let token else { return }
        finder.run(peerTokenBase64: token, fromPeer: false)
    }

    /// Al volver a primer plano.
    func resume() {
        guard link.isRunning || finder.peerToken != nil else { return }
        link.resume()
        finder.resume()
    }

    func stop() {
        link.stop()
        finder.stop()
        empezo = nil
    }

    /// "Estamos juntos". `allowed`: hay quedada (el servidor sabe con quién) o par conectado.
    func confirmTogether(allowed: Bool) {
        guard !tapped, TapDetector.manualTap(peerConnected: allowed || link.isConnected, confirmed: true) else { return }
        fire(remote: false)
    }

    func resetTap() {
        tapped = false
        detector = TapDetector()
    }

    private func reading(_ d: Float?) {
        guard !tapped else { return }
        if detector.update(distance: d) { fire(remote: false) }
    }

    private func lost() {
        guard !tapped else { return }
        if detector.objectLost() { fire(remote: false) }
    }

    private func myTokenChanged(_ token: String) {
        guard var hello else { return }
        hello.niToken = token
        self.hello = hello
        link.update(hello: hello)
        onMyToken?(token)
    }

    private func fire(remote: Bool) {
        guard !tapped else { return }
        tapped = true
        if !remote { link.sendTap() }
        onTap?(peer?.id)
    }
}
