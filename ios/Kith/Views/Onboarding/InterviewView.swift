import SwiftUI

/// 02 Entrevista con el agente, en forma de chat: cada respuesta se escribe o se dicta.
/// Al terminar, el último turno pregunta la disponibilidad con chips (contrato v1.2).
struct InterviewView: View {
    @Environment(AppModel.self) private var app
    @State private var voice = Voice()
    @State private var historial: [TurnoEntrevista] = []
    /// Índices del historial que se dictaron (se marcan con un micro bajo la burbuja).
    @State private var dictados: Set<Int> = []
    @State private var typed = ""
    @State private var thinking = false
    @State private var terminado = false
    @State private var micAllowed = true
    @State private var vozActiva = true
    /// Por defecto se responde con la voz (sale más genuino); escribir es la alternativa.
    @State private var modoTexto = false
    @State private var franjas: Set<String> = []
    @State private var guardando = false
    @FocusState private var typing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            cabecera
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        if let u = app.usuario { PerfilImportado(usuario: u).padding(.bottom, 20) }
                        ForEach(Array(historial.enumerated()), id: \.offset) { i, turno in
                            let anterior = i > 0 ? historial[i - 1].quien : nil
                            let siguiente = i + 1 < historial.count ? historial[i + 1].quien : nil
                            Burbuja(turno: turno, dictado: dictados.contains(i), conAvatar: siguiente != turno.quien)
                                .padding(.top, anterior == nil ? 0 : (anterior == turno.quien ? 3 : 14))
                                .id(i)
                                .transition(entradaMensaje(turno.quien))
                        }
                        if voice.isListening {
                            Burbuja(turno: TurnoEntrevista(quien: .yo, texto: voice.transcript.isEmpty ? "Escuchando…" : voice.transcript),
                                    dictado: true, conAvatar: false)
                                .opacity(0.65)
                                .padding(.top, 14)
                        }
                        if thinking { Escribiendo().padding(.top, 14).transition(.opacity) }
                        if terminado {
                            DisponibilidadChips(seleccion: $franjas)
                                .padding(.top, 12)
                                .padding(.leading, 36)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                        Color.clear.frame(height: 1).id("fin")
                    }
                    .padding(.horizontal, Theme.margin)
                    .padding(.vertical, 16)
                }
                .defaultScrollAnchor(.bottom)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: historial.count) { withAnimation(.smooth) { proxy.scrollTo("fin", anchor: .bottom) } }
                .onChange(of: voice.transcript) { proxy.scrollTo("fin", anchor: .bottom) }
                .onChange(of: thinking) { withAnimation(.smooth) { proxy.scrollTo("fin", anchor: .bottom) } }
                .onChange(of: terminado) { withAnimation(.smooth.delay(0.1)) { proxy.scrollTo("fin", anchor: .bottom) } }
            }
            barra
        }
        .animation(reduceMotion ? .easeOut(duration: 0.25) : .spring(duration: 0.45, bounce: 0.15), value: historial.count)
        .animation(.smooth(duration: 0.3), value: terminado)
        .animation(.smooth(duration: 0.25), value: thinking)
        .transicionPaso()
        .modifier(vibraciones)
        .task { await empezar() }
        .onDisappear {
            voice.stopListening()
            voice.stopSpeaking()
        }
    }

    // MARK: - Cabecera

    private var cabecera: some View {
        VStack(spacing: 10) {
            OnboardingProgress(step: 2)
            HStack(spacing: 10) {
                AvatarAgente(tamano: 34)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Tu agente de Kith").font(.headline)
                    Text(thinking ? "escribiendo…" : "Te conoce en 2 minutos")
                        .font(.caption).foregroundStyle(Theme.textSecondary)
                        .contentTransition(.opacity)
                }
                Spacer(minLength: 0)
                Button {
                    vozActiva.toggle()
                    if !vozActiva { voice.stopSpeaking() }
                } label: {
                    Image(systemName: vozActiva ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.body)
                        .foregroundStyle(vozActiva ? Theme.accent : Theme.textSecondary)
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .contentTransition(.symbolEffect(.replace))
                }
                .accessibilityLabel(vozActiva ? "Silenciar la voz del agente" : "Activar la voz del agente")
                .sensoryFeedback(.selection, trigger: vozActiva)
            }
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) { Divider().overlay(Theme.line) }
    }

    // MARK: - Barra de abajo

    @ViewBuilder
    private var barra: some View {
        if terminado {
            VStack(spacing: 6) {
                Button {
                    // Cierre del alta: los dos anillos que se juntan.
                    PatronAnillos.shared.reproducir()
                    Task { await guardarDisponibilidad() }
                } label: {
                    if guardando { ProgressView().tint(Theme.onAccent) } else { Text(franjas.isEmpty ? "Elige al menos una franja" : "Listo, ver mis propuestas") }
                }
                .buttonStyle(SoftPressStyle(base: .kithPrimary))
                .disabled(franjas.isEmpty || guardando)
                Button("Lo decido luego") { app.paso = .listo }
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(minHeight: Theme.minTouch)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 10)
            .padding(.bottom, 4)
        } else if micAllowed, !modoTexto, !voice.isListening {
            // Voz primero: hablando sale más tu forma de ser que redactando.
            VStack(spacing: 8) {
                Button { toggleMic() } label: {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: 68, height: 68)
                        .background(Theme.accent, in: .circle)
                        .contentShape(.circle)
                }
                .buttonStyle(.softPlain)
                .disabled(thinking)
                .opacity(thinking ? 0.5 : 1)
                .accessibilityLabel("Responder con la voz")
                Text("Mejor con la voz: sale más como eres")
                    .font(.footnote).foregroundStyle(Theme.textSecondary)
                Button("Prefiero escribir") {
                    modoTexto = true
                    typing = true
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.minTouch)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
            .padding(.bottom, 2)
            .background(.bar)
        } else {
            VStack(spacing: 6) {
                if voice.isListening {
                    HStack(spacing: 8) {
                        BarrasNivel(level: voice.level)
                        Text("Te escucho. Toca \(Image(systemName: "arrow.up")) para enviar")
                            .font(.footnote).foregroundStyle(Theme.textSecondary)
                    }
                    .transition(.opacity)
                }
                HStack(alignment: .bottom, spacing: 8) {
                    if micAllowed, !voice.isListening {
                        botonRedondo("mic.fill", fondo: Theme.surface2, color: Theme.textPrimary, etiqueta: "Volver a responder con la voz") {
                            modoTexto = false
                            toggleMic()
                        }
                        .disabled(thinking)
                    }
                    campo
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .background(.bar)
            .animation(.snappy(duration: 0.25), value: voice.isListening)
        }
    }

    private var campo: some View {
        HStack(alignment: .bottom, spacing: 4) {
            if voice.isListening {
                Text(voice.transcript.isEmpty ? "Habla cuando quieras…" : voice.transcript)
                    .foregroundStyle(voice.transcript.isEmpty ? Theme.textSecondary : Theme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: 22, alignment: .leading)
                    .lineLimit(1...4)
                    .padding(.vertical, 8)
                    .padding(.leading, 14)
            } else {
                TextField("Escribe tu respuesta", text: $typed, axis: .vertical)
                    .lineLimit(1...5)
                    .focused($typing)
                    .submitLabel(.send)
                    .onSubmit { enviar(typed, dictado: false) }
                    .padding(.vertical, 8)
                    .padding(.leading, 14)
            }
            let listo = voice.isListening || !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            botonRedondo("arrow.up", fondo: listo ? Theme.accent : Theme.surface2, color: listo ? Theme.onAccent : Theme.textSecondary,
                         etiqueta: "Enviar", tamano: 30) {
                if voice.isListening { toggleMic() } else { enviar(typed, dictado: false) }
            }
            .disabled(!listo || thinking)
            .padding(4)
        }
        .background(Theme.surface, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(voice.isListening ? Theme.accent : Theme.line))
    }

    private func botonRedondo(_ icono: String, fondo: Color, color: Color, etiqueta: String, tamano: CGFloat = 38,
                              accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono)
                .font(.system(size: tamano * 0.42, weight: .bold))
                .foregroundStyle(color)
                .frame(width: tamano, height: tamano)
                .background(fondo, in: .circle)
                .frame(minWidth: tamano < Theme.minTouch ? tamano : Theme.minTouch, minHeight: tamano)
                .contentShape(.circle)
        }
        .buttonStyle(.softPlain)
        .accessibilityLabel(etiqueta)
    }

    /// Vibraciones de la entrevista (separadas del `body` para que el compilador lo tipe a tiempo).
    private var vibraciones: VibracionesEntrevista {
        VibracionesEntrevista(historial: historial, dictados: dictados, terminado: terminado, grabando: voice.isListening)
    }

    /// Burbuja que sube desde abajo con fade y nace de su esquina. Con "Reducir movimiento", solo fade.
    private func entradaMensaje(_ quien: TurnoEntrevista.Quien) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let esquina: UnitPoint = quien == .yo ? .bottomTrailing : .bottomLeading
        return .asymmetric(
            insertion: .opacity.combined(with: .offset(y: 14)).combined(with: .scale(scale: 0.96, anchor: esquina)),
            removal: .opacity
        )
    }

    // MARK: - Lógica

    private func empezar() async {
        #if DEBUG
        if let p = app.pantallaDebug, p == "entrevista" || p == "disponibilidad" {
            sembrarCaptura(p)
            return
        }
        #endif
        micAllowed = await voice.authorize()
        if historial.isEmpty { await siguienteTurno() }
    }

    private func toggleMic() {
        if voice.isListening {
            enviar(voice.stopListening(), dictado: true)
        } else {
            voice.stopSpeaking()
            typing = false
            do { try voice.startListening() } catch { micAllowed = false }
            if !voice.available { micAllowed = false }
        }
    }

    private func enviar(_ text: String, dictado: Bool) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !thinking else { return }
        if !dictado { typed = "" }
        if dictado { dictados.insert(historial.count) }
        historial.append(TurnoEntrevista(quien: .yo, texto: t))
        Task { await siguienteTurno() }
    }

    private func siguienteTurno() async {
        thinking = true
        defer { thinking = false }
        let h = historial
        guard let r = await app.intentar({ try await $0.turno(historial: h) }) else { return }
        if let pregunta = r.pregunta { decir(pregunta) }
        if let u = r.usuario { app.usuario = u }
        if r.terminado {
            try? await Task.sleep(for: .milliseconds(500))
            decir("Una cosa más: ¿cuándo te viene bien quedar? Marca las franjas que quieras y os propondré día y hora.")
            franjas = Set(app.usuario?.disponibilidad ?? [])
            terminado = true
        }
    }

    private func decir(_ texto: String) {
        historial.append(TurnoEntrevista(quien: .agente, texto: texto))
        if vozActiva { voice.speak(texto) }
    }

    private func guardarDisponibilidad() async {
        guardando = true
        defer { guardando = false }
        let lista = Franjas.normalizar(franjas)
        if let u = await app.intentar({ try await $0.guardarDisponibilidad(lista) }) { app.usuario = u }
        app.paso = .listo
    }

    #if DEBUG
    private func sembrarCaptura(_ pantalla: String) {
        vozActiva = false
        let p = DemoData.preguntasEntrevista
        historial = [
            TurnoEntrevista(quien: .agente, texto: p[0]),
            TurnoEntrevista(quien: .yo, texto: "Quiero pasar a producto en una startup de logística."),
            TurnoEntrevista(quien: .agente, texto: p[1]),
            TurnoEntrevista(quien: .yo, texto: "Puedo revisar el onboarding de quien quiera y enseñar a hacer research con usuarios"),
        ]
        dictados = [3]
        if pantalla == "disponibilidad" {
            historial += [
                TurnoEntrevista(quien: .agente, texto: p[2]),
                TurnoEntrevista(quien: .yo, texto: "Directa, y mejor por la mañana."),
                TurnoEntrevista(quien: .agente, texto: "Una cosa más: ¿cuándo te viene bien quedar? Marca las franjas que quieras y os propondré día y hora."),
            ]
            franjas = ["lab-manana", "lab-tarde", "fin-manana"]
            terminado = true
        } else {
            historial.append(TurnoEntrevista(quien: .agente, texto: p[2]))
            typed = "Directa, y mejor por la mañana"
        }
    }
    #endif
}

