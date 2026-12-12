import MapKit
import SwiftUI

/// Cómo llegar sin salir de Kith: ruta a pie con MapKit, tiempo, distancia y una flecha que apunta al sitio.
struct RutaView: View {
    let local: Local

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var guia = GuiaRuta()
    @State private var ruta: MKRoute?
    @State private var sinRuta = false
    @State private var posicion: MapCameraPosition
    /// Ángulo acumulado de la flecha, para girar siempre por el camino corto.
    @State private var angulo: Double = 0
    @State private var rutasListas = 0
    /// Modo demo (Yo › Ajustes): un paseo simulado sustituye al GPS y a la brújula.
    @State private var paseo: PaseoSimulado?
    /// Ruta guardada (caché o sembrada) cuando MapKit no responde o en el paseo de demo.
    @State private var rutaGuardada: [CLLocationCoordinate2D]?
    @State private var guardada: RutaGuardada?

    init(local: Local) {
        self.local = local
        _posicion = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon),
            latitudinalMeters: 900, longitudinalMeters: 900)))
        if UserDefaults.standard.bool(forKey: "kith.demo.paseo") {
            let destino = CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon)
            _paseo = State(initialValue: PaseoSimulado.desde(destino: destino, guardada: AlmacenRutas.cargar(localId: local.id)))
        }
    }

    /// GPS de verdad o el paseo de demo: el resto de la vista solo lee de aquí.
    private var fuente: any FuenteRuta { paseo ?? guia }
    private var simulada: Bool { paseo != nil }
    private var permiso: GuiaRuta.Permiso { simulada ? .concedido : guia.permiso }
    private var hayBrujula: Bool { simulada || guia.hayBrujula }

    private var puntoActual: CLLocationCoordinate2D? {
        guard let lat = fuente.latitud, let lon = fuente.longitud else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    /// Segundos andando que quedan: MapKit, o la ruta guardada (descontando lo andado en el paseo).
    private var etaRuta: Double? {
        if let ruta { return ruta.expectedTravelTime }
        guard let guardada, rutaGuardada != nil else { return nil }
        return guardada.eta * fraccionRestante
    }

    private var distanciaRuta: Double? {
        if let ruta { return ruta.distance }
        guard let guardada, rutaGuardada != nil else { return nil }
        return guardada.distancia * fraccionRestante
    }

    private var fraccionRestante: Double {
        guard let paseo, paseo.total > 0 else { return 1 }
        return max(0, 1 - paseo.recorrido / paseo.total)
    }

    private var destino: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon) }

    private var distancia: Double? {
        guard let lat = fuente.latitud, let lon = fuente.longitud else { return nil }
        return Rumbo.distancia(latA: lat, lonA: lon, latB: local.lat, lonB: local.lon)
    }

    private var relativo: Double? {
        guard let lat = fuente.latitud, let lon = fuente.longitud else { return nil }
        let r = Rumbo.rumbo(latA: lat, lonA: lon, latB: local.lat, lonB: local.lon)
        return Rumbo.relativo(rumbo: r, orientacion: fuente.orientacion)
    }

    /// Con brújula de verdad y la flecha al frente: sigue recto.
    private var alineado: Bool {
        guard fuente.orientacion != nil, let relativo else { return false }
        return Rumbo.alineado(relativo)
    }

    private var hasLlegado: Bool { (distancia ?? .infinity) < 30 }

    var body: some View {
        mapa
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 8) {
                    cabecera
                    if simulada { capsulaDemo }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { panel }
            .background(Theme.accent)
            .preferredColorScheme(.light)
            .onAppear { fuente.empezar() }
            .onDisappear { fuente.parar() }
            .task(id: fuente.tieneUbicacion) { await calcularRuta() }
            // En cuanto sabe dónde estás, el mapa te sigue y gira con la brújula, como al ir andando.
            // Sin brújula (simulador) solo te sigue; si mueves el mapa, el botón de ubicación lo devuelve.
            .onChange(of: fuente.tieneUbicacion, initial: true) { _, hay in
                guard hay, permiso == .concedido, !simulada else { return }
                let seguir = MapCameraPosition.userLocation(followsHeading: true, fallback: posicion)
                if reduceMotion { posicion = seguir } else { withAnimation(.smooth(duration: 0.6)) { posicion = seguir } }
            }
            // Paseo de demo: MapKit no sigue una ubicación falsa, así que la cámara va con el paseante y gira con él.
            .onChange(of: paseo?.recorrido) { _, _ in
                guard let punto = puntoActual, simulada else { return }
                let camara = MapCameraPosition.camera(MapCamera(centerCoordinate: punto, distance: 450,
                                                                heading: fuente.orientacion ?? 0, pitch: 40))
                if reduceMotion { posicion = camara } else { withAnimation(.linear(duration: 1)) { posicion = camara } }
            }
            .onChange(of: relativo) { _, nuevo in
                guard let nuevo else { return }
                let siguiente = Rumbo.acumular(anterior: angulo, nuevo: nuevo)
                if reduceMotion { angulo = siguiente } else { withAnimation(.linear(duration: 0.1)) { angulo = siguiente } }
            }
            .sensoryFeedback(Haptics.aterriza, trigger: rutasListas)
            .sensoryFeedback(Haptics.elegir, trigger: alineado) { _, a in a }
            .sensoryFeedback(Haptics.confirmar, trigger: hasLlegado) { _, l in l }
    }

    // MARK: - Mapa

    private var mapa: some View {
        Map(position: $posicion) {
            if !simulada { UserAnnotation() }
            Marker(local.nombre, systemImage: "cup.and.saucer.fill", coordinate: destino)
                .tint(Theme.azul700)
            if let ruta, permiso == .concedido {
                MapPolyline(ruta.polyline)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
            } else if let rutaGuardada {
                MapPolyline(coordinates: rutaGuardada)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
            }
            if simulada, let punto = puntoActual {
                Annotation("", coordinate: punto) { paseante }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .ignoresSafeArea(edges: .bottom)
        // Mapa claro siempre: nada de fondos negros en Kith.
        .environment(\.colorScheme, .light)
    }

    private var cabecera: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.kith(.headline, .bold))
                    .foregroundStyle(Theme.noche)
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .kithGlass(in: Circle())
            }
            .buttonStyle(.softPlain)
            .accessibilityLabel("Cerrar la ruta")
            VStack(alignment: .leading, spacing: 1) {
                Text(local.nombre)
                    .font(.kithTexto(17, .bold))
                    .foregroundStyle(Theme.noche)
                    .lineLimit(1)
                Text(local.barrio)
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.pizarra)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if let eta = etaRuta, permiso == .concedido {
                Label(Rumbo.textoMinutos(eta), systemImage: "figure.walk")
                    .font(.kithDato(15, .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 36)
                    .background(Theme.accent, in: Capsule())
                    .contentTransition(.numericText())
                    .accessibilityLabel("\(Rumbo.textoMinutos(eta)) andando")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .padding(.horizontal, Theme.margin)
        .padding(.top, 4)
    }

    // MARK: - Panel con la brújula

    @ViewBuilder
    private var panel: some View {
        VStack(spacing: 14) {
            switch permiso {
            case .denegado: sinPermiso
            case .pendiente: buscando("Pidiendo tu ubicación…")
            case .concedido:
                if fuente.tieneUbicacion { brujula } else { buscando("Buscando dónde estás…") }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .shadow(color: Theme.noche.opacity(0.22), radius: 24, y: 10)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .animation(reduceMotion ? nil : Movimiento.llegada, value: permiso)
        .animation(reduceMotion ? nil : Movimiento.llegada, value: ruta != nil)
    }

    private func buscando(_ texto: String) -> some View {
        HStack(spacing: 10) {
            ProgressView().tint(Theme.azul700)
            Text(texto).font(.kithTexto(16, .semibold)).foregroundStyle(Theme.noche)
        }
        .frame(minHeight: 60)
    }

    private var sinPermiso: some View {
        VStack(spacing: 6) {
            Image(systemName: "location.slash")
                .font(.kith(.title2, .semibold))
                .foregroundStyle(Theme.azul700)
            Text("Sin tu ubicación no podemos guiarte")
                .font(.kithTexto(17, .bold))
                .foregroundStyle(Theme.noche)
            Text("El sitio está en el mapa. Si quieres la ruta, activa la ubicación de Kith en Ajustes, en Privacidad.")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.pizarra)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var brujula: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle().fill(alineado || hasLlegado ? Theme.accent : Theme.hielo)
                Image(systemName: hasLlegado ? "cup.and.saucer.fill" : "location.north.fill")
                    .font(.kith(.largeTitle, .bold))
                    .foregroundStyle(alineado || hasLlegado ? Theme.textPrimary : Theme.azul700)
                    .rotationEffect(.degrees(hasLlegado ? 0 : angulo))
            }
            .frame(width: 84, height: 84)
            .animation(reduceMotion ? nil : Movimiento.cambio, value: alineado)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(titular)
                    .font(.kithTexto(18, .bold))
                    .foregroundStyle(Theme.noche)
                    .fixedSize(horizontal: false, vertical: true)
                if let detalle {
                    Text(detalle)
                        .font(.kithDato(15, .semibold))
                        .foregroundStyle(Theme.azul700)
                        .contentTransition(.numericText())
                }
                Text(nota)
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.pizarra)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }

    private var titular: String {
        if hasLlegado { return "Ya estás en el sitio" }
        if fuente.orientacion == nil { return "Hacia allí" }
        return alineado ? "Sigue recto" : "Gira hasta que la flecha apunte arriba"
    }

    private var detalle: String? {
        if hasLlegado { return nil }
        if let eta = etaRuta, let metros = distanciaRuta { return "\(Rumbo.textoMinutos(eta)) andando · \(Rumbo.textoDistancia(metros))" }
        return distancia.map { "\(Rumbo.textoDistancia($0)) en línea recta" }
    }

    private var nota: String {
        if hasLlegado { return "Abre la quedada y pulsa «He llegado»." }
        var partes: [String] = []
        if sinRuta { partes.append("No encontramos un camino a pie: la flecha te lleva en línea recta.") }
        if !hayBrujula { partes.append("Este dispositivo no tiene brújula: la flecha marca el rumbo respecto al norte.") }
        else if fuente.orientacion == nil { partes.append("Calibrando la brújula: mueve el móvil haciendo un ocho.") }
        return partes.isEmpty ? "La flecha apunta al sitio desde donde estás." : partes.joined(separator: " ")
    }

    // MARK: - Ruta

    private func calcularRuta() async {
        guard let lat = fuente.latitud, let lon = fuente.longitud, ruta == nil else { return }
        // Paseo de demo: nada de red, la ruta guardada basta.
        if simulada {
            usarGuardada(cerca: nil)
            return
        }
        let peticion = MKDirections.Request()
        peticion.source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)))
        let llegada = MKMapItem(placemark: MKPlacemark(coordinate: destino))
        llegada.name = local.nombre
        peticion.destination = llegada
        peticion.transportType = .walking
        guard let encontrada = try? await MKDirections(request: peticion).calculate().routes.first else {
            // Sin red: la última ruta buena (o la sembrada), si de verdad pasa cerca de ti; si no, línea recta.
            sinRuta = !usarGuardada(cerca: CLLocationCoordinate2D(latitude: lat, longitude: lon))
            return
        }
        sinRuta = false
        rutaGuardada = nil
        AlmacenRutas.guardar(AlmacenRutas.desde(encontrada), localId: local.id)
        withAnimation(reduceMotion ? nil : Movimiento.llegada) {
            ruta = encontrada
            let r = encontrada.polyline.boundingMapRect
            posicion = .rect(r.insetBy(dx: -r.size.width * 0.3 - 200, dy: -r.size.height * 0.45 - 300))
        }
        rutasListas += 1
    }

    /// Pinta la ruta guardada. Con `cerca`, solo si pasa a menos de 150 m de ti (si no, engañaría).
    @discardableResult
    private func usarGuardada(cerca: CLLocationCoordinate2D?) -> Bool {
        // En el paseo de demo se pinta justo lo que anda el paseante (también la ruta sintética si no hay guardada).
        let delPaseo = paseo.map { p in
            RutaGuardada(coords: p.coords.map { [$0.latitude, $0.longitude] }, distancia: p.total,
                         eta: p.total / max(p.velocidad, 0.1), fecha: .now)
        }
        guard let g = guardada ?? delPaseo ?? AlmacenRutas.cargar(localId: local.id) else { return false }
        let puntos = g.coordenadas
        guard puntos.count >= 2 else { return false }
        if let cerca {
            let minima = puntos.map { Rumbo.distancia(latA: cerca.latitude, lonA: cerca.longitude,
                                                      latB: $0.latitude, lonB: $0.longitude) }.min() ?? .infinity
            guard minima < 150 else { return false }
        }
        withAnimation(reduceMotion ? nil : Movimiento.llegada) {
            guardada = g
            rutaGuardada = puntos
        }
        rutasListas += 1
        return true
    }

    // MARK: - Paseo de demo

    /// Quien anda en el paseo simulado: punto azul con borde blanco y un cono hacia donde va.
    private var paseante: some View {
        ZStack {
            ConoRumbo()
                .fill(Theme.accent.opacity(0.28))
                .frame(width: 56, height: 56)
                .rotationEffect(.degrees((fuente.orientacion ?? 0) - mapaHeading))
            Circle().fill(Theme.accent)
                .overlay(Circle().stroke(.white, lineWidth: 3))
                .frame(width: 18, height: 18)
                .shadow(color: Theme.noche.opacity(0.25), radius: 4, y: 2)
        }
        .accessibilityElement()
        .accessibilityLabel("Tú, en el paseo de demo")
    }

    /// En el paseo la cámara gira con el rumbo, así que el cono apunta siempre hacia arriba del mapa.
    private var mapaHeading: Double { simulada ? (fuente.orientacion ?? 0) : 0 }

    /// Honesto en el escenario: se ve que es un paseo simulado.
    private var capsulaDemo: some View {
        Label("Paseo de demo", systemImage: "figure.walk.motion")
            .font(.kithTexto(14, .bold))
            .foregroundStyle(Theme.noche)
            .padding(.horizontal, 14)
            .frame(minHeight: 32)
            .background(Color.white, in: Capsule())
            .shadow(color: Theme.noche.opacity(0.18), radius: 10, y: 4)
            .accessibilityLabel("Paseo de demo: la ubicación es simulada")
    }
}

/// Cono de rumbo: abanico de 60° que sale del centro hacia arriba.
private nonisolated struct ConoRumbo: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        p.move(to: c)
        p.addArc(center: c, radius: rect.width / 2, startAngle: .degrees(-120), endAngle: .degrees(-60), clockwise: false)
        p.closeSubpath()
        return p
    }
}
