import SwiftUI

/// Quedadas: la próxima como una entrada grande, el resto en filas y los encuentros ya hechos abajo.
struct MeetupsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase
    @State private var quedadas: [Quedada]?
    @State private var anteriores: [Conexion] = []
    @State private var path: [String] = []
    /// Quedada que se abre para marcar la llegada nada más abrirla.
    @State private var llegarEn: String?
    /// No llegaron las quedadas: se enseña "Reintentar" en vez de un esqueleto eterno.
    @State private var fallo = false
    @State private var aterrizo = false
    /// Quedada que se está aceptando desde la lista (sin entrar en ella).
    @State private var aceptando: String?
    /// Sube cada vez que el servidor confirma un "Aceptar" desde la lista.
    @State private var aceptados = 0
    @State private var eventos = EventosModelo()
    /// Evento abierto desde la sección Eventos (en curso: la sala; próximo: sus posibles).
    @State private var eventoAbierto: Evento?

    /// En curso, la más inmediata primero: confirmadas por hora, luego las que aún eligen sitio
    /// y al final las que pasaron sin veros (piden volver a quedar).
    private var enCurso: [Quedada] {
        (quedadas ?? [])
            .filter { [.eligiendo, .propuesta, .confirmada, .llegado].contains($0.estado) }
            .sorted { orden($0) < orden($1) }
    }

    /// El servidor puede devolver el match antes de que Hoy actualice su copia.
    private var esperandoRespuesta: [Propuesta] {
        let resueltas = Set((quedadas ?? []).map(\.propuestaId))
        return app.cafesEnEspera.filter { $0.estado == .aceptada && !resueltas.contains($0.id) }
    }

    /// Canceladas en la última semana (o con la hora aún por llegar): se dice qué pasó, no desaparecen sin más.
    private var canceladas: [Quedada] {
        let desde = Date.now.addingTimeInterval(-7 * 86_400)
        return (quedadas ?? [])
            .filter { $0.estado == .cancelada && (Formato.fecha($0.hora).map { $0 > desde } ?? false) }
            .prefix(3)
            .map { $0 }
    }

    /// Una línea de estado bajo el título: lo próximo, cuántas hay en marcha o cuántos cafés llevas.
    private var subtitulo: String? {
        guard let p = enCurso.first else { return anteriores.isEmpty ? nil : cafesHechos }
        if (p.estado == .confirmada || p.estado == .llegado) && !p.noLlegasteis {
            if Formato.esHoy(p.hora) { return "Hoy, café a las \(Formato.hora(p.hora))" }
            if let f = Formato.cuentaAtras(p.hora) { return "Tu próximo café, \(f)" }
        }
        return enCurso.count == 1 ? "1 en marcha" : "\(enCurso.count) en marcha"
    }

    /// Alguna espera a la otra persona: la lista se refresca sola mientras está a la vista.
    private var hayEspera: Bool {
        enCurso.contains { if case .esperando = $0.turno { true } else { false } }
    }

    private var cafesHechos: String {
        anteriores.count == 1 ? "1 café hecho" : "\(anteriores.count) cafés hechos"
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let ahora = eventos.enCurso {
                        EventoEnCursoCard(evento: ahora) { eventoAbierto = ahora }
                            .entradaKith()
                    }
                    cabecera
                    if !esperandoRespuesta.isEmpty {
                        solicitudes
                    }
                    if fallo && (quedadas ?? []).isEmpty {
                        FalloQuedadas { Task { await cargar() } }
                            .padding(.top, 20)
                    } else if quedadas == nil {
                        TicketFantasma().padding(.top, 8)
                    } else if enCurso.isEmpty && anteriores.isEmpty && esperandoRespuesta.isEmpty {
                        vacio
                        proximosEventos
                        filasCanceladas(desde: 0)
                    } else {
                        if let proxima = enCurso.first {
                            VStack(alignment: .leading, spacing: 10) {
                                QuedadaHero(quedada: proxima, onAbrir: { path = [proxima.id] },
                                            // «He llegado» (en el ticket o al final de la ruta) abre la quedada y marca la llegada.
                                            onLlegado: { llegarEn = proxima.id; path = [proxima.id] })
                                if proxima.sePuedeAceptar { aceptarDesdeLista(proxima) }
                            }
                            .id(proxima.id)
                            .entradaKith()
                        }
                        let resto = Array(enCurso.dropFirst())
                        if !resto.isEmpty {
                            seccion("En marcha")
                            ForEach(Array(resto.enumerated()), id: \.element.id) { i, q in
                                VStack(alignment: .leading, spacing: 8) {
                                    NavigationLink(value: q.id) { QuedadaFila(quedada: q) }
                                        .buttonStyle(.softPlain)
                                    if q.sePuedeAceptar { aceptarDesdeLista(q) }
                                }
                                .entradaKith(Double(i) * 0.06)
                            }
                        }
                        proximosEventos
                        filasCanceladas(desde: resto.count)
                        if !anteriores.isEmpty {
                            seccion("Cafés hechos · \(anteriores.count)")
                            ForEach(Array(anteriores.enumerated()), id: \.element.id) { i, c in
                                QuedadaAnterior(conexion: c)
                                    .entradaKith(Double(i + resto.count) * 0.06)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollContentBackground(.hidden)
            .foregroundStyle(Theme.textPrimary)
            .tint(.white)
            .kithFondo(.faro)
            .barraKith()
            .navigationDestination(for: String.self) { id in MeetupDetailView(quedadaId: id, llegarAlAbrir: llegarEn == id) }
            .navigationDestination(item: $eventoAbierto) { e in
                if e.esProximo { EventoPrevioView(evento: e) } else { EventView(evento: e) }
            }
            .refreshable {
                await cargar()
                if !app.esperaCargada { await recuperarSolicitudes() }
            }
            .task(id: app.recargas) { await cargar() }
            // Minutos andando de verdad: si Kith ya tiene permiso de ubicación, manda tu zona (~200 m) y recarga.
            .task { if await ZonaKith.shared.actualizar(app) { await cargar() } }
            .task(id: esperaActiva ? app.esperaCargada : nil) {
                guard esperaActiva else { return }
                await seguirSolicitudes()
            }
            .task(id: hayEspera && path.isEmpty) {
                while hayEspera, path.isEmpty, !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(2))
                    guard !Task.isCancelled, aceptando == nil else { continue }
                    await refrescar()
                }
            }
            .onChange(of: scenePhase) { _, fase in
                if fase == .active, quedadas != nil { Task { await refrescar() } }
            }
            .onAppear(perform: abrirPendiente)
            .onChange(of: app.quedadaAbierta) { abrirPendiente() }
            .onChange(of: path) { _, nuevo in if nuevo.isEmpty { llegarEn = nil; Task { await cargar() } } }
        }
    }

    @ViewBuilder
    private var proximosEventos: some View {
        if !eventos.proximos.isEmpty {
            EventosProximos(eventos: eventos.proximos) { eventoAbierto = $0 }
        }
    }

    private var esperaActiva: Bool {
        app.selectedTab == .quedadas && scenePhase == .active && path.isEmpty && eventoAbierto == nil
            && (!app.esperaCargada || !esperandoRespuesta.isEmpty)
    }

    private var solicitudes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Esperando respuesta", systemImage: "clock")
                .font(.kithTexto(15, .bold))
                .accessibilityAddTraits(.isHeader)
            ForEach(esperandoRespuesta) { propuesta in
                HStack(spacing: 14) {
                    Image(systemName: "paperplane.fill")
                        .font(.title3)
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.14), in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(propuesta.otro.rol.isEmpty ? "Café a ciegas" : propuesta.otro.rol)
                            .font(.kithTexto(18, .bold))
                        Text(propuesta.porqueParaTi)
                            .font(.kithTexto(15, .medium))
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                }
                .padding(16)
                .background(Theme.noche.opacity(0.20), in: .rect(cornerRadius: 22))
                .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(.white.opacity(0.24)) }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("cafe-espera-\(propuesta.id)")
            }
        }
        .foregroundStyle(.white)
    }

    /// Si Quedadas se abre antes que Hoy, recupera los envíos del servidor.
    /// Después solo consulta las cartas pendientes mientras esta pantalla esté visible.
    private func recuperarSolicitudes() async {
        let usuario = app.usuario?.id
        let semana = await app.intentar(reintentos: 0, silencioso: true) { try await $0.propuestas() }
        guard !Task.isCancelled, usuario == app.usuario?.id, !app.esperaCargada, let semana else { return }
        app.cafesEnEspera = semana.propuestas.filter { $0.estado == .aceptada }
    }

    private func seguirSolicitudes() async {
        let usuario = app.usuario?.id
        if !app.esperaCargada { await recuperarSolicitudes() }
        var segundos = 2
        while !Task.isCancelled, esperaActiva, !esperandoRespuesta.isEmpty {
            do { try await Task.sleep(for: .seconds(segundos)) } catch { return }
            segundos = min(12, segundos + 2)
            for id in esperandoRespuesta.map(\.id) {
                guard !Task.isCancelled, usuario == app.usuario?.id else { return }
                guard let actual = await app.intentar(reintentos: 0, silencioso: true, {
                    try await $0.propuesta(id: id)
                }), actual.estado != .aceptada else { continue }
                guard !Task.isCancelled, usuario == app.usuario?.id else { return }
                if actual.estado == .match {
                    await refrescar()
                    guard quedadas?.contains(where: { $0.propuestaId == id }) == true else { continue }
                }
                guard usuario == app.usuario?.id else { return }
                withAnimation(Movimiento.cambio) { app.cafesEnEspera.removeAll { $0.id == id } }
            }
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Quedadas")
                .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                .accessibilityAddTraits(.isHeader)
            if let subtitulo {
                Text(subtitulo)
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.textPrimary.opacity(0.88))
                    .contentTransition(.numericText())
                    .transition(.opacity)
            }
        }
        .animation(Movimiento.cambio, value: subtitulo)
    }

    private func seccion(_ titulo: String) -> some View {
        Text(titulo)
            .font(.kithTexto(15, .bold))
            .foregroundStyle(Theme.textPrimary)
            .contentTransition(.numericText())
            .padding(.top, 10)
            .accessibilityAddTraits(.isHeader)
    }

    private var vacio: some View {
        VStack(spacing: 24) {
            TazaTriste(size: 120).entradaKith(0.05)
            VStack(spacing: 8) {
                Text("Aún no hay café con nadie")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("Cuando los dos os elijáis, aparece aquí con sitio y hora.")
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(Theme.textPrimary.opacity(0.88))
                    .multilineTextAlignment(.center)
            }
            .entradaKith(0.15)
            BotonVerSobres { Haptics.confirmarAhora(); app.selectedTab = .propuestas }
                .padding(.horizontal, 24)
                .entradaKith(0.28)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 72)
        .sensoryFeedback(Haptics.golpeSuave, trigger: aterrizo) { _, ya in ya }
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            aterrizo = true
        }
    }

    @ViewBuilder
    private func filasCanceladas(desde: Int) -> some View {
        if !canceladas.isEmpty {
            seccion("Canceladas")
            ForEach(Array(canceladas.enumerated()), id: \.element.id) { i, q in
                NavigationLink(value: q.id) { QuedadaCancelada(quedada: q) }
                    .buttonStyle(.softPlain)
                    .entradaKith(Double(i + desde) * 0.06)
            }
        }
    }

    private func orden(_ q: Quedada) -> Double {
        let fecha = Formato.fecha(q.hora)?.timeIntervalSince1970 ?? .greatestFiniteMagnitude / 4
        if q.noLlegasteis { return .greatestFiniteMagnitude }
        switch q.estado {
        case .llegado: return -1
        case .confirmada: return fecha
        default: return .greatestFiniteMagnitude / 2 + (fecha == .greatestFiniteMagnitude / 4 ? 1 : 0)
        }
    }

    private func cargar() async {
        async let q = app.intentar { try await $0.quedadas() }
        async let r = app.intentar(silencioso: true) { try await $0.red() }
        async let e: Void = eventos.cargar(app)
        _ = await e
        if let q = await q {
            if quedadas == nil {
                quedadas = q
            } else {
                // Al volver del detalle, la que se confirmó sube al ticket con un reordenado suave.
                withAnimation(Movimiento.cambio) { quedadas = q }
            }
            fallo = false
            await Recordatorios.shared.sincronizar(q)
        } else if quedadas == nil {
            quedadas = []
            fallo = true
        }
        if let r = await r { anteriores = r.filter { $0.origen == .quedada } }
        #if DEBUG
        if ["quedada", "cambiar", "buscar", "juntos", "ruta"].contains(DebugNav.abrir ?? ""), path.isEmpty, let q = enCurso.first { path = [q.id] }
        #endif
    }

    /// Aceptar la propuesta sin abrir la quedada: cambia al instante y el servidor confirma detrás.
    private func aceptarDesdeLista(_ q: Quedada) -> some View {
        Button {
            Task { await aceptar(q) }
        } label: {
            if aceptando == q.id { ProgressView().tint(Theme.noche) } else {
                Text("Aceptar · \([q.local?.nombre, Formato.cuando(q.hora)].compactMap { $0 }.joined(separator: " · "))")
                    .lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 12)
            }
        }
        .buttonStyle(BotonBlancoKith())
        .sensoryFeedback(Haptics.aterriza, trigger: aceptados)
        .disabled(aceptando != nil)
        .accessibilityIdentifier("aceptar-\(q.id)")
    }

    private func aceptar(_ q: Quedada) async {
        guard aceptando == nil, let i = quedadas?.firstIndex(where: { $0.id == q.id }) else { return }
        aceptando = q.id
        defer { aceptando = nil }
        withAnimation(Movimiento.cambio) { quedadas?[i] = q.aceptando() }
        if let nueva = await app.intentar({ try await $0.confirmar(quedada: q.id) }) {
            if let j = quedadas?.firstIndex(where: { $0.id == q.id }) { withAnimation(Movimiento.cambio) { quedadas?[j] = nueva } }
            aceptados += 1
            await Recordatorios.shared.sincronizar(nueva)
        } else {
            if let j = quedadas?.firstIndex(where: { $0.id == q.id }) { withAnimation(Movimiento.cambio) { quedadas?[j] = q } }
            // Pudo cambiar a la vez (la otra persona la cambió o la hora pasó): se trae lo de verdad.
            await refrescar()
        }
    }

    /// Refresco en segundo plano: sin alertas, sin reintentos y sin esqueleto.
    private func refrescar() async {
        guard let q = await app.intentar(reintentos: 0, silencioso: true, { try await $0.quedadas() }), q != quedadas else { return }
        withAnimation(Movimiento.cambio) { quedadas = q }
        await Recordatorios.shared.sincronizar(q)
    }

    private func abrirPendiente() {
        guard let id = app.quedadaAbierta else { return }
        app.quedadaAbierta = nil
        path = [id]
    }
}
