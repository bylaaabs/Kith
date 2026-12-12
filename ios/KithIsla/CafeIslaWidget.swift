import ActivityKit
import SwiftUI
import WidgetKit

/// "Tu café" en la Dynamic Island y en la pantalla de bloqueo. Blanco sobre azul Kith, siempre.
/// Solo el sitio, la hora y la fase: nunca quién es la otra persona.
struct CafeIslaWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CafeAtributos.self) { contexto in
            CafeBloqueo(atributos: contexto.attributes, estado: contexto.state)
                .activityBackgroundTint(Color("AzulKith"))
                .activitySystemActionForegroundColor(.white)
                .widgetURL(Isla.url(contexto.attributes.quedadaId))
        } dynamicIsland: { contexto in
            let a = contexto.attributes
            let e = contexto.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(a.local)
                            .font(Isla.fuente(17, relativeTo: .headline))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        if let barrio = a.barrio {
                            Text(barrio)
                                .font(Isla.fuente(13, peso: "Allo-Medium", relativeTo: .caption))
                                .opacity(0.8)
                                .lineLimit(1)
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    IslaDerecha(hora: a.hora, estado: e, ampliada: true)
                        .font(Isla.fuente(17, relativeTo: .headline))
                        .foregroundStyle(.white)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Isla.frase(e.fase, hora: a.hora))
                            .font(Isla.fuente(15, peso: "Allo-Medium", relativeTo: .subheadline))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if e.fase != .juntos, e.fase != .cancelada {
                            HStack(spacing: 8) {
                                Link(destination: Isla.url(a.quedadaId, "ruta")) { CapsulaBlanca(texto: "Ver ruta", icono: "figure.walk") }
                                if [.yaEstaAlli, .estoyAqui, .losDos].contains(e.fase) {
                                    Link(destination: Isla.url(a.quedadaId, "buscar")) { CapsulaBlanca(texto: "Buscarle", icono: "location.north.fill") }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                MarcaGota(alto: 16)
            } compactTrailing: {
                IslaDerecha(hora: a.hora, estado: e, ampliada: false)
                    .font(Isla.fuente(14, relativeTo: .caption))
                    .foregroundStyle(.white)
            } minimal: {
                MarcaGota(alto: 14)
            }
            .keylineTint(.white)
            .widgetURL(Isla.url(a.quedadaId))
        }
    }
}

// MARK: - Pantalla de bloqueo

private struct CafeBloqueo: View {
    let atributos: CafeAtributos
    let estado: CafeAtributos.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                MarcaGota(alto: 22)
                Text("\(atributos.aCiegas ? "Café a ciegas" : "Tu café") · \(atributos.local)")
                    .font(Isla.fuente(15, peso: "Allo-Medium", relativeTo: .subheadline))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }
            lineaGrande
                .font(Isla.fuente(28, relativeTo: .title))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            HStack(alignment: .center) {
                PuntosProgreso(paso: Isla.paso(estado))
                Spacer(minLength: 8)
                if let distancia = Isla.distancia(estado) {
                    Text(distancia)
                        .font(Isla.fuente(15, peso: "Allo-Medium", relativeTo: .subheadline))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }
        }
        .foregroundStyle(.white)
        .padding(16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Isla.etiqueta(atributos, estado))
    }

    /// Antes de la última hora, la hora; en la última hora, la cuenta atrás; pasada la hora, la fase.
    /// Si alguien ya ha llegado antes de la hora, manda la fase y la hora va debajo, pequeña.
    @ViewBuilder private var lineaGrande: some View {
        let ahora = Date.now
        let hora = atributos.hora
        let falta = hora.timeIntervalSince(ahora)
        let final = estado.fase == .juntos || estado.fase == .cancelada
        if final || falta <= 0 {
            Text(Isla.frase(estado.fase, hora: hora))
        } else if estado.fase != .hoy {
            VStack(alignment: .leading, spacing: 2) {
                Text(Isla.frase(estado.fase, hora: hora))
                Group {
                    if falta <= 60 * 60 {
                        Text(timerInterval: ahora...hora, countsDown: true)
                    } else {
                        Text("A las \(Isla.horaCorta(hora))")
                    }
                }
                .font(Isla.fuente(15, peso: "Allo-Medium", relativeTo: .subheadline))
                .monospacedDigit()
                .opacity(0.85)
            }
        } else if falta <= 60 * 60 {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("Faltan")
                Text(timerInterval: ahora...hora, countsDown: true)
                    .monospacedDigit()
            }
        } else {
            Text("Hoy a las \(Isla.horaCorta(hora))")
        }
    }
}

/// Hoy · en camino · allí · juntos. Lleno lo hecho, solo borde lo pendiente.
private struct PuntosProgreso: View {
    let paso: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .fill(i < paso ? Color.white : Color.clear)
                    .overlay { Circle().strokeBorder(Color.white, lineWidth: 1.5) }
                    .frame(width: 9, height: 9)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Isla

/// Lo de la derecha, por prioridad: los dos allí, distancia, cuenta atrás en la última hora, la hora.
private struct IslaDerecha: View {
    let hora: Date
    let estado: CafeAtributos.ContentState
    let ampliada: Bool

