import Foundation
import MultipeerConnectivity

/// Lo que cada iPhone manda al otro por MultipeerConnectivity. Sin nombre: la identidad solo se revela con el tap.
nonisolated struct PeerHello: Codable, Sendable, Equatable {
    var id: String
    var niToken: String?
}

/// Aviso de que un iPhone ha detectado el tap: el otro dispara también (basta con que uno lo note).
nonisolated struct PeerTap: Codable, Sendable {
    var tap: Bool
}

/// Descubre iPhone cercanos con el servicio `kith-tap` y se intercambia `{id, niToken}`.
/// Con `grupo` (el id de la quedada) solo conecta con el iPhone que anuncia el mismo grupo: en una sala
/// llena no se empareja con un desconocido que también tenga Kith abierto.
@Observable
final class PeerLink {
    static let serviceType = "kith-tap"

    private(set) var connectedPeer: PeerHello?
    private(set) var isConnected = false
    private(set) var isRunning = false
    /// Multipeer no arranca una y otra vez: casi siempre es «Red local» desactivada para Kith en Ajustes.
    private(set) var redLocalDenegada = false

    /// Se llama al recibir los datos del otro iPhone.
    @ObservationIgnored var onHello: ((PeerHello) -> Void)?
    /// Se llama cuando el otro iPhone avisa de que ha detectado el tap.
    @ObservationIgnored var onRemoteTap: (() -> Void)?

    @ObservationIgnored private var hello: PeerHello?
    @ObservationIgnored private var grupo: String?
    @ObservationIgnored private var session: MCSession?
    @ObservationIgnored private var advertiser: MCNearbyServiceAdvertiser?
    @ObservationIgnored private var browser: MCNearbyServiceBrowser?
    @ObservationIgnored private var bridge: Bridge?

    /// `MCPeerID(displayName:)` lanza una excepción si el nombre está vacío o pasa de 63 bytes UTF-8:
    /// se usa un nombre fijo en ASCII.
    nonisolated static func displayName(for id: String) -> String {
        let limpio = id.unicodeScalars.filter { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || $0 == "-") }
        let corto = String(String.UnicodeScalarView(limpio).prefix(20))
        return "kith-" + (corto.isEmpty ? "anon" : corto)
    }

    func start(hello: PeerHello, grupo: String? = nil) {
        stop()
        self.hello = hello
        self.grupo = grupo
        let peer = MCPeerID(displayName: Self.displayName(for: hello.id))
        // `.optional`: entre dos iPhone con Kith la sesión se cifra igual (los dos lo soportan), pero no
        // falla la conexión si la negociación DTLS tarda o falla, que es el fallo más común de Multipeer.
        // Lo que se manda (id opaco y token de NearbyInteraction) no lleva nombre: la identidad se revela al tap.
        let session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .optional)
        let bridge = Bridge(owner: self, session: session, grupo: grupo)
        session.delegate = bridge
        var info = ["n": bridge.nonce]
        if let grupo { info["q"] = String(grupo.prefix(60)) }
        let advertiser = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: info, serviceType: Self.serviceType)
        advertiser.delegate = bridge
        let browser = MCNearbyServiceBrowser(peer: peer, serviceType: Self.serviceType)
        browser.delegate = bridge
        self.session = session
        self.advertiser = advertiser
        self.browser = browser
        self.bridge = bridge
        advertiser.startAdvertisingPeer()
        browser.startBrowsingForPeers()
        isRunning = true
    }

    /// Al volver a primer plano: si no hay nadie conectado, empieza de cero (anunciar y buscar).
    func resume() {
        guard isRunning, !isConnected, let hello else { return }
        start(hello: hello, grupo: grupo)
    }

    /// Actualiza los datos propios (por ejemplo, cuando hay token nuevo de NearbyInteraction) y los reenvía.
    func update(hello: PeerHello) {
        self.hello = hello
        sendHello()
    }

    func sendTap() {
        guard let session, !session.connectedPeers.isEmpty,
              let data = try? JSONEncoder().encode(PeerTap(tap: true)) else { return }
        try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
    }

    func stop() {
        advertiser?.stopAdvertisingPeer()
        browser?.stopBrowsingForPeers()
        session?.disconnect()
        bridge?.close()
        advertiser = nil
        browser = nil
        session = nil
        bridge = nil
        connectedPeer = nil
        isConnected = false
        isRunning = false
        redLocalDenegada = false
    }

    fileprivate func peerConnected() {
        isConnected = true
        redLocalDenegada = false
        sendHello()
    }

    fileprivate func noArranca(fallos: Int) {
        if fallos >= 2 { redLocalDenegada = true }
    }

    fileprivate func peerDisconnected(remaining: Int) {
        if remaining == 0 {
            isConnected = false
        }
    }

    fileprivate func received(_ data: Data) {
        if let peer = try? JSONDecoder().decode(PeerHello.self, from: data) {
            connectedPeer = peer
            onHello?(peer)
        } else if connectedPeer != nil, let t = try? JSONDecoder().decode(PeerTap.self, from: data), t.tap {
            // Solo el tap del par cuyo saludo usamos.
            onRemoteTap?()
        }
    }

    private func sendHello() {
        guard let hello, let session, !session.connectedPeers.isEmpty,
              let data = try? JSONEncoder().encode(hello) else { return }
        try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
    }
}

