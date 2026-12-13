import MapKit
import SwiftUI

/// Cómo llegar sin salir de Kith: ruta a pie con MapKit, tiempo, distancia y una flecha que apunta al sitio.
struct RutaView: View {
    let local: Local
    /// Al llegar, «He llegado» cierra la ruta y marca la llegada (lo mismo que el botón del ticket).
    var onLlegado: (() -> Void)?

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var guia = GuiaRuta()
    @State private var ruta: MKRoute?
    @State private var sinRuta = false
    @State private var calculando = false
    /// Desde dónde se pidió la última ruta: si falló, se vuelve a pedir al moverte 50 m.
    @State private var origenRuta: CLLocationCoordinate2D?
    @State private var intentoRuta = 0
    @State private var posicion: MapCameraPosition
    /// Ángulo acumulado de la flecha, para girar siempre por el camino corto.
    @State private var angulo: Double = 0
    @State private var rutasListas = 0
    /// Con histéresis: el ruido del GPS y de la brújula no hace parpadear el estado ni repetir la vibración.
    @State private var alineado = false
    @State private var llegado = false
    @State private var ultimoAviso = Date.distantPast
    /// Cuánto se espera una primera posición antes de decir que no hay señal.
    private static let esperaUbicacion: Duration = .seconds(15)

