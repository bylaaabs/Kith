import EventKit
import EventKitUI
import MapKit
import SwiftUI

// MARK: - Pasos de una quedada

/// Plan → Sitio y hora → Confirmada → He llegado → Kith.
enum PasoQuedada: Int, CaseIterable {
    case match, sitio, confirmada, llegado, conectados

    var titulo: String {
        switch self {
        case .match: "Plan"
        case .sitio: "Sitio y hora"
        case .confirmada: "Confirmada"
        case .llegado: "He llegado"
        case .conectados: "Kith"
        }
    }

    var icono: String {
        switch self {
        case .match: "checkmark.seal.fill"
        case .sitio: "mappin"
        case .confirmada: "calendar"
        case .llegado: "figure.walk"
        case .conectados: "person.2.fill"
        }
    }

    init(_ q: Quedada) {
        switch q.estado {
        case .eligiendo, .propuesta, .cancelada: self = .sitio
        case .confirmada: self = q.yoLlegado ? .llegado : .confirmada
        case .llegado: self = .llegado
        case .conectados: self = .conectados
        }
    }
}

/// Línea de pasos: hechos en color, el actual resaltado, los siguientes apagados.
struct PasosQuedada: View {
    let actual: PasoQuedada
    var compacta = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(PasoQuedada.allCases, id: \.self) { paso in
                VStack(spacing: 6) {
                    HStack(spacing: 0) {
                        linea(activa: paso.rawValue <= actual.rawValue, visible: paso != .match)
                        punto(paso)
                        linea(activa: paso.rawValue < actual.rawValue, visible: paso != .conectados)
                    }
                    .frame(height: compacta ? 14 : 30)
                    if !compacta {
                        Text(paso.titulo)
                            .font(.kith(.caption2, paso == actual ? .bold : .medium))
                            .foregroundStyle(paso == actual ? Theme.textPrimary : Theme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Paso \(actual.rawValue + 1) de \(PasoQuedada.allCases.count): \(actual.titulo)")
    }

    private func punto(_ paso: PasoQuedada) -> some View {
        let hecho = paso.rawValue < actual.rawValue
        let esActual = paso == actual
        let lado: CGFloat = compacta ? (esActual ? 12 : 8) : (esActual ? 28 : 20)
        return ZStack {
            Circle().fill(hecho || esActual ? Theme.accent : Theme.surface2)
            if !compacta {
                Image(systemName: hecho ? "checkmark" : paso.icono)
                    .font(.system(size: esActual ? 12 : 9, weight: .bold))
                    .foregroundStyle(hecho || esActual ? Theme.onAccent : Theme.textSecondary)
            }
        }
        .frame(width: lado, height: lado)
        .background {
            if esActual { Circle().fill(Theme.accent.opacity(0.25)).padding(compacta ? -3 : -5) }
        }
    }

    private func linea(activa: Bool, visible: Bool) -> some View {
        Rectangle()
            .fill(visible ? (activa ? Theme.accent : Theme.line) : .clear)
            .frame(height: 2)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Mapa del local

/// Mapa nativo, quieto, claro, con el pin del local.
struct MapaLocal: View {
    let local: Local
    var distancia: Double = 700
    var conNombre = true

    var body: some View {
        let centro = CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon)
        Map(initialPosition: .camera(MapCamera(centerCoordinate: centro, distance: distancia)), interactionModes: []) {
            Marker(conNombre ? local.nombre : "", systemImage: "cup.and.saucer.fill", coordinate: centro)
                .tint(Theme.azul700)
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
        .environment(\.colorScheme, .light)
        .allowsHitTesting(false)
        .accessibilityLabel("Mapa de \(local.nombre), \(local.barrio)")
    }
}

/// Un solo mapa claro con todos los sitios como pines; el elegido va en noche.
struct MapaLocales: View {
    let locales: [Local]
    let elegido: String?

    private var region: MKCoordinateRegion {
        let lats = locales.map(\.lat), lons = locales.map(\.lon)
        guard let minLat = lats.min(), let maxLat = lats.max(), let minLon = lons.min(), let maxLon = lons.max() else {
            return MKCoordinateRegion()
        }
        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2),
            span: MKCoordinateSpan(latitudeDelta: max(0.004, (maxLat - minLat) * 1.9), longitudeDelta: max(0.004, (maxLon - minLon) * 1.9)))
    }

    var body: some View {
        Map(initialPosition: .region(region), interactionModes: []) {
            ForEach(locales) { local in
                Marker(local.nombre, systemImage: "cup.and.saucer.fill", coordinate: CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon))
                    .tint(local.id == elegido ? Theme.noche : Theme.azul700)
            }
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
        .environment(\.colorScheme, .light)
        .allowsHitTesting(false)
        .accessibilityLabel("Mapa con \(locales.count) sitios")
    }
}

// MARK: - Cuándo

extension Formato {
    /// "Hoy · 18:30", "Mañana · 9:00", "jue 17 dic · 9:00".
    static func cuando(_ iso: String?) -> String? {
        guard let d = fecha(iso) else { return nil }
        let es = Locale(identifier: "es_ES")
        let hora = d.formatted(.dateTime.hour().minute().locale(es))
        let cal = Calendar.current
        if cal.isDateInToday(d) { return "Hoy · \(hora)" }
        if cal.isDateInTomorrow(d) { return "Mañana · \(hora)" }
        return "\(d.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(es))) · \(hora)"
    }

    /// Cuenta atrás humana: "en 25 min", "en 7 h", "en 3 días", "ahora".
    static func cuentaAtras(_ iso: String?, desde ahora: Date = .now) -> String? {
        guard let d = fecha(iso) else { return nil }
        let min = Int(d.timeIntervalSince(ahora) / 60)
        if min < -90 { return nil }
        if min <= 0 { return "ahora" }
        if min < 60 { return "en \(min) min" }
        let h = Int((Double(min) / 60).rounded())
        if h < 20 { return "en \(h) h" }
        let dias = max(1, Int((Double(h) / 24).rounded()))
        return dias == 1 ? "en 1 día" : "en \(dias) días"
    }

    static func esHoy(_ iso: String?) -> Bool {
        fecha(iso).map(Calendar.current.isDateInToday) ?? false
    }

    /// La hora todavía no ha llegado (sin hora, false).
    static func aunNoHaPasado(_ iso: String?, ahora: Date = .now) -> Bool {
        fecha(iso).map { $0 > ahora } ?? false
    }
}

// MARK: - Apple Maps y Calendario

enum AccionesQuedada {
    static func comoLlegar(_ local: Local) {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon)))
        item.name = local.nombre
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking])
    }

    private static func clave(_ id: String) -> String { "kith.calendario.\(id)" }
    static func enCalendario(_ q: Quedada) -> Bool { UserDefaults.standard.bool(forKey: clave(q.id)) }
    static func marcarEnCalendario(_ q: Quedada) { UserDefaults.standard.set(true, forKey: clave(q.id)) }

    /// Evento sin el nombre del otro (aún no os conocéis): lugar con coordenadas, aviso 30 min antes y la pregunta.
    static func evento(_ q: Quedada, en store: EKEventStore) -> EKEvent? {
        guard let local = q.local, let inicio = Formato.fecha(q.hora) else { return nil }
        let e = EKEvent(eventStore: store)
        e.title = q.esACiegas ? "Café a ciegas (Kith)" : "Café (Kith)"
        e.startDate = inicio
        e.endDate = inicio.addingTimeInterval(45 * 60)
        e.location = "\(local.nombre), \(local.barrio), Madrid"
        let lugar = EKStructuredLocation(title: e.location ?? local.nombre)
        lugar.geoLocation = CLLocation(latitude: local.lat, longitude: local.lon)
        e.structuredLocation = lugar
        e.addAlarm(EKAlarm(relativeOffset: -30 * 60))
        e.notes = """
        Para romper el hielo: «\(q.pregunta)»

        Al llegar, abre Kith y pulsa «He llegado»: os guiará el uno al otro.
        """
        return e
    }
}

