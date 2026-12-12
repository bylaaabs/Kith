import MapKit
import SwiftUI

/// Cómo llegar sin salir de Kith: ruta a pie con MapKit, tiempo, distancia y una flecha que apunta al sitio.
struct RutaView: View {
    let local: Local

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var guia = GuiaRuta()
    @State private var ruta: MKRoute?
    @State private var sinRuta = false
    @State private var posicion: MapCameraPosition
    /// Ángulo acumulado de la flecha, para girar siempre por el camino corto.
    @State private var angulo: Double = 0
    @State private var rutasListas = 0
    // Relevo: del café a la persona sin salir de aquí (Features/Rumbo).
    @State private var relevo: Relevo.Fase = .cafe
    @State private var quedadas: [Quedada] = []
    @State private var buscando: Quedada?
    @State private var encounter = Encounter()
    @State private var buscandoAhora = false

    init(local: Local) {
        self.local = local
        _posicion = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon),
            latitudinalMeters: 900, longitudinalMeters: 900)))
    }

    private var destino: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon) }

    private var distancia: Double? {
        guard let lat = guia.latitud, let lon = guia.longitud else { return nil }
        return Rumbo.distancia(latA: lat, lonA: lon, latB: local.lat, lonB: local.lon)
    }

    private var relativo: Double? {
        guard let lat = guia.latitud, let lon = guia.longitud else { return nil }
        let r = Rumbo.rumbo(latA: lat, lonA: lon, latB: local.lat, lonB: local.lon)
        return Rumbo.relativo(rumbo: r, orientacion: guia.orientacion)
    }

    /// Con brújula de verdad y la flecha al frente: sigue recto.
    private var alineado: Bool {
        guard guia.orientacion != nil, let relativo else { return false }
        return Rumbo.alineado(relativo)
    }

    private var hasLlegado: Bool { (distancia ?? .infinity) < 30 }

    /// La quedada de hoy en este sitio, si la hay: con ella la ruta ofrece buscar a la persona al llegar.
    private var quedadaAqui: Quedada? {
        // Igual que «He llegado» en la quedada: solo la de hoy (o ya llegada, o en demo), nunca una de otro día.
        quedadas.first { q in
            q.local?.id == local.id && [.confirmada, .llegado].contains(q.estado)
                && (Formato.esHoy(q.hora) || q.yoLlegado || app.encuentroSimulado || app.atajosDemo)
        }
    }

    private var siguienteRelevo: Relevo.Fase {
        Relevo.fase(anterior: relevo, distanciaCafe: distancia, otroLlegado: quedadaAqui?.otroLlegado ?? false,
                    parConectado: encounter.link.isConnected, uwb: encounter.finder.distance)
    }

    var body: some View {
        mapa
            .safeAreaInset(edge: .top, spacing: 0) { cabecera }
            .safeAreaInset(edge: .bottom, spacing: 0) { panel }
            .background(Theme.accent)
            .preferredColorScheme(.light)
            .onAppear { guia.empezar() }
            .onDisappear { guia.parar() }
            .task(id: guia.tieneUbicacion) { await calcularRuta() }
            // En cuanto sabe dónde estás, el mapa te sigue y gira con la brújula, como al ir andando.
            // Sin brújula (simulador) solo te sigue; si mueves el mapa, el botón de ubicación lo devuelve.
            .onChange(of: guia.tieneUbicacion, initial: true) { _, hay in
                guard hay, guia.permiso == .concedido else { return }
                let seguir = MapCameraPosition.userLocation(followsHeading: true, fallback: posicion)
                if reduceMotion { posicion = seguir } else { withAnimation(.smooth(duration: 0.6)) { posicion = seguir } }
            }
            .onChange(of: relativo) { _, nuevo in
                guard let nuevo else { return }
                let siguiente = Rumbo.acumular(anterior: angulo, nuevo: nuevo)
                if reduceMotion { angulo = siguiente } else { withAnimation(.linear(duration: 0.1)) { angulo = siguiente } }
            }
            .sensoryFeedback(Haptics.aterriza, trigger: rutasListas)
            .sensoryFeedback(Haptics.elegir, trigger: alineado) { _, a in a }
            .sensoryFeedback(Haptics.confirmar, trigger: hasLlegado) { _, l in l }
            // Relevo: carga las quedadas y, ya en el sitio, las refresca para saber si el otro ha llegado.
            .task(id: relevo == .cafe) {
                repeat {
                    if let todas = await app.intentar(silencioso: true, { try await $0.quedadas() }) { quedadas = todas }
                    guard relevo != .cafe else { return }
                    try? await Task.sleep(for: .seconds(6))
                } while !Task.isCancelled
            }
            .onChange(of: siguienteRelevo) { _, nueva in
                if reduceMotion { relevo = nueva } else { withAnimation(Movimiento.llegada) { relevo = nueva } }
            }
            .fullScreenCover(item: $buscando, onDismiss: {
                // Al volver del buscador (o del revelado) el aviso refleja el estado real enseguida.
                Task { if let todas = await app.intentar(silencioso: true, { try await $0.quedadas() }) { quedadas = todas } }
            }) { q in
                EncounterFlowView(mode: .quedada(q), encounter: encounter)
            }
    }

    // MARK: - Mapa

    private var mapa: some View {
        Map(position: $posicion) {
            UserAnnotation()
            Marker(local.nombre, systemImage: "cup.and.saucer.fill", coordinate: destino)
                .tint(Theme.azul700)
            if let ruta, guia.permiso == .concedido {
                MapPolyline(ruta.polyline)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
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
            if let ruta, guia.permiso == .concedido {
                Label(Rumbo.textoMinutos(ruta.expectedTravelTime), systemImage: "figure.walk")
                    .font(.kithDato(15, .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 36)
                    .background(Theme.accent, in: Capsule())
                    .contentTransition(.numericText())
                    .accessibilityLabel("\(Rumbo.textoMinutos(ruta.expectedTravelTime)) andando")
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
        VStack(spacing: 12) {
            if let q = quedadaAqui, relevo != .cafe, guia.permiso == .concedido {
                RelevoBanner(quedada: q, fase: relevo, distancia: distancia, ocupado: buscandoAhora) {
                    Task { await buscar(q) }
                }
                .padding(.horizontal, Theme.margin)
                .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
            panelRuta
        }
        .animation(reduceMotion ? nil : Movimiento.llegada, value: relevo)
    }

    @ViewBuilder
    private var panelRuta: some View {
        VStack(spacing: 14) {
            switch guia.permiso {
            case .denegado: sinPermiso
            case .pendiente: buscando("Pidiendo tu ubicación…")
            case .concedido:
                if guia.tieneUbicacion { brujula } else { buscando("Buscando dónde estás…") }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .shadow(color: Theme.noche.opacity(0.22), radius: 24, y: 10)
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .animation(reduceMotion ? nil : Movimiento.llegada, value: guia.permiso)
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
            BrujulaRelevo(fase: quedadaAqui == nil ? .cafe : relevo, angulo: angulo, alineado: alineado, llegado: hasLlegado)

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
        if guia.orientacion == nil { return "Hacia allí" }
        return alineado ? "Sigue recto" : "Gira hasta que la flecha apunte arriba"
    }

    private var detalle: String? {
        if hasLlegado { return nil }
        if let ruta { return "\(Rumbo.textoMinutos(ruta.expectedTravelTime)) andando · \(Rumbo.textoDistancia(ruta.distance))" }
        return distancia.map { "\(Rumbo.textoDistancia($0)) en línea recta" }
    }

    private var nota: String {
        if hasLlegado {
            return quedadaAqui == nil ? "Abre la quedada y pulsa «He llegado»." : "Desde aquí te llevamos hasta tu kith."
        }
        var partes: [String] = []
        if sinRuta { partes.append("No encontramos un camino a pie: la flecha te lleva en línea recta.") }
        if !guia.hayBrujula { partes.append("Este dispositivo no tiene brújula: la flecha marca el rumbo respecto al norte.") }
        else if guia.orientacion == nil { partes.append("Calibrando la brújula: mueve el móvil haciendo un ocho.") }
        return partes.isEmpty ? "La flecha apunta al sitio desde donde estás." : partes.joined(separator: " ")
    }

    // MARK: - Relevo

    /// Como «He llegado» en la quedada: avisa al servidor con el token de NearbyInteraction y abre el buscador aquí mismo.
    private func buscar(_ q: Quedada) async {
        guard !buscandoAhora else { return }
        buscandoAhora = true
        defer { buscandoAhora = false }
        encounter.finder.prepare()
        let token = encounter.finder.myTokenBase64
        guard let actualizada = await app.intentar({ try await $0.llegado(quedada: q.id, niToken: token) }) else { return }
        if let i = quedadas.firstIndex(where: { $0.id == actualizada.id }) { quedadas[i] = actualizada }
        await Recordatorios.shared.sincronizar(actualizada)
        buscando = actualizada
    }

    // MARK: - Ruta

    private func calcularRuta() async {
        guard let lat = guia.latitud, let lon = guia.longitud, ruta == nil else { return }
        let peticion = MKDirections.Request()
        peticion.source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)))
        let llegada = MKMapItem(placemark: MKPlacemark(coordinate: destino))
        llegada.name = local.nombre
        peticion.destination = llegada
        peticion.transportType = .walking
        guard let encontrada = try? await MKDirections(request: peticion).calculate().routes.first else {
            sinRuta = true
            return
        }
        sinRuta = false
        withAnimation(reduceMotion ? nil : Movimiento.llegada) {
            ruta = encontrada
            let r = encontrada.polyline.boundingMapRect
            posicion = .rect(r.insetBy(dx: -r.size.width * 0.3 - 200, dy: -r.size.height * 0.45 - 300))
        }
        rutasListas += 1
    }
}