// MARK: - Piezas del chat

private struct VibracionesEntrevista: ViewModifier {
    let historial: [TurnoEntrevista]
    let dictados: Set<Int>
    let terminado: Bool
    let grabando: Bool

    func body(content: Content) -> some View {
        content
            // Mensaje nuevo del agente: tick muy suave. El último (el de la disponibilidad) lo cubre el "éxito".
            .sensoryFeedback(Haptics.mensajeAgente, trigger: historial.count) { antes, ahora in
                ahora > antes && historial.last?.quien == .agente && !terminado
            }
            // Enviar una respuesta escrita. La dictada ya vibra al parar de grabar.
            .sensoryFeedback(Haptics.enviar, trigger: historial.count) { antes, ahora in
                ahora > antes && historial.last?.quien == .yo && !dictados.contains(ahora - 1)
            }
            .sensoryFeedback(trigger: grabando) { _, empieza in
                empieza ? Haptics.grabarEmpieza : Haptics.grabarPara
            }
            .sensoryFeedback(.success, trigger: terminado) { _, ahora in ahora }
    }
}

private struct AvatarAgente: View {
    var tamano: CGFloat = 28

    var body: some View {
        ZStack {
            Circle().fill(Theme.accent.opacity(0.18))
            HStack(spacing: -tamano * 0.18) {
                Circle().strokeBorder(Theme.accent, lineWidth: tamano * 0.08).frame(width: tamano * 0.42)
                Circle().strokeBorder(Theme.accentAlt, lineWidth: tamano * 0.08).frame(width: tamano * 0.42)
            }
        }
        .frame(width: tamano, height: tamano)
        .accessibilityHidden(true)
    }
}

