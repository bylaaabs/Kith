import Foundation
import MultipeerConnectivity

/// Lo que cada iPhone manda al otro por MultipeerConnectivity.
nonisolated struct PeerHello: Codable, Sendable, Equatable {
    var id: String
    var nombre: String
    var niToken: String?
}

/// Descubre iPhone cercanos con el servicio `kith-tap` y se intercambia `{id, nombre, niToken}`.
@Observable
final class PeerLink {
    static let serviceType = "kith-tap"

    private(set) var connectedPeer: PeerHello?
    private(set) var isConnected = false
    private(set) var isRunning = false

    /// Se llama al recibir los datos del otro iPhone.
    var onHello: ((PeerHello) -> Void)?

    private var hello: PeerHello?
    @ObservationIgnored private nonisolated(unsafe) var session: MCSession?
    @ObservationIgnored private nonisolated(unsafe) var advertiser: MCNearbyServiceAdvertiser?
    @ObservationIgnored private nonisolated(unsafe) var browser: MCNearbyServiceBrowser?
    @ObservationIgnored private nonisolated(unsafe) var myPeer: MCPeerID?
    @ObservationIgnored private var bridge: Bridge?

    func start(hello: PeerHello) {
        stop()
        self.hello = hello
        let peer = MCPeerID(displayName: String(hello.nombre.prefix(40)))
        let session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
        let bridge = Bridge(owner: self)
        session.delegate = bridge
        let advertiser = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: ["id": hello.id, "n": bridge.nonce], serviceType: Self.serviceType)
        advertiser.delegate = bridge
        let browser = MCNearbyServiceBrowser(peer: peer, serviceType: Self.serviceType)
        browser.delegate = bridge
        self.myPeer = peer
        self.session = session
        self.advertiser = advertiser
        self.browser = browser
        self.bridge = bridge
        bridge.session = session
        bridge.myPeer = peer
        advertiser.startAdvertisingPeer()
        browser.startBrowsingForPeers()
        isRunning = true
    }

    /// Actualiza los datos propios (por ejemplo, cuando ya hay token de NearbyInteraction) y los reenvía.
    func update(hello: PeerHello) {
        self.hello = hello
        sendHello()
    }

    func stop() {
        advertiser?.stopAdvertisingPeer()
        browser?.stopBrowsingForPeers()
        session?.disconnect()
        advertiser = nil
        browser = nil
        session = nil
        bridge = nil
        connectedPeer = nil
        isConnected = false
        isRunning = false
    }

    fileprivate func peerConnected() {
        isConnected = true
        sendHello()
    }

    fileprivate func peerDisconnected(remaining: Int) {
        if remaining == 0 {
            isConnected = false
        }
    }

    fileprivate func received(_ data: Data) {
        guard let peer = try? JSONDecoder().decode(PeerHello.self, from: data) else { return }
        connectedPeer = peer
        onHello?(peer)
    }

    private func sendHello() {
        guard let hello, let session, !session.connectedPeers.isEmpty,
              let data = try? JSONEncoder().encode(hello) else { return }
        try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
    }
}

/// Delegado de Multipeer. Sus métodos llegan en colas internas; reenvía al hilo principal solo valores Sendable.
private final class Bridge: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    weak var owner: PeerLink?
    nonisolated(unsafe) var session: MCSession?
    nonisolated(unsafe) var myPeer: MCPeerID?
    nonisolated let nonce = UUID().uuidString

    init(owner: PeerLink) {
        self.owner = owner
    }

    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let remaining = session.connectedPeers.count
        let connected = state == .connected
        Task { @MainActor [weak self] in
            if connected { self?.owner?.peerConnected() } else { self?.owner?.peerDisconnected(remaining: remaining) }
        }
    }

    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        Task { @MainActor [weak self] in self?.owner?.received(data) }
    }

    nonisolated func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    nonisolated func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    nonisolated func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: (any Error)?) {}

    nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        guard let session else { return }
        // Solo invita uno de los dos (el de nonce menor) para no cruzar invitaciones.
        if let other = info?["n"], other <= nonce { return }
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 15)
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
}
