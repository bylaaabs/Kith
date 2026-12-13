import ARKit
import CoreMotion
import Foundation
import NearbyInteraction
import simd

/// Distancia y dirección al otro iPhone con NearbyInteraction (UWB).
/// - iPhone 11-13 (chip U1): distancia y dirección solo con UWB.
/// - iPhone 14 en adelante: `supportsDirectionMeasurement` es `false`; la dirección llega con ayuda de la
///   cámara (`isCameraAssistanceEnabled` + una `ARSession` compartida con `setARSession`) cuando el
///   algoritmo converge, es decir, después de mover un poco el iPhone.
/// Sin UWB (simulador, iPhone antiguo) `supportsUWB` es `false` y la interfaz usa una distancia aproximada.
@Observable
final class NearbyFinder: NSObject {
    private(set) var distance: Float?
    private(set) var angle: Double?
    private(set) var running = false
    private(set) var lastError: String?
    /// El usuario no ha dado el permiso de «Dispositivos cercanos» (`NIError.userDidNotAllow`).
    private(set) var permisoDenegado = false
    /// La cámara aún no ha orientado la flecha: hay que mover un poco el iPhone.
    private(set) var needsMovement = false

    /// Cada lectura de distancia, en el momento en que llega (para el detector de tap).
    @ObservationIgnored var onUpdate: ((Float?) -> Void)?
    /// El otro iPhone ya no está (se perdió o cerró su sesión).
    @ObservationIgnored var onLost: (() -> Void)?
    /// Hay token propio nuevo (sesión nueva): hay que reenviarlo por Multipeer y al servidor.
    @ObservationIgnored var onMyTokenChanged: ((String) -> Void)?

    @ObservationIgnored private var session: NISession?
    @ObservationIgnored private var arSession: ARSession?
    @ObservationIgnored private let arDelegate = ARBridge()
    /// Token del otro con el que estamos midiendo y si llegó por Multipeer (manda sobre el del servidor).
    @ObservationIgnored private(set) var peerToken: String?
    @ObservationIgnored private var peerTokenFromPeer = false
    @ObservationIgnored private var restarts = 0
    @ObservationIgnored private var rumbo = RumboSuave()
    /// Flecha anclada al mundo: el rumbo al otro se guarda con el giroscopio y la flecha sigue apuntando
    /// aunque NearbyInteraction pierda la dirección (el otro detrás de ti) o mientras giras el iPhone.
    @ObservationIgnored private var mundo = RumboMundo()
    /// Cuándo llegó la última lectura de NearbyInteraction (uptime).
    @ObservationIgnored private var ultimaLectura: TimeInterval = 0
    /// Cuándo llegó la última dirección real (UWB o cámara): mientras sea reciente manda ella, no el giroscopio.
    @ObservationIgnored private var ultimaDireccion: TimeInterval = 0
    /// Último reinicio de la sesión por falta de lecturas (para no reiniciar en bucle).
    @ObservationIgnored private var ultimoReinicio: TimeInterval = 0
    @ObservationIgnored private let movimiento = CMMotionManager()
    /// Hacia dónde apunta tu iPhone ahora (giroscopio); nil sin CoreMotion.
    @ObservationIgnored private var rumboPropio: Double?
    /// Si la matriz de CoreMotion lleva los ejes del iPhone en filas (`true`) o en columnas: se decide en marcha
    /// comparando con el yaw cuando el iPhone está plano, para no depender del convenio.
    @ObservationIgnored private var ejesEnFilas: Bool?

    var supportsUWB: Bool {
        NISession.deviceCapabilities.supportsPreciseDistanceMeasurement
    }

    /// Dirección solo con UWB (iPhone 11-13).
    var supportsDirection: Bool {
        NISession.deviceCapabilities.supportsDirectionMeasurement
    }

    /// iPhone 14 en adelante: la dirección necesita la cámara.
    var usesCameraAssistance: Bool {
        supportsUWB && !supportsDirection && NISession.deviceCapabilities.supportsCameraAssistance
    }