private struct Burbuja: View {
    let turno: TurnoEntrevista
    var dictado = false
    var conAvatar = true

    var body: some View {
        let mia = turno.quien == .yo
        HStack(alignment: .bottom, spacing: 8) {
            if mia {
                Spacer(minLength: 56)
            } else {
                AvatarAgente().opacity(conAvatar ? 1 : 0)
            }
            VStack(alignment: mia ? .trailing : .leading, spacing: 3) {
                Text(turno.texto)
                    .font(.body)
                    .foregroundStyle(mia ? Theme.onAccent : Theme.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(mia ? Theme.accent : Theme.surface2, in: .rect(cornerRadius: 19))
                if dictado {
                    Label("Dictado", systemImage: "mic.fill")
                        .font(.caption2)
                        .foregroundStyle(Theme.textSecondary)
                        .labelStyle(.titleAndIcon)
                }
            }
            if !mia { Spacer(minLength: 56) }
        }
        .frame(maxWidth: .infinity, alignment: mia ? .trailing : .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel((mia ? "Tú: " : "Agente: ") + turno.texto)
    }
}

/// Tres puntos, como en Mensajes.
private struct Escribiendo: View {
    @State private var fase = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            AvatarAgente()
            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle().fill(Theme.textSecondary).frame(width: 7, height: 7)
                        .opacity(fase ? 1 : 0.35)
                        .offset(y: fase && !reduceMotion ? -2 : 0)
                        .animation(.easeInOut(duration: 0.55).repeatForever().delay(Double(i) * 0.15), value: fase)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Theme.surface2, in: .rect(cornerRadius: 19))
            Spacer()
        }
        .onAppear { fase = true }
        .accessibilityLabel("El agente está escribiendo")
    }
}

