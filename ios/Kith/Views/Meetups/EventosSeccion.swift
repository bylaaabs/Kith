import SwiftUI

/// Lo que Quedadas sabe de los eventos: el de ahora y los próximos. Un servidor viejo solo da el de ahora.
@Observable @MainActor
final class EventosModelo {
    private(set) var eventos: [Evento] = []

    /// El evento que está pasando ahora y es tuyo (sin `dentro` también cuenta: un servidor viejo no lo manda).
    var enCurso: Evento? { eventos.first { $0.enCurso && $0.dentro != false } }

    /// Próximos por fecha, y los que están en curso pero aún no has pisado.
    var proximos: [Evento] {
        eventos.filter { !$0.esTerminado && $0.id != enCurso?.id }
            .sorted { ($0.fechaEmpieza ?? .distantPast) < ($1.fechaEmpieza ?? .distantPast) }
            .prefix(4).map { $0 }
    }

    func cargar(_ app: AppModel) async {
        #if DEBUG
        if DebugNav.abrir?.hasPrefix("eventos") == true { eventos = EventosEjemplo.lista(DebugNav.abrir ?? ""); return }
        #endif
        if let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) {
            eventos = lista.filter { !$0.esTerminado }
        }
    }
}

/// «Estás en …»: el momento de estar en el evento. Va lo primero de Quedadas y brilla.
struct EventoEnCursoCard: View {
    let evento: Evento
    let onVer: () -> Void
    @State private var toques = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                LiveDot()
                Text(evento.dentro == true ? "Estás en \(evento.nombre)" : "Ahora: \(evento.nombre)")
                    .font(.kithDisplay(19, .heavy, relativeTo: .headline))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
            }
            Text("\(evento.asistentes) aquí")
                .font(.kithDato(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Color.white.opacity(0.92))
                .contentTransition(.numericText())
            Button("Ver quién hay") { toques += 1; onVer() }
                .buttonStyle(BotonBlancoKith())
                .accessibilityIdentifier("evento-ver-quien-hay")
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .brilloEvento()
        .sensoryFeedback(Haptics.confirmar, trigger: toques)
        .accessibilityElement(children: .contain)
    }
}

/// «Próximos eventos»: nombre, cuándo, dónde y cuánta gente va.
struct EventosProximos: View {
    let eventos: [Evento]
    let onAbrir: (Evento) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Próximos eventos")
                .font(.kithTexto(15, .bold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.top, 10)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(eventos.enumerated()), id: \.element.id) { i, e in
                Button { onAbrir(e) } label: { FilaEvento(evento: e) }
                    .buttonStyle(.softPlain)
                    .entradaKith(Double(i) * 0.06)
            }
        }
    }
}

private struct FilaEvento: View {
    let evento: Evento

    private var cuando: String {
        evento.esProximo ? (Formato.diaYHora(evento.empieza) ?? "Próximamente") : "En curso"
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(evento.nombre)
                    .font(.kithTexto(17, .bold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("\(cuando) · \(evento.lugar)")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Color.white.opacity(0.88))
                    .lineLimit(1)
                Text("\(evento.asistentes) van")
                    .font(.kithDato(13, .semibold))
                    .foregroundStyle(Color.white.opacity(0.88))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.kithTexto(13, .bold))
                .foregroundStyle(Color.white.opacity(0.9))
                .accessibilityHidden(true)
        }
        .foregroundStyle(.white)
        .padding(.vertical, 12)
        .contentShape(.rect)
        .overlay(alignment: .bottom) { Rectangle().fill(Color.white.opacity(0.18)).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
/// Datos de ejemplo para capturas: `-kithAbrir eventos` (en curso + próximos), `eventos-previo` y `eventos-previo-vacio`.
enum EventosEjemplo {
    static func lista(_ modo: String) -> [Evento] {
        let iso = ISO8601DateFormatter()
        let manana = Date.now.addingTimeInterval(26 * 3600)
        let jueves = Date.now.addingTimeInterval(5 * 86_400)
        var l = [
            Evento(id: "ev-proximo-1", nombre: "Claude Community Madrid", lugar: "Campus Madrid", asistentes: 38,
                   empieza: iso.string(from: manana), termina: iso.string(from: manana.addingTimeInterval(7200)), estado: "proximo"),
            Evento(id: "ev-proximo-2", nombre: "Founders & café", lugar: "La Latina", asistentes: 14,
                   empieza: iso.string(from: jueves), termina: iso.string(from: jueves.addingTimeInterval(5400)), estado: "proximo"),
        ]
        if modo == "eventos" {
            l.insert(Evento(id: "ev-ahora", nombre: "Hackathon Claude × Nova", lugar: "Builderbase", asistentes: 112, dentro: true,
                            empieza: iso.string(from: .now.addingTimeInterval(-3600)), termina: iso.string(from: .now.addingTimeInterval(7200)),
                            estado: "en_curso"), at: 0)
        }
        return l
    }

    static func posibles(vacio: Bool) -> PosiblesEvento {
        func p(_ id: String, _ rol: String, _ nivel: String, _ porque: String) -> Propuesta {
            Propuesta(id: id, otro: Ficha(rol: rol, nivel: nivel, ciudad: "Madrid", sector: "Producto", distanciaKm: nil),
                      porqueParaTi: porque, porqueParaElOtro: porque, pregunta: "", citas: [], estado: .pendiente, quedadaId: nil, semana: "2026-W51")
        }
        return PosiblesEvento(estado: "proximo", empieza: lista("")[0].empieza, posibles: vacio ? [] : [
            p("pe1", "Responsable de producto", "Senior", "Lleva dos años montando agentes de ventas, justo lo que tú quieres lanzar."),
            p("pe2", "Fundadora de una startup de datos", "Fundadora", "Busca a alguien que sepa de crecimiento y tú ofreces eso."),
            p("pe3", "Ingeniero de IA", "Medio", "Quiere dar el salto a producto y tú vienes de ahí."),
            p("pe4", "Diseñadora de producto", "Senior", "Os une el mismo reto: que una IA no parezca una IA."),
        ])
    }
}
#endif