    init(local: Local, onLlegado: (() -> Void)? = nil) {
        self.local = local
        self.onLlegado = onLlegado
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

    private var claveRuta: String { "\(guia.tieneUbicacion)-\(intentoRuta)" }

    var body: some View {
        mapa
            .safeAreaInset(edge: .top, spacing: 0) { cabecera }
            .safeAreaInset(edge: .bottom, spacing: 0) { panel }
            .background(Theme.accent)
            .presentationBackground(Theme.accent)
            .preferredColorScheme(.light)
            .onAppear { guia.empezar() }
            .onDisappear { guia.parar() }
            // Sin posición en 15 s: se dice y se ofrece reintentar, nunca un spinner eterno.
            .task(id: guia.permiso) {
                guard guia.permiso == .concedido, !guia.tieneUbicacion else { return }
                try? await Task.sleep(for: Self.esperaUbicacion)
                if !Task.isCancelled { guia.sinRespuesta() }
            }
            .task(id: claveRuta) { await buscarRuta() }
            // En cuanto sabe dónde estás, el mapa te sigue y gira con la brújula, como al ir andando.
            // Sin brújula (simulador) solo te sigue; si mueves el mapa, el botón de ubicación lo devuelve.
            .onChange(of: guia.tieneUbicacion, initial: true) { _, hay in
                guard hay, guia.permiso == .concedido else { return }
                seguirme()
                if let lat = guia.latitud, let lon = guia.longitud {
                    // Tu zona (~200 m) para que los minutos de cada café sean de verdad.
                    Task { await ZonaKith.shared.enviar(lat: lat, lon: lon, app) }
                }
            }
            .onChange(of: relativo) { _, nuevo in
                guard let nuevo else { return }
                let siguiente = Rumbo.acumular(anterior: angulo, nuevo: nuevo)
                if reduceMotion { angulo = siguiente } else { withAnimation(.linear(duration: 0.1)) { angulo = siguiente } }
                let ahora = guia.orientacion != nil && Rumbo.alineado(nuevo, antes: alineado)
                if ahora != alineado { alineado = ahora }
            }
            .onChange(of: distancia) { _, d in
                guard let d else { return }
                if !llegado, Rumbo.llegado(distancia: d, precision: guia.precision, antes: false) {
                    withAnimation(reduceMotion ? nil : Movimiento.llegada) { llegado = true }
                }
                reintentarRutaSiTeMueves()
            }
            .onChange(of: alineado) { _, a in if a, !llegado { anunciar("Sigue recto: el sitio está delante de ti.") } }
            .onChange(of: llegado) { _, l in if l { anunciar("Has llegado a \(local.nombre).", siempre: true) } }
            .sensoryFeedback(Haptics.aterriza, trigger: rutasListas)
            .sensoryFeedback(Haptics.elegir, trigger: alineado) { _, a in a && !llegado }
            .sensoryFeedback(Haptics.confirmar, trigger: llegado) { _, l in l }
    }

    // MARK: - Mapa

    private var mapa: some View {
        Map(position: $posicion) {
            UserAnnotation()
            Marker(local.nombre, systemImage: "cup.and.saucer.fill", coordinate: destino)
                .tint(Theme.azul700)
            if let ruta, guia.permiso == .concedido, !llegado {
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
            if llegado {
                chip("Has llegado", icono: "checkmark")
                    .accessibilityLabel("Has llegado")
            } else if let ruta, guia.permiso == .concedido {
                chip(Rumbo.textoMinutos(ruta.expectedTravelTime), icono: "figure.walk")
                    .accessibilityLabel("\(Rumbo.textoMinutos(ruta.expectedTravelTime)) andando")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .padding(.horizontal, Theme.margin)
        .padding(.top, 4)
    }

    private func chip(_ texto: String, icono: String) -> some View {
        Label(texto, systemImage: icono)
            .font(.kithDato(15, .semibold))
            .foregroundStyle(Theme.textPrimary)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(Theme.accent, in: Capsule())
            .contentTransition(.numericText())
    }

    // MARK: - Panel con la brújula

    @ViewBuilder
    private var panel: some View {
        VStack(spacing: 14) {
            switch guia.permiso {
            case .denegado: sinPermiso
            case .sinSenal: sinSenal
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
        .animation(reduceMotion ? nil : Movimiento.llegada, value: llegado)
    }

    private func buscando(_ texto: String) -> some View {
        HStack(spacing: 10) {
            ProgressView().tint(Theme.azul700)
            Text(texto).font(.kithTexto(16, .semibold)).foregroundStyle(Theme.noche)
        }
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
    }

    private func aviso(icono: String, titulo: String, texto: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icono)
                .font(.kith(.title2, .semibold))
                .foregroundStyle(Theme.azul700)
                .accessibilityHidden(true)
            Text(titulo)
                .font(.kithTexto(17, .bold))
                .foregroundStyle(Theme.noche)
                .multilineTextAlignment(.center)
            Text(texto)
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Theme.pizarra)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var sinPermiso: some View {
        VStack(spacing: 14) {
            aviso(icono: "location.slash",
                  titulo: "Sin tu ubicación no podemos guiarte",
                  texto: "El sitio está en el mapa. Para la ruta y la flecha, deja que Kith use tu ubicación mientras la app está abierta.")
            // La única forma de dar el permiso: la página de Kith en Ajustes. Al volver, la ruta arranca sola.
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                Label("Activar ubicación", systemImage: "location.fill")
            }
            .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
            .accessibilityHint("Abre los ajustes de Kith")
        }
    }

    private var sinSenal: some View {
        VStack(spacing: 14) {
            aviso(icono: "location.slash",
                  titulo: "No encontramos tu ubicación",
                  texto: guia.localizacionApagada
                    ? "La Localización del iPhone está apagada: actívala en Ajustes, en Privacidad. El sitio está en el mapa."
                    : "El sitio está en el mapa. Si estás dentro de un edificio, prueba junto a una ventana o en la calle.")
            Button {
                guia.empezar()
            } label: {
                Label("Reintentar", systemImage: "arrow.clockwise")
            }
            .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
        }
    }

    private var brujula: some View {
        VStack(spacing: 16) {
            HStack(spacing: 18) {
                flecha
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
                    } else if calculando, !llegado {
                        HStack(spacing: 6) {
                            ProgressView().controlSize(.mini).tint(Theme.azul700)
                            Text("Calculando la ruta…")
                                .font(.kithTexto(15, .semibold))
                                .foregroundStyle(Theme.azul700)
                        }
                    }
                    Text(nota)
                        .font(.kithTexto(14, .semibold))
                        .foregroundStyle(Theme.pizarra)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
            if llegado, onLlegado != nil {
                Button {
                    onLlegado?()
                    dismiss()
                } label: {
                    Label("He llegado", systemImage: "mappin.and.ellipse")
                }
                .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
                .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                .accessibilityHint("Avisa a tu kith y os guía el uno al otro")
            }
        }
    }

    private var flecha: some View {
        ZStack {
            Circle().fill(alineado || llegado ? Theme.accent : Theme.hielo)
            if llegado {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.kith(.largeTitle, .bold))
                    .foregroundStyle(.white)
            } else {
                Aguja()
                    .fill(alineado ? Color.white : Theme.azul700)
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(angulo))
            }
        }
        .frame(width: 84, height: 84)
        .animation(reduceMotion ? nil : Movimiento.cambio, value: alineado)
        // VoiceOver: la flecha dicha con palabras, no "mira la flecha".
        .accessibilityElement()
        .accessibilityLabel("Dirección del sitio")
        .accessibilityValue(direccionHablada)
    }

    private var direccionHablada: String {
        if llegado { return "Has llegado" }
        guard let relativo else { return "Sin dirección todavía" }
        if guia.orientacion == nil { return "Sin brújula: \(Rumbo.textoDireccion(relativo)) si miras al norte" }
        return Rumbo.textoDireccion(relativo)
    }

    private var titular: String {
        if llegado { return "Ya estás en el sitio" }
        if guia.orientacion == nil { return "Hacia allí" }
        if alineado { return "Sigue recto" }
        if voiceOver, let relativo { return Rumbo.textoDireccion(relativo) }
        return "Gira hasta que la flecha apunte arriba"
    }

    private var detalle: String? {
        if llegado { return nil }
        if let ruta { return "\(Rumbo.textoMinutos(ruta.expectedTravelTime)) andando · \(Rumbo.textoDistancia(ruta.distance))" }
        if calculando { return nil }
        return distancia.map { "\(Rumbo.textoDistancia($0)) en línea recta" }
    }

    private var nota: String {
        if llegado {
            return onLlegado == nil ? "Ya puedes buscar a tu kith." : "Pulsa «He llegado» y Kith os guía el uno al otro."
        }
        var partes: [String] = []
        if sinRuta { partes.append("No encontramos un camino a pie: la flecha te lleva en línea recta.") }
        if !guia.hayBrujula { partes.append("Este dispositivo no tiene brújula: la flecha marca el rumbo respecto al norte.") }
        else if guia.orientacion == nil { partes.append("Calibrando la brújula: mueve el móvil haciendo un ocho.") }
        return partes.isEmpty ? "La flecha apunta al sitio desde donde estás." : partes.joined(separator: " ")
    }

    // MARK: - Cámara y avisos

    private func seguirme() {
        let seguir = MapCameraPosition.userLocation(followsHeading: true, fallback: posicion)
        if reduceMotion { posicion = seguir } else { withAnimation(.smooth(duration: 0.6)) { posicion = seguir } }
    }

    /// VoiceOver: como mucho un aviso cada 10 s (la llegada siempre se dice).
    private func anunciar(_ texto: String, siempre: Bool = false) {
        guard voiceOver, siempre || Date().timeIntervalSince(ultimoAviso) > 10 else { return }
        ultimoAviso = Date()
        AccessibilityNotification.Announcement(texto).post()
    }

    // MARK: - Ruta

    /// Pide la ruta a pie y, si falla (mala red en la calle), lo vuelve a intentar a los 2, 5 y 10 s.
    private func buscarRuta() async {
        guard guia.tieneUbicacion, ruta == nil else { return }
        for espera in [0, 2, 5, 10] {
            if espera > 0 {
                try? await Task.sleep(for: .seconds(espera))
                if Task.isCancelled || ruta != nil { return }
            }
            if await calcularRuta() { return }
        }
    }

    /// Agotados los reintentos, se vuelve a pedir cuando te has movido 50 m desde el último intento.
    private func reintentarRutaSiTeMueves() {
        guard sinRuta, !calculando, ruta == nil, let o = origenRuta, let lat = guia.latitud, let lon = guia.longitud else { return }
        if Rumbo.distancia(latA: o.latitude, lonA: o.longitude, latB: lat, lonB: lon) > 50 { intentoRuta += 1 }
    }

    private func calcularRuta() async -> Bool {
        guard let lat = guia.latitud, let lon = guia.longitud, ruta == nil else { return ruta != nil }
        let origen = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        origenRuta = origen
        calculando = true
        defer { calculando = false }
        let peticion = MKDirections.Request()
        peticion.source = MKMapItem(placemark: MKPlacemark(coordinate: origen))
        let llegada = MKMapItem(placemark: MKPlacemark(coordinate: destino))
        llegada.name = local.nombre
        peticion.destination = llegada
        peticion.transportType = .walking
        guard let encontrada = try? await MKDirections(request: peticion).calculate().routes.first else {
            sinRuta = true
            return false
        }
        sinRuta = false
        let r = encontrada.polyline.boundingMapRect
        let vistaGeneral = MapCameraPosition.rect(r.insetBy(dx: -r.size.width * 0.3 - 200, dy: -r.size.height * 0.45 - 300))
        withAnimation(reduceMotion ? nil : Movimiento.llegada) {
            ruta = encontrada
            // Un vistazo a la ruta entera y, a los 2 s, otra vez contigo y girando con la brújula.
            if !llegado { posicion = vistaGeneral }
        }
        rutasListas += 1
        if !llegado {
            try? await Task.sleep(for: .seconds(2))
            // Si mientras tanto mueves el mapa, se respeta: el botón de ubicación te devuelve.
            if !Task.isCancelled, guia.permiso == .concedido, !posicion.positionedByUser { seguirme() }
        }
        return true
    }
}
