import Foundation

/// Un encuentro en persona: Multipeer para descubrir al otro y pasar datos, NearbyInteraction para
/// distancia y dirección, y la detección del tap. Con un servidor real nunca inventa la distancia: sin medida real,
/// la vista enseña el estado honesto ("Cerca" con el par conectado, si no "—") y «Ya nos vemos» / «Estamos juntos».
/// Simula la distancia y el rumbo (`SimulacionEncuentro`) en la demo (servidor DEMO=1) sin otro iPhone, o siempre
/// que esté activado Yo › Demo › «Simular el encuentro» (en cualquier servidor, para pulir estas pantallas a solas).
@Observable
final class Encounter {
    let finder = NearbyFinder()
    let link = PeerLink()

    private(set) var tapped = false
    private(set) var simulated = false
    /// «Simular el encuentro» activado: la simulación manda aunque haya un iPhone real cerca.
    private(set) var simulacionForzada = false
    private(set) var simulatedDistance: Float?
    private(set) var simulatedAngle: Double?
    /// Cuándo empezó a buscar: la vista da una pista si a los pocos segundos no hay nadie.
    private(set) var empezo: Date?

    /// Se llama una vez cuando se detecta el tap (aquí o en el otro iPhone). Recibe el id del otro (nil si aún no llegó por Multipeer).
    @ObservationIgnored var onTap: ((String?) -> Void)?
    /// Token propio de NearbyInteraction nuevo: la vista lo sube al servidor (`/llegado`).
    @ObservationIgnored var onMyToken: ((String) -> Void)?

    @ObservationIgnored private var detector = TapDetector()
    @ObservationIgnored private var hello: PeerHello?
    @ObservationIgnored private var simulation: Task<Void, Never>?

    var peer: PeerHello? { link.connectedPeer }

    /// La simulada solo vale si no hay ni par conectado ni distancia real (dos iPhone reales no la mezclan),
    /// salvo con «Simular el encuentro», que la impone.
    private var useSimulation: Bool { simulated && (simulacionForzada || (finder.distance == nil && !link.isConnected)) }
    var distance: Float? { useSimulation ? simulatedDistance : finder.distance }
    var angle: Double? { useSimulation ? simulatedAngle : finder.angle }

    /// Sin UWB (simulador o iPhone sin chip U1/U2): solo distancia aproximada por Multipeer.
    var noUWB: Bool { !finder.supportsUWB }

    /// UWB real midiendo.
    var hasPreciseRanging: Bool { (finder.running && finder.distance != nil) || (useSimulation && simulatedDistance != nil) }

    /// - Parameter grupo: id de la quedada; con él Multipeer solo conecta con el iPhone de esa quedada.
    /// - Parameter forzarSimulacion: «Simular el encuentro» (Yo › Demo): simula aunque haya un iPhone real.
    func start(myId: String, grupo: String?, peerTokenFromServer: String?, simulate: Bool = false, forzarSimulacion: Bool = false) {
        simulation?.cancel()
        link.stop()
        empezo = .now
        tapped = false
        // Como AirDrop: el tap es el gesto de juntar los iPhone. Si el encuentro se abre con los dos ya pegados
        // (después de agitar, por ejemplo), no cuenta hasta que se separan y se vuelven a juntar.
        detector = TapDetector()
        detector.esperaSeparacion = true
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
        simulated = simulate || forzarSimulacion
        simulacionForzada = forzarSimulacion
        if simulated { startSimulation() }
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
        simulation?.cancel()
        simulation = nil
        simulatedDistance = nil
        simulatedAngle = nil
        link.stop()
        finder.stop()
        empezo = nil
    }

    /// "Estamos juntos". `allowed`: hay quedada (el servidor sabe con quién) o par conectado.
    func confirmTogether(allowed: Bool) {
        guard !tapped, TapDetector.manualTap(peerConnected: allowed || link.isConnected || simulated, confirmed: true) else { return }
        fire(remote: false)
    }

    /// Tras un tap fallido: se puede volver a intentar, pero el detector espera a que os separéis.
    func resetTap() {
        tapped = false
        detector = TapDetector()
        detector.esperaSeparacion = true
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

    /// Diez lecturas por segundo, como NearbyInteraction, siguiendo el guion de `SimulacionEncuentro`
    /// (el completo con «Simular el encuentro»; en la demo del servidor, solo el acercamiento).
    private func startSimulation() {
        let inicio = ContinuousClock.now
        let guion = simulacionForzada ? SimulacionEncuentro.guion : SimulacionEncuentro.acercamiento
        let primera = SimulacionEncuentro.muestra(en: 0, guion: guion)
        simulatedDistance = primera.distancia
        simulatedAngle = primera.angulo
        simulation = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard let self, !Task.isCancelled else { return }
                let t = (ContinuousClock.now - inicio) / .seconds(1)
                let m = SimulacionEncuentro.muestra(en: t, guion: guion)
                self.simulatedDistance = m.distancia
                self.simulatedAngle = m.angulo
            }
        }
    }
}