private struct PerfilImportado: View {
    let usuario: Usuario

    var body: some View {
        VStack(spacing: 4) {
            Label(usuario.novaImportado ? "Perfil importado de Nova" : "Tu perfil", systemImage: "checkmark.seal.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text([usuario.puesto, usuario.empresa, usuario.ciudad].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

private struct BarrasNivel: View {
    let level: Float
    private let pesos: [CGFloat] = [0.4, 0.8, 1, 0.6, 0.9]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(pesos.indices, id: \.self) { i in
                Capsule().fill(Theme.accent)
                    .frame(width: 3, height: 4 + 14 * pesos[i] * CGFloat(max(0.15, level)))
            }
        }
        .frame(height: 18)
        .animation(.easeOut(duration: 0.12), value: level)
        .accessibilityHidden(true)
    }
}

// MARK: - Disponibilidad

/// Rejilla de franjas: entre semana / fin de semana × mañana / comida / tarde. Multiselección.
struct DisponibilidadChips: View {
    @Binding var seleccion: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Franjas.dias, id: \.self) { dia in
                VStack(alignment: .leading, spacing: 8) {
                    Text(dia.titulo).font(.footnote.weight(.semibold)).foregroundStyle(Theme.textSecondary)
                    HStack(spacing: 8) {
                        ForEach(Franjas.momentos, id: \.self) { m in
                            chip(Franjas.id(dia, m), m)
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: seleccion)
    }

    private func chip(_ id: String, _ m: Franjas.Momento) -> some View {
        let on = seleccion.contains(id)
        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                if on { seleccion.remove(id) } else { seleccion.insert(id) }
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: on ? "checkmark" : m.icono).font(.subheadline.weight(.semibold))
                    .contentTransition(.symbolEffect(.replace))
                Text(m.titulo).font(.subheadline.weight(.semibold))
                Text(m.horas).font(.caption2).foregroundStyle(on ? Theme.onAccent.opacity(0.75) : Theme.textSecondary)
            }
            .foregroundStyle(on ? Theme.onAccent : Theme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 66)
            .background(on ? Theme.accent : Theme.surface, in: .rect(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(on ? Color.clear : Theme.line))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(m.titulo), \(m.horas)")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