/// Delegado de Multipeer. Sus métodos llegan en colas internas: el estado propio va protegido con un
/// cerrojo y al hilo principal solo se reenvían valores Sendable.
private final class Bridge: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate, @unchecked Sendable {
    nonisolated(unsafe) weak var owner: PeerLink?
    nonisolated let nonce = UUID().uuidString
    nonisolated let grupo: String?
    private nonisolated(unsafe) var session: MCSession?
    private nonisolated(unsafe) weak var browser: MCNearbyServiceBrowser?
    /// Pares que vemos ahora mismo y que nos toca invitar a nosotros.
    private nonisolated(unsafe) var visibles: Set<MCPeerID> = []
    private nonisolated let lock = NSLock()
    /// Un solo par por sesión: el primero que conecta (o al que aceptamos). Los demás se rechazan.
    private nonisolated(unsafe) var elegido: MCPeerID?

    init(owner: PeerLink, session: MCSession, grupo: String?) {
        self.owner = owner
        self.session = session
        self.grupo = grupo
    }

    nonisolated func close() {
        lock.withLock {
            session = nil
            visibles.removeAll()
            elegido = nil
        }
    }

    private nonisolated var contexto: Data? { grupo.map { Data($0.utf8) } }

    /// Invita si el par sigue visible y no está conectado. Reintenta a los 1,5 s si falla.
    private nonisolated func invitar(_ peerID: MCPeerID) {
        let (s, b, ok) = lock.withLock { (session, browser, visibles.contains(peerID)) }
        guard ok, let s, let b, !s.connectedPeers.contains(peerID) else { return }
        b.invitePeer(peerID, to: s, withContext: contexto, timeout: 10)
    }

    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let remaining = session.connectedPeers.count
        if state == .connected, !adoptar(peerID) {
            session.cancelConnectPeer(peerID)
            return
        }
        let connected = state == .connected
        let disconnected = state == .notConnected
        if disconnected {
            // Si se va el par elegido, se libera el hueco: al volver (con otro MCPeerID si reinició
            // su enlace al volver a primer plano) se le acepta de nuevo, y mientras se reintenta con el mismo.
            lock.withLock { if elegido == peerID { elegido = nil } }
            nonisolated(unsafe) let par = peerID
            DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.invitar(par) }
        }
        Task { @MainActor [weak self] in
            if connected { self?.owner?.peerConnected() } else if disconnected { self?.owner?.peerDisconnected(remaining: remaining) }
        }
    }

    /// `true` si `peerID` es el par elegido (lo elige si aún no hay ninguno).
    private nonisolated func adoptar(_ peerID: MCPeerID) -> Bool {
        lock.withLock {
            if elegido == nil { elegido = peerID }
            return elegido == peerID
        }
    }

    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard lock.withLock({ elegido == peerID }) else { return }
        Task { @MainActor [weak self] in self?.owner?.received(data) }
    }

    nonisolated func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    nonisolated func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    nonisolated func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: (any Error)?) {}

    nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        let s = lock.withLock { session }
        let suyo = context.flatMap { String(data: $0, encoding: .utf8) }
        let libre = lock.withLock { elegido == nil || elegido == peerID }
        let acepta = s != nil && libre && (grupo == nil || suyo == grupo)
        invitationHandler(acepta, acepta ? s : nil)
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        if let grupo, info?["q"] != grupo { return }
        // Solo invita uno de los dos (el de nonce menor) para no cruzar invitaciones.
        if let other = info?["n"], other <= nonce { return }
        if lock.withLock({ elegido != nil && elegido != peerID }) { return }
        lock.withLock {
            self.browser = browser
            visibles.insert(peerID)
        }
        invitar(peerID)
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        _ = lock.withLock { visibles.remove(peerID) }
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: any Error) {
        avisarFallo()
        nonisolated(unsafe) let b = browser
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) { [weak self] in
            guard self?.abierto == true else { return }
            b.startBrowsingForPeers()
        }
    }

    nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: any Error) {
        avisarFallo()
        nonisolated(unsafe) let a = advertiser
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) { [weak self] in
            guard self?.abierto == true else { return }
            a.startAdvertisingPeer()
        }
    }

    /// Fallos seguidos al anunciar o buscar: al segundo la vista avisa de «Red local».
    private nonisolated(unsafe) var fallosArranque = 0
    private nonisolated var abierto: Bool { lock.withLock { session != nil } }

    private nonisolated func avisarFallo() {
        let n = lock.withLock { fallosArranque += 1; return fallosArranque }
        Task { @MainActor [weak self] in self?.owner?.noArranca(fallos: n) }
    }
}