    var body: some View {
        let ahora = Date.now
        let falta = hora.timeIntervalSince(ahora)
        Group {
            if estado.fase == .losDos {
                Image(systemName: "checkmark.circle.fill")
                    .accessibilityLabel("Los dos habéis llegado")
            } else if estado.fase == .juntos {
                Image(systemName: "cup.and.saucer.fill")
                    .accessibilityLabel("Juntos")
            } else if ampliada, let minutos = estado.minutosAndando {
                Text("\(minutos) min")
                    .monospacedDigit()
                    .contentTransition(.numericText())
            } else if !ampliada, let metros = estado.metros {
                Text("\(metros) m")
                    .monospacedDigit()
                    .contentTransition(.numericText())
            } else if falta > 0, falta <= 60 * 60 {
                Text(timerInterval: ahora...hora, countsDown: true)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: ampliada ? 64 : 44)
            } else {
                Text(hora, style: .time)
                    .monospacedDigit()
            }
        }
    }
}

/// El botón blanco de Kith sobre azul (el aspecto de BotonBlancoKith): cápsula blanca, texto noche.
private struct CapsulaBlanca: View {
    let texto: String
    let icono: String

    var body: some View {
        Label(texto, systemImage: icono)
            .font(Isla.fuente(14, relativeTo: .subheadline))
            .foregroundStyle(Color("NocheKith"))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white, in: Capsule())
    }
}

/// La gota de Kith en una sola tinta blanca. KithArtwork dibuja la gota en su sitio dentro del logotipo,
/// así que se encuadra para que la gota llene el alto pedido.
private struct MarcaGota: View {
    let alto: CGFloat

    var body: some View {
        // Caja de la gota dentro del lienzo del logotipo (976 × 383, centro 556 × 345,5).
        let k = alto / 361.5
        KithArtwork(mark: .drop)
            .fill(Color.white)
            .frame(width: 976 * k, height: 383 * k)
            .offset(x: (556 - 446.75) * k, y: (345.5 - 344.4) * k)
            .frame(width: 146.3 * k, height: alto)
            .accessibilityLabel("Kith")
    }
}

// MARK: - Textos y utilidades

enum Isla {
    static func fuente(_ tamano: CGFloat, peso: String = "Allo-Bold", relativeTo estilo: Font.TextStyle) -> Font {
        Font.custom(peso, size: tamano, relativeTo: estilo)
    }

    static func url(_ id: String, _ destino: String? = nil) -> URL {
        let ruta = destino.map { "kith://quedada/\(id)/\($0)" } ?? "kith://quedada/\(id)"
        return URL(string: ruta) ?? URL(string: "kith://")!
    }

    static func horaCorta(_ hora: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.dateFormat = "HH:mm"
        return f.string(from: hora)
    }

    static func frase(_ fase: CafeAtributos.ContentState.Fase, hora: Date) -> String {
        switch fase {
        case .hoy: "Hoy, café a las \(horaCorta(hora))"
        case .estoyAqui: "Estás en el sitio. Tómate tu tiempo"
        case .yaEstaAlli: "Ya está allí. Tómate tu tiempo"
        case .losDos: "Los dos habéis llegado. Abre Kith para encontraros"
        case .juntos: "Disfrutad del café"
        case .cancelada: "Lo dejamos para otra"
        }
    }

    /// Puntos llenos: 1 hoy, 2 en camino (hay ruta), 3 alguien allí, 4 juntos.
    static func paso(_ e: CafeAtributos.ContentState) -> Int {
        switch e.fase {
        case .cancelada: 0
        case .hoy: e.metros == nil ? 1 : 2
        case .estoyAqui, .yaEstaAlli, .losDos: 3
        case .juntos: 4
        }
    }

    static func distancia(_ e: CafeAtributos.ContentState) -> String? {
        guard let metros = e.metros else { return nil }
        let m = metros >= 1000 ? "\((Double(metros) / 1000).formatted(.number.precision(.fractionLength(1)))) km" : "\(metros) m"
        return [m, e.minutosAndando.map { "\($0) min" }].compactMap { $0 }.joined(separator: " · ")
    }

    static func etiqueta(_ a: CafeAtributos, _ e: CafeAtributos.ContentState) -> String {
        let que = a.aCiegas ? "Tu café a ciegas" : "Tu café"
        let base = "\(que) en \(a.local) a las \(horaCorta(a.hora))"
        let fase: String? = switch e.fase {
        case .hoy: nil
        case .estoyAqui: "estás en el sitio"
        case .yaEstaAlli: "ya está allí"
        case .losDos: "los dos habéis llegado"
        case .juntos: "disfrutad del café"
        case .cancelada: "lo dejamos para otra"
        }
        let partes = [base, fase, distancia(e)].compactMap { $0 }
        return partes.joined(separator: ", ")
    }
}

// MARK: - Previews

private extension CafeAtributos {
    static var ejemplo: CafeAtributos {
        CafeAtributos(quedadaId: "Q1", local: "Pez Tortilla", barrio: "Malasaña", hora: .now.addingTimeInterval(25 * 60), aCiegas: true)
    }
}

#Preview("Isla ampliada", as: .dynamicIsland(.expanded), using: CafeAtributos.ejemplo) {
    CafeIslaWidget()
} contentStates: {
    CafeAtributos.ContentState(fase: .hoy, metros: 320, minutosAndando: 4)
    CafeAtributos.ContentState(fase: .losDos)
}

#Preview("Pantalla de bloqueo", as: .content, using: CafeAtributos.ejemplo) {
    CafeIslaWidget()
} contentStates: {
    CafeAtributos.ContentState(fase: .hoy, metros: 320, minutosAndando: 4)
    CafeAtributos.ContentState(fase: .yaEstaAlli)
}
