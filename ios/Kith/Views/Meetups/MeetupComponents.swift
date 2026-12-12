import EventKit
import EventKitUI
import MapKit
import SwiftUI

// MARK: - Pasos de una quedada

/// Match → Sitio y hora → Confirmada → He llegado → Conectados.
enum PasoQuedada: Int, CaseIterable {
    case match, sitio, confirmada, llegado, conectados

    var titulo: String {
        switch self {
        case .match: "Match"
        case .sitio: "Sitio y hora"
        case .confirmada: "Confirmada"
        case .llegado: "He llegado"
        case .conectados: "Conectados"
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
                            .font(.kith(.caption2).weight(paso == actual ? .bold : .medium))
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

/// Mapa nativo, quieto, con el pin del local. La app va en oscuro, así que el mapa también.
struct MapaLocal: View {
    let local: Local
    var distancia: Double = 700
    var conNombre = true

    var body: some View {
        let centro = CLLocationCoordinate2D(latitude: local.lat, longitude: local.lon)
        Map(initialPosition: .camera(MapCamera(centerCoordinate: centro, distance: distancia)), interactionModes: []) {
            Marker(conNombre ? local.nombre : "", systemImage: "cup.and.saucer.fill", coordinate: centro)
                .tint(Theme.accent)
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
        .environment(\.colorScheme, .dark)
        .allowsHitTesting(false)
        .accessibilityLabel("Mapa de \(local.nombre), \(local.barrio)")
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
        e.title = "Café a ciegas · Kith"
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

/// La próxima quedada como una entrada: mapa, cuándo, con quién (a ciegas), pasos y una acción.
struct QuedadaHero: View {
    let quedada: Quedada
    var mostrarPregunta = false
    let onAbrir: () -> Void
    var onLlegado: (() -> Void)?
    var ocupado = false

    @State private var calendario = false
    @State private var enCalendario = false

    private var paso: PasoQuedada { PasoQuedada(quedada) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            cabecera
            VStack(alignment: .leading, spacing: 16) {
                cuando
                otro
                if mostrarPregunta {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Para romper el hielo").font(.kith(.caption).weight(.semibold)).textCase(.uppercase).foregroundStyle(Theme.textSecondary)
                        Text("«\(quedada.pregunta)»").font(.kith(.callout))
                    }
                }
                PasosQuedada(actual: paso)
                    .padding(.vertical, 2)
                acciones
            }
            .padding(18)
        }
        .background(Theme.surface, in: .rect(cornerRadius: 28))
        .clipShape(.rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Theme.line))
        .onAppear { enCalendario = AccionesQuedada.enCalendario(quedada) }
        .sheet(isPresented: $calendario) {
            EditorEventoCalendario(quedada: quedada) { guardado in
                if guardado {
                    AccionesQuedada.marcarEnCalendario(quedada)
                    enCalendario = true
                }
                calendario = false
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var cabecera: some View {
        if let local = quedada.local {
            MapaLocal(local: local)
                .frame(height: 140)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(local.nombre).font(.kith(.title3).weight(.bold)).lineLimit(1).minimumScaleFactor(0.8)
                    Label(local.barrio, systemImage: "mappin").font(.kith(.subheadline)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                }
                Spacer(minLength: 4)
                if local.patrocinado { SponsoredTag() }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
        } else {
            BlindArt(semilla: quedada.id)
                .frame(height: 120)
                .overlay {
                    Label("Aún sin sitio", systemImage: "mappin.slash")
                        .font(.kith(.subheadline).weight(.semibold))
                        .padding(.horizontal, 14).frame(minHeight: 36)
                        .background(.ultraThinMaterial, in: .capsule)
                }
                .clipped()
        }
    }

    @ViewBuilder
    private var cuando: some View {
        if let texto = Formato.cuando(quedada.hora) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(texto)
                    .font(.kith(.title))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let falta = Formato.cuentaAtras(quedada.hora), quedada.estado != .conectados {
                    Text(falta)
                        .font(.kith(.subheadline).weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Theme.accent.opacity(0.14), in: .capsule)
                        .fixedSize()
                }
            }
        } else {
            Text("Elegid sitio y hora")
                .font(.kith(.title2))
        }
    }

    private var otro: some View {
        HStack(spacing: 12) {
            BlindArt(semilla: quedada.propuestaId)
                .frame(width: 44, height: 44)
                .clipShape(.circle)
                .overlay {
                    Image(systemName: "eye.slash").font(.kith(.caption).weight(.semibold)).foregroundStyle(.white.opacity(0.9))
                }
            VStack(alignment: .leading, spacing: 1) {
                Text(quedada.otro.rol).font(.kith(.headline)).lineLimit(1).minimumScaleFactor(0.8)
                Text("A ciegas hasta que juntéis los iPhone")
                    .font(.kith(.footnote)).foregroundStyle(Theme.textSecondary).lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var acciones: some View {
        switch quedada.estado {
        case .eligiendo:
            Button("Elegir sitio y hora", systemImage: "mappin.and.ellipse", action: onAbrir)
                .buttonStyle(.kithPrimary)
        case .propuesta where quedada.propuestaPorMi == true || quedada.yoAcepto == true:
            Label("Esperando a que confirme", systemImage: "hourglass")
                .font(.kith(.headline))
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                .background(Theme.surface2, in: .capsule)
        case .propuesta where quedada.propuestaPorKith:
            Button("Kith os propone sitio y hora", systemImage: "sparkles", action: onAbrir)
                .buttonStyle(.kithPrimary)
        case .propuesta:
            Button("Te propone sitio y hora: revisar", systemImage: "hand.point.right", action: onAbrir)
                .buttonStyle(.kithPrimary)
        case .confirmada where Formato.esHoy(quedada.hora) || quedada.yoLlegado:
            VStack(spacing: 10) {
                Button(action: onLlegado ?? onAbrir) {
                    if ocupado { ProgressView().tint(Theme.onAccent) } else { Label("He llegado", systemImage: "mappin.and.ellipse") }
                }
                .buttonStyle(.kithPrimary)
                .disabled(ocupado)
                comoLlegar
            }
        case .confirmada:
            VStack(spacing: 10) {
                if enCalendario {
                    Label("En tu calendario", systemImage: "checkmark.circle.fill")
                        .font(.kith(.headline))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                        .background(Theme.accent.opacity(0.14), in: .capsule)
                } else {
                    Button { calendario = true } label: {
                        Label("Añadir al Calendario", systemImage: "calendar.badge.plus").lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .buttonStyle(.kithPrimary)
                }
                comoLlegar
            }
        case .llegado:
            Button("Buscar", systemImage: "location.north.line", action: onLlegado ?? onAbrir)
                .buttonStyle(.kithPrimary)
        case .conectados, .cancelada:
            EmptyView()
        }
    }

    @ViewBuilder
    private var comoLlegar: some View {
        if let local = quedada.local {
            Button { AccionesQuedada.comoLlegar(local) } label: {
                Label("Cómo llegar", systemImage: "figure.walk").lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(.kithSecondary)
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
                    BlindArt(semilla: quedada.id)
                        .overlay { Image(systemName: "mappin.slash").font(.kith(.subheadline).weight(.semibold)) }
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
            Image(systemName: "chevron.right").font(.kith(.footnote).weight(.semibold)).foregroundStyle(Theme.textSecondary)
        }
        .padding(12)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).strokeBorder(Theme.line))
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
        case .conectados: "Ya os conocéis"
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
