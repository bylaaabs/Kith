import SwiftUI

/// Un evento que aún no ha empezado: hasta 4 personas a ciegas con las que conectar antes de llegar.
/// Durante el evento se conecta agitando (EventView); aquí solo se pide "Quiero conocerle".
struct EventoPrevioView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let evento: Evento

    @State private var posibles: [Propuesta] = []
    @State private var cargado = false
    @State private var empezado = false
    @State private var respondiendo: String?
    @State private var enviados = 0
    @State private var quedadas: [String: Quedada] = [:]
    @State private var verEnCurso: Evento?

    private var yaEmpezo: Bool { empezado || evento.enCurso || (evento.fechaEmpieza.map { $0 <= .now } ?? false) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                cabecera
                if yaEmpezo {
                    ayaEmpezo
                } else if !cargado {
                    ProgressView().tint(.white).frame(maxWidth: .infinity).padding(.top, 40)
                } else if posibles.isEmpty {
                    vacio
                } else {
                    titulo
                    ForEach(Array(posibles.enumerated()), id: \.element.id) { i, p in
                        cartaPosible(p).entradaKith(Double(i) * 0.06)
                    }
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(Theme.textPrimary)
        .kithFondo(.faro)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $verEnCurso) { EventView(evento: $0) }
        .sensoryFeedback(Haptics.confirmar, trigger: enviados)
        .task { await cargar() }
        .task(id: pendientes) { await esperarMatches() }
    }

    // MARK: - Piezas

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(evento.nombre)
                .font(.kithDisplay(30, .heavy, relativeTo: .largeTitle))
                .accessibilityAddTraits(.isHeader)
            Text([Formato.diaYHora(evento.empieza), evento.lugar].compactMap { $0 }.joined(separator: " · "))
                .font(.kithTexto(16, .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
            if !yaEmpezo, let falta = Formato.cuentaAtras(evento.empieza) {
                Text("Empieza \(falta)")
                    .font(.kithDato(14, .semibold))
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.white, in: .capsule)
                    .padding(.top, 4)
            }
        }
    }

    private var titulo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(posibles.count == 4 ? "Tus 4 para este evento" : posibles.count == 1 ? "Tu 1 para este evento" : "Tus \(posibles.count) para este evento")
                .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                .accessibilityAddTraits(.isHeader)
            Text("Solo antes de que empiece. Durante el evento, se conecta agitando el móvil.")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Color.white.opacity(0.88))
        }
    }

    private var vacio: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Aún no hay nadie que encaje contigo. Te avisamos si llega alguien.")
                .font(.kithTexto(17, .semibold))
            Text("Durante el evento, se conecta agitando el móvil.")
                .font(.kithTexto(15, .semibold))
                .foregroundStyle(Color.white.opacity(0.88))
        }
        .padding(.top, 12)
    }

    private var ayaEmpezo: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ya ha empezado")
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
            Text("Cuando veas a alguien, agitad a la vez.")
                .font(.kithTexto(17, .semibold))
            Button("Ir al evento") { verEnCurso = evento }
                .buttonStyle(BotonBlancoKith())
        }
        .padding(.top, 12)
    }

    private func cartaPosible(_ p: Propuesta) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                BlindAvatar()
                VStack(alignment: .leading, spacing: 2) {
                    Text(p.otro.rol).font(.kithTexto(17, .bold)).multilineTextAlignment(.leading)
                    if !p.otro.nivel.isEmpty {
                        Text(p.otro.nivel).font(.kithTexto(14, .semibold)).foregroundStyle(Color.white.opacity(0.85))
                    }
                }
                Spacer(minLength: 0)
            }
            Text(p.porqueParaTi)
                .font(.kithTexto(16, .semibold))
                .fixedSize(horizontal: false, vertical: true)
            accion(p)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func accion(_ p: Propuesta) -> some View {
        switch p.estado {
        case .match:
            Label("Quedáis en \(evento.lugar) a las \(horaQuedada(p))", systemImage: "cup.and.saucer.fill")
                .font(.kithTexto(16, .bold))
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .background(Color.white.opacity(0.18), in: .rect(cornerRadius: 14))
        case .aceptada:
            VStack(alignment: .leading, spacing: 6) {
                Label("Pedido enviado", systemImage: "checkmark.circle.fill").font(.kithTexto(16, .bold))
                Text("Si también quiere, os vemos en el evento.")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
            }
        case .pendiente:
            Button {
                Task { await solicitar(p) }
            } label: {
                if respondiendo == p.id { ProgressView().tint(Theme.noche) } else { Text("Quiero conocerle") }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(respondiendo != nil)
            .accessibilityIdentifier("quiero-conocerle")
        case .pasada, .caducada:
            EmptyView()
        }
    }

    private func horaQuedada(_ p: Propuesta) -> String {
        if let q = p.quedadaId.flatMap({ quedadas[$0] }), let d = Formato.fecha(q.hora) {
            return d.formatted(.dateTime.hour().minute().locale(Locale(identifier: "es_ES")))
        }
        return evento.horaQuedada?.formatted(.dateTime.hour().minute().locale(Locale(identifier: "es_ES"))) ?? "la hora del evento"
    }

    // MARK: - Carga y acciones

    /// Ids de las que esperan el sí de la otra persona: cambia cuando alguna pasa a aceptada o a match.
    private var pendientes: [String] { posibles.filter { $0.estado == .aceptada }.map(\.id) }

    private func cargar() async {
        #if DEBUG
        if DebugNav.abrir?.hasPrefix("eventos") == true {
            posibles = EventosEjemplo.posibles(vacio: DebugNav.abrir == "eventos-previo-vacio").posibles
            cargado = true
            return
        }
        #endif
        if let r = await app.intentar(silencioso: true, { try await $0.posibles(evento: evento.id) }) {
            if r.estado == "en_curso" { empezado = true }
            posibles = r.posibles
        }
        cargado = true
    }

    private func solicitar(_ p: Propuesta) async {
        guard respondiendo == nil else { return }
        respondiendo = p.id
        defer { respondiendo = nil }
        guard let nueva = await app.intentar({ try await $0.responder(propuesta: p.id, acepta: true) }) else {
            // 409: el evento empezó mientras mirabas. El servidor ya dijo por qué (aviso); la pantalla pasa a "en curso".
            if app.ultimoError?.localizedCaseInsensitiveContains("ya ha empezado") == true {
                withAnimation(.smooth) { empezado = true }
            }
            return
        }
        enviados += 1
        withAnimation(.smooth) {
            if let i = posibles.firstIndex(where: { $0.id == p.id }) { posibles[i] = nueva }
        }
    }

    /// Mientras alguna espera, mira si ya hay quedada de ese par (hay match si la otra persona también dijo sí).
    private func esperarMatches() async {
        guard !pendientes.isEmpty else { return }
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(3000))
            if Task.isCancelled { return }
            guard let qs = await app.intentar(reintentos: 0, silencioso: true, { try await $0.quedadas() }) else { continue }
            var cambio = false
            for i in posibles.indices where posibles[i].estado == .aceptada {
                if let q = qs.first(where: { $0.propuestaId == posibles[i].id }) {
                    posibles[i].estado = .match
                    posibles[i].quedadaId = q.id
                    quedadas[q.id] = q
                    cambio = true
                }
            }
            if cambio { enviados += 1 }
            if pendientes.isEmpty { return }
        }
    }
}