/// Hoja del sistema para añadir el evento: el usuario lo revisa y lo guarda (no hace falta leer su calendario).
struct EditorEventoCalendario: UIViewControllerRepresentable {
    let quedada: Quedada
    let onFin: (Bool) -> Void

    func makeCoordinator() -> Coordinador { Coordinador(onFin: onFin) }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let vc = EKEventEditViewController()
        let store = EKEventStore()
        vc.eventStore = store
        vc.event = AccionesQuedada.evento(quedada, en: store)
        vc.editViewDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: EKEventEditViewController, context: Context) {}

    final class Coordinador: NSObject, EKEventEditViewDelegate {
        let onFin: (Bool) -> Void
        init(onFin: @escaping (Bool) -> Void) { self.onFin = onFin }

        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            onFin(action == .saved)
        }
    }
}

// MARK: - Tarjeta héroe

/// La próxima quedada como un ticket: hora, sitio y "Con:" tapado; la acción en el talón.
struct QuedadaHero: View {
    let quedada: Quedada
    var mostrarPregunta = false
    let onAbrir: () -> Void
    var onLlegado: (() -> Void)?
    var ocupado = false

    @State private var calendario = false
    @State private var enCalendario = false
    /// Sube cada vez que se guarda el evento: vibra solo al guardar, no al abrir una quedada que ya estaba.
    @State private var guardados = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TicketView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Cita para dos")
                            .font(.kithDisplay(20, .bold, relativeTo: .title3))
                            .foregroundStyle(Theme.noche)
                        Spacer(minLength: 8)
                        if let falta = Formato.cuentaAtras(quedada.hora), quedada.estado != .conectados {
                            Text(falta).font(.kithDato(13, .medium, relativeTo: .footnote)).foregroundStyle(Theme.azul700)
                        }
                    }
                    cuando.padding(.top, 10).padding(.bottom, 12)
                    if let local = quedada.local {
                        FilaTicket(etiqueta: "Dónde") {
                            VStack(alignment: .trailing, spacing: 1) {
                                Text(local.nombre).font(.kithTexto(16, .semibold)).foregroundStyle(Theme.noche).lineLimit(1).minimumScaleFactor(0.8)
                                Text(local.barrio).font(.kithTexto(13)).foregroundStyle(Theme.pizarra).lineLimit(1)
                            }
                        }
                    }
                    FilaTicket(etiqueta: "Con") { BarraTapada(fraccion: 1).frame(width: 112) }
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 16)
            } abajo: {
                acciones
                    .padding(.horizontal, 22)
                    .padding(.top, 22)
                    .padding(.bottom, 22)
            }
            if mostrarPregunta {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Para romper el hielo").font(.kithTexto(14, .medium)).foregroundStyle(Theme.bruma)
                    Text("«\(quedada.pregunta)»")
                        .font(.kithDisplay(17, .bold, relativeTo: .headline))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 4)
            }
        }
        .onAppear { enCalendario = AccionesQuedada.enCalendario(quedada) }
        .sensoryFeedback(Haptics.confirmar, trigger: guardados)
        .sheet(isPresented: $calendario) {
            EditorEventoCalendario(quedada: quedada) { guardado in
                if guardado {
                    AccionesQuedada.marcarEnCalendario(quedada)
                    enCalendario = true
                    guardados += 1
                }
                calendario = false
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var cuando: some View {
        if let texto = Formato.cuando(quedada.hora) {
            Text(texto)
                .font(.kithDato(24, .medium, relativeTo: .title2))
                .foregroundStyle(Theme.noche)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        } else {
            Text("Elegid sitio y hora")
                .font(.kithDisplay(20, .bold, relativeTo: .title3))
                .foregroundStyle(Theme.noche)
        }
    }

    @ViewBuilder
    private var acciones: some View {
        switch quedada.estado {
        case .eligiendo:
            Button("Elegir sitio y hora", action: onAbrir)
                .buttonStyle(.kithPrimarySobreClaro)
        case .propuesta where quedada.propuestaPorMi == true || quedada.yoAcepto == true:
            Text("Esperando a que confirme")
                .font(.kith(.headline))
                .foregroundStyle(Theme.pizarra)
                .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                .background(Theme.hielo, in: .capsule)
        case .propuesta where quedada.propuestaPorKith:
            Button("Ver la propuesta", action: onAbrir)
                .buttonStyle(.kithPrimarySobreClaro)
        case .propuesta:
            Button("Te proponen sitio y hora: revisar", action: onAbrir)
                .buttonStyle(.kithPrimarySobreClaro)
        case .confirmada where Formato.esHoy(quedada.hora) || quedada.yoLlegado:
            VStack(spacing: 10) {
                Button(action: onLlegado ?? onAbrir) {
                    if ocupado { ProgressView().tint(.white) } else { Label("He llegado", systemImage: "mappin.and.ellipse") }
                }
                .buttonStyle(.kithPrimarySobreClaro)
                .disabled(ocupado)
                // Hoy también, mientras no haya pasado la hora (decisión de Ángel: que el jurado lo vea).
                if !quedada.yoLlegado && Formato.aunNoHaPasado(quedada.hora) { botonCalendario(principal: false) }
                comoLlegar
            }
        case .confirmada:
            VStack(spacing: 10) {
                botonCalendario(principal: true)
                comoLlegar
            }
        case .llegado:
            Button("Buscar", systemImage: "location.north.line", action: onLlegado ?? onAbrir)
                .buttonStyle(.kithPrimarySobreClaro)
        case .conectados, .cancelada:
            EmptyView()
        }
    }

    @ViewBuilder
    private func botonCalendario(principal: Bool) -> some View {
        if enCalendario {
            Text("En tu calendario")
                .font(.kith(.headline))
                .foregroundStyle(Theme.azul700)
                .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                .background(Theme.hielo, in: .capsule)
        } else if principal {
            Button { calendario = true } label: {
                Label("Añadir al Calendario", systemImage: "calendar.badge.plus").lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(.kithPrimarySobreClaro)
        } else {
            Button { calendario = true } label: {
                Label("Añadir al Calendario", systemImage: "calendar.badge.plus").lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(.kithSecundarioClaro)
        }
    }

    @ViewBuilder
    private var comoLlegar: some View {
        if let local = quedada.local {
            Button { AccionesQuedada.comoLlegar(local) } label: {
                Label("Cómo llegar", systemImage: "figure.walk").lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(.kithSecundarioClaro)
        }
    }
}

// MARK: - Fila compacta

struct QuedadaFila: View {
    let quedada: Quedada

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let local = quedada.local {
                    MapaLocal(local: local, distancia: 900, conNombre: false)
                } else {
                    Theme.hielo.overlay { PosoView(size: 40) }
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(.rect(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(quedada.otro.rol).font(.kith(.headline)).lineLimit(1).minimumScaleFactor(0.8)
                Text(detalle).font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                PasosQuedada(actual: PasoQuedada(quedada), compacta: true)
                    .frame(maxWidth: 140)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.kith(.footnote, .semibold)).foregroundStyle(Theme.textSecondary)
        }
        .padding(12)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private var detalle: String {
        switch quedada.estado {
        case .eligiendo: "Elegid sitio y hora"
        case .propuesta where quedada.propuestaPorKith:
            quedada.yoAcepto == true ? "Has aceptado · falta la otra persona"
                : "Kith os propone " + ([Formato.diaYHora(quedada.hora), quedada.local.map { "en \($0.nombre)" }].compactMap { $0 }.joined(separator: " "))
        case .propuesta: quedada.propuestaPorMi == true ? "Esperando a que confirme" : "Te ha propuesto sitio y hora"
        case .confirmada, .llegado:
            [quedada.local?.nombre, Formato.cuando(quedada.hora)].compactMap { $0 }.joined(separator: " · ")
        case .conectados: "Ya sois kith"
        case .cancelada: "Cancelada"
        }
    }
}

/// Encuentro ya hecho: aquí sí hay nombre y foto, porque ya hubo tap.
struct QuedadaAnterior: View {
    let conexion: Conexion

    var body: some View {
        HStack(spacing: 12) {
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(conexion.otra.nombre).font(.kith(.headline)).lineLimit(1)
                Text([conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                Label("\(conexion.donde) · \(Formato.dia(conexion.cuando))", systemImage: "cup.and.saucer")
                    .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "person.2.fill").font(.kith(.footnote)).foregroundStyle(Theme.accent)
        }
        .padding(12)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .accessibilityElement(children: .combine)
    }
}
