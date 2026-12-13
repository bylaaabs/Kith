import SwiftUI

/// Evento que hay que abrir en la pestaña Eventos (desde la hoja de agitar: "Ver el evento").
@Observable @MainActor
final class EventosNav {
    static let shared = EventosNav()
    var abrir: Evento?
    /// Agitado que abrió el evento (desde cualquier pestaña): la pantalla del evento lo usa al llegar.
    private var agitado: (evento: String, instante: Date)?

    /// Abre la pantalla del evento («Agita para descubrir») y le pasa el agitado que la abrió.
    func abrirAgitando(_ e: Evento, en instante: Date) {
        agitado = (e.id, instante)
        abrir = e
    }

    /// El agitado pendiente para ese evento, una sola vez y solo si es reciente: el servidor empareja
    /// agitados con ±3 s de diferencia, así que uno viejo se cambia por ahora.
    func tomarAgitado(evento id: String, ahora: Date = .now) -> Date? {
        guard let a = agitado, a.evento == id else { return nil }
        agitado = nil
        return ahora.timeIntervalSince(a.instante) < 2 ? a.instante : ahora
    }
}

/// Pestaña Eventos: el de ahora arriba (con check-in y quién hay dentro, en EventView) y los próximos
/// (con las personas para conocer antes, en EventoPrevioView). Sobre el azul de Kith, en blanco.
struct EventosView: View {
    @Environment(AppModel.self) private var app
    @State private var eventos: [Evento] = []
    @State private var cargado = false
    @State private var abierto: Evento?
    private let nav = EventosNav.shared

    private var ahora: [Evento] { eventos.filter(\.enCurso) }
    private var proximos: [Evento] {
        eventos.filter(\.esProximo).sorted { ($0.fechaEmpieza ?? .distantFuture) < ($1.fechaEmpieza ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Eventos")
                            .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                            .accessibilityAddTraits(.isHeader)
                        Text("Agita el móvil a la vez que alguien cerca para conectar, aquí o en cualquier sitio.")
                            .font(.kithTexto(16, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAction(named: "Agitar para conectar") { AgitarGlobal.shared.agitado(forzado: true) }
                    contenido
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 32)
                .animation(.smooth, value: eventos.map(\.id))
            }
            .scrollContentBackground(.hidden)
            .tint(.white)
            .kithFondo(.faro)
            .barraKith()
            .navigationDestination(item: $abierto) { e in
                if e.esProximo { EventoPrevioView(evento: e) } else { EventView(evento: e) }
            }
            .refreshable { await cargar() }
            .task(id: app.recargas) {
                await cargar()
                #if DEBUG
                // `-kithVerEvento 1`: toca «Ver quién hay» sola, para grabar la transición a la sala.
                if UserDefaults.standard.string(forKey: "kithVerEvento") == "1", abierto == nil, let e = ahora.first {
                    try? await Task.sleep(for: .seconds(1.5))
                    abierto = e
                }
                #endif
            }
            .onChange(of: nav.abrir, initial: true) { _, e in
                guard let e else { return }
                nav.abrir = nil
                abierto = e
            }
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if !cargado {
            ProgressView().tint(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
                .accessibilityLabel("Cargando eventos")
        } else if eventos.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("No hay eventos a la vista")
                    .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                Text("Cuando tu comunidad monte uno, aparecerá aquí con la gente que va.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        } else {
            ForEach(ahora) { e in
                EventoEnCursoCard(evento: e) { abierto = e }
            }
            if !proximos.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Próximos")
                        .font(.kithTexto(15, .bold))
                        .foregroundStyle(Theme.blancoSuave)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(proximos.enumerated()), id: \.element.id) { i, e in
                        Button { abierto = e } label: { FilaEventoLista(evento: e) }
                            .buttonStyle(.softPlain)
                            .entradaKith(Double(i) * 0.06)
                            .accessibilityHint("Abre el evento y a quién conocer antes")
                    }
                }
            }
        }
    }

    private func cargar() async {
        #if DEBUG
        if DebugNav.abrir?.hasPrefix("eventos") == true {
            eventos = EventosEjemplo.lista(DebugNav.abrir ?? "")
            cargado = true
            return
        }
        #endif
        if let lista = await app.intentar(reintentos: 0, silencioso: true, { try await $0.eventos() }) {
            eventos = lista.filter { !$0.esTerminado }
        }
        cargado = true
    }
}

/// Un evento próximo: nombre, cuándo y dónde, y cuánta gente va.
private struct FilaEventoLista: View {
    let evento: Evento

    var body: some View {
        HStack(spacing: 14) {
            Image("KithFaro")
                .resizable().scaledToFit()
                .frame(width: 22, height: 22)
                .frame(width: 44, height: 44)
                .kithGlass(in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(evento.nombre)
                    .font(.kithTexto(17, .bold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text([Formato.diaYHora(evento.empieza) ?? "Próximamente", evento.lugar].joined(separator: " · "))
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .lineLimit(1)
                Text("\(evento.asistentes) van")
                    .font(.kithDato(13, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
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