    /// Este iPhone puede enseñar flecha (por UWB o con ayuda de la cámara).
    var providesDirection: Bool { supportsDirection || usesCameraAssistance }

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
        if let token = myTokenBase64 { onMyTokenChanged?(token) }
    }

    /// Empieza a medir contra el token del otro (base64 de `NIDiscoveryToken`).
    /// Si llega un token distinto al que usamos (el otro abrió una sesión nueva) vuelve a arrancar.
    /// Un token del servidor no sustituye a uno recibido por Multipeer, que siempre es el más reciente.
    func run(peerTokenBase64: String, fromPeer: Bool) {
        if !fromPeer, peerTokenFromPeer, peerToken != nil { return }
        if peerTokenBase64 == peerToken, running { return }
        prepare()
        guard let session,
              let data = Data(base64Encoded: peerTokenBase64),
              let token = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NIDiscoveryToken.self, from: data)
        else { return }
        let config = NINearbyPeerConfiguration(peerToken: token)
        if usesCameraAssistance {
            config.isCameraAssistanceEnabled = true
            attachARSession(to: session)
            needsMovement = true
        }
        peerToken = peerTokenBase64
        peerTokenFromPeer = fromPeer
        distance = nil
        angle = nil
        rumbo.reiniciar()
        mundo.reiniciar()
        empezarMovimiento()
        session.run(config)
        running = true
        let ahora = ProcessInfo.processInfo.systemUptime
        ultimaLectura = ahora
        ultimoReinicio = ahora
    }

    /// Se perdió la conexión Multipeer con el otro: su token puede estar muerto (cerró Kith y tendrá uno nuevo).
    /// Desde ahora se acepta el que llegue del servidor si es distinto.
    func peerLinkLost() {
        peerTokenFromPeer = false
    }

    /// Al volver a primer plano: si se cayó la sesión, la vuelve a arrancar con el último token del otro.
    func resume() {
        guard let token = peerToken else { return }
        if session == nil || !running {
            let fromPeer = peerTokenFromPeer
            peerToken = nil
            run(peerTokenBase64: token, fromPeer: fromPeer)
        }
    }

    func stop() {
        session?.invalidate()
        session = nil
        arSession?.pause()
        arSession = nil
        peerToken = nil
        peerTokenFromPeer = false
        running = false
        permisoDenegado = false
        needsMovement = false
        restarts = 0
        distance = nil
        angle = nil
        rumbo.reiniciar()
        mundo.reiniciar()
        movimiento.stopDeviceMotionUpdates()
        rumboPropio = nil
    }

    /// Giroscopio a 30 Hz: cada lectura vuelve a calcular la flecha con el rumbo guardado, así gira suave
    /// al mover el iPhone aunque NearbyInteraction no mande nada nuevo.
    private func empezarMovimiento() {
        guard movimiento.isDeviceMotionAvailable, !movimiento.isDeviceMotionActive else { return }
        movimiento.deviceMotionUpdateInterval = 1.0 / 30
        movimiento.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { [weak self] m, _ in
            guard let m else { return }
            MainActor.assumeIsolated { self?.movido(m) }
        }
    }

    private func movido(_ m: CMDeviceMotion) {
        let r = m.attitude.rotationMatrix
        let filasY = (r.m21, r.m22, r.m23), filasZ = (r.m31, r.m32, r.m33)
        let colY = (r.m12, r.m22, r.m32), colZ = (r.m13, r.m23, r.m33)
        if ejesEnFilas == nil, abs(m.gravity.z) > 0.85,
           let f = RumboMundo.rumbo(ejeY: filasY, ejeZ: filasZ) {
            // Plano y boca arriba: la parte de arriba apunta a yaw + 90°. Las filas coinciden si el convenio es ese.
            let esperado = m.attitude.yaw + .pi / 2
            ejesEnFilas = abs(Angulo.normalizado(f - esperado)) < 0.35
        }
        let filas = ejesEnFilas ?? true
        rumboPropio = filas ? RumboMundo.rumbo(ejeY: filasY, ejeZ: filasZ) : RumboMundo.rumbo(ejeY: colY, ejeZ: colZ)
        let t = ProcessInfo.processInfo.systemUptime
        vigilarLecturas(en: t)
        guard distance != nil, let h = rumboPropio else { return }
        // Con una dirección real reciente, la flecha es esa (la más exacta); el giroscopio solo cubre los huecos.
        if t - ultimaDireccion < 0.6 { return }
        guard let a = mundo.flecha(rumbo: h, en: t) else {
            // Sin rumbo en el mundo y sin lecturas recientes: que no se quede congelada la última flecha.
            if t - ultimaLectura > 2 { angle = nil }
            return
        }
        angle = a
    }

    /// Sin lecturas de NearbyInteraction: a los 3 s fuera los metros y la flecha (sale «Buscando», nada congelado);
    /// a los 8 s se vuelve a lanzar la sesión con la misma configuración, por si se quedó atascada sin avisar.
    private func vigilarLecturas(en t: TimeInterval) {
        guard running else { return }
        if distance != nil, t - ultimaLectura > 3 {
            distance = nil
            angle = nil
        }
        if t - ultimaLectura > 8, t - ultimoReinicio > 8, let session, let config = session.configuration {
            ultimoReinicio = t
            session.run(config)
        }
    }

    /// Según la documentación de `setARSession(_:)`: seguimiento del mundo con `worldAlignment = .gravity`,
    /// sin colaboración, sin cara, sin mapa inicial y un delegado que no intenta relocalizar.
    /// Se llama antes de `run` y una sola vez por `NISession`.
    private func attachARSession(to session: NISession) {
        guard arSession == nil, ARWorldTrackingConfiguration.isSupported else { return }
        let ar = ARSession()
        ar.delegate = arDelegate
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravity
        config.isCollaborationEnabled = false
        config.userFaceTrackingEnabled = false
        config.initialWorldMap = nil
        session.setARSession(ar)
        ar.run(config)
        arSession = ar
    }

    /// La dirección llega a ratos: sin ella en una lectura, se mantiene la última 1,5 s en vez de borrar la flecha
    /// (antes parpadeaba en cada lectura sin dirección y casi no se veía).
    fileprivate func apply(_ object: NINearbyObject) {
        distance = object.distance
        let t = ProcessInfo.processInfo.systemUptime
        ultimaLectura = t
        let crudo = Self.rawAngle(object)
        let directo = rumbo.lectura(crudo, en: t)
        if let crudo, let h = rumboPropio {
            // Con giroscopio: solo las lecturas de verdad (no la que se mantiene 1,5 s) fijan el rumbo en el mundo,
            // y la flecha sale de ahí, también cuando no hay dirección.
            mundo.lectura(relativo: crudo, rumbo: h, en: t)
        }
        if crudo != nil { ultimaDireccion = t }
        // Dirección real ahora: manda ella. Sin dirección (el otro detrás, o fuera del cono): el rumbo guardado en el mundo.
        angle = crudo != nil ? directo : (rumboPropio.flatMap { mundo.flecha(rumbo: $0, en: t) } ?? directo)
        if angle != nil { needsMovement = false }
        onUpdate?(object.distance)
    }

    /// Vector de dirección (UWB, o con la cámara una vez que converge); si no hay, el ángulo horizontal
    /// (iOS 16+, con ayuda de la cámara llega más a menudo que el vector). Positivo = a la derecha, como `asin(x)`.
    private static func rawAngle(_ object: NINearbyObject) -> Double? {
        if let d = object.direction { return Bearing.arrowAngle(x: d.x, y: d.y, z: d.z) }
        if let h = object.horizontalAngle { return Double(h) }
        return nil
    }

    fileprivate func removed(reason: NINearbyObject.RemovalReason, session: NISession) {
        distance = nil
        angle = nil
        rumbo.reiniciar()
        mundo.reiniciar()
        onLost?()
        switch reason {
        case .peerEnded:
            // El otro cerró su sesión: su próximo token (nuevo) se aceptará aunque llegue del servidor.
            running = false
            peerToken = nil
            peerTokenFromPeer = false
        case .timeout:
            // Si el otro cerró Kith sin avisar (no llega `.peerEnded`), su token ya no vale: se deja paso
            // al nuevo que suba al servidor, y mientras tanto se sigue intentando con el de siempre.
            peerTokenFromPeer = false
            if let config = session.configuration { session.run(config) }
        @unknown default:
            if let config = session.configuration { session.run(config) }
        }
    }

    fileprivate func failed(_ error: any Error) {
        lastError = error.localizedDescription
        running = false
        session = nil
        arSession?.pause()
        arSession = nil
        let denied = (error as? NIError)?.code == .userDidNotAllow
        if denied { permisoDenegado = true }
        guard !denied, restarts < 3, let token = peerToken else { return }
        // Sesión nueva (y token propio nuevo, que se reenvía) contra el mismo token del otro.
        restarts += 1
        let fromPeer = peerTokenFromPeer
        peerToken = nil
        run(peerTokenBase64: token, fromPeer: fromPeer)
    }

    fileprivate func converged(_ status: NIAlgorithmConvergenceStatus) {
        if case .notConverged = status { needsMovement = true } else if status == .converged { needsMovement = false }
    }
}

extension NearbyFinder: @preconcurrency NISessionDelegate {
    func session(_ session: NISession, didUpdate nearbyObjects: [NINearbyObject]) {
        guard let object = nearbyObjects.first else { return }
        apply(object)
    }

    func session(_ session: NISession, didRemove nearbyObjects: [NINearbyObject], reason: NINearbyObject.RemovalReason) {
        removed(reason: reason, session: session)
    }

    func session(_ session: NISession, didUpdateAlgorithmConvergence convergence: NIAlgorithmConvergence, for object: NINearbyObject?) {
        converged(convergence.status)
    }

    func sessionWasSuspended(_ session: NISession) {}

    func sessionSuspensionEnded(_ session: NISession) {
        if let config = session.configuration { session.run(config) }
    }

    func session(_ session: NISession, didInvalidateWith error: any Error) {
        guard session === self.session else { return }
        failed(error)
    }
}

/// Delegado de la `ARSession` compartida: NearbyInteraction pide que no intente relocalizar.
private final class ARBridge: NSObject, ARSessionDelegate {
    nonisolated func sessionShouldAttemptRelocalization(_ session: ARSession) -> Bool { false }
}
