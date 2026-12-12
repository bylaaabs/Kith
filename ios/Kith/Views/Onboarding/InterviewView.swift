import SwiftUI

/// 02 Entrevista por voz con el agente.
struct InterviewView: View {
    @Environment(AppModel.self) private var app
    @State private var voice = Voice()
    @State private var historial: [TurnoEntrevista] = []
    @State private var typed = ""
    @State private var thinking = false
    @State private var terminado = false
    @State private var micAllowed = true
    @FocusState private var typing: Bool

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                OnboardingProgress(step: 2)
                if let u = app.usuario {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle").foregroundStyle(Theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(u.novaImportado ? "Perfil importado de Nova" : "Tu perfil").font(.subheadline.weight(.semibold))
                            Text([u.puesto, u.ciudad, u.empresa].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(.caption).foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .kithCard()
                }
            }
            .padding(.horizontal, Theme.margin)

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(historial.enumerated()), id: \.offset) { i, turno in
                            Bubble(turno: turno).id(i)
                        }
                        if voice.isListening, !voice.transcript.isEmpty {
                            Bubble(turno: TurnoEntrevista(quien: .yo, texto: voice.transcript)).opacity(0.6)
                        }
                        if thinking {
                            HStack { ProgressView(); Spacer() }.padding(.leading, 8)
                        }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(Theme.margin)
                }
                .onChange(of: historial.count) { withAnimation { proxy.scrollTo("end") } }
                .onChange(of: voice.transcript) { proxy.scrollTo("end") }
            }

            controls
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 8)
        }
        .task {
            micAllowed = await voice.authorize()
            if historial.isEmpty { await siguienteTurno() }
        }
        .onDisappear {
            voice.stopListening()
            voice.stopSpeaking()
        }
    }

    @ViewBuilder
    private var controls: some View {
        if terminado {
            Button("Ver mis propuestas") { app.paso = .listo }
                .buttonStyle(.kithPrimary)
        } else {
            VStack(spacing: 12) {
                if micAllowed && !typing {
                    LevelBars(level: voice.level, active: voice.isListening)
                        .frame(height: 28)
                    Button {
                        toggleMic()
                    } label: {
                        Image(systemName: voice.isListening ? "stop.fill" : "mic.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: 72, height: 72)
                            .background(Theme.accent, in: .circle)
                    }
                    .disabled(thinking)
                    .accessibilityLabel(voice.isListening ? "Terminar de hablar" : "Hablar")
                    .sensoryFeedback(.impact(weight: .light), trigger: voice.isListening)
                    Text(voice.isListening ? "Escuchando… toca para terminar" : "Toca para responder")
                        .font(.footnote).foregroundStyle(Theme.textSecondary)
                }
                HStack(spacing: 8) {
                    TextField(micAllowed ? "O escribe tu respuesta" : "Escribe tu respuesta", text: $typed, axis: .vertical)
                        .lineLimit(1...4)
                        .focused($typing)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Theme.surface, in: .rect(cornerRadius: 22))
                        .submitLabel(.send)
                        .onSubmit { enviar(typed) }
                    Button {
                        enviar(typed)
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.headline)
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.minTouch, height: Theme.minTouch)
                            .background(Theme.accent, in: .circle)
                    }
                    .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty || thinking)
                    .accessibilityLabel("Enviar")
                }
            }
        }
    }

    private func toggleMic() {
        if voice.isListening {
            enviar(voice.stopListening())
        } else {
            do { try voice.startListening() } catch { micAllowed = false }
            if !voice.available { micAllowed = false }
        }
    }

    private func enviar(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !thinking else { return }
        typed = ""
        historial.append(TurnoEntrevista(quien: .yo, texto: t))
        Task { await siguienteTurno() }
    }

    private func siguienteTurno() async {
        thinking = true
        defer { thinking = false }
        let h = historial
        guard let r = await app.intentar({ try await $0.turno(historial: h) }) else { return }
        if let pregunta = r.pregunta {
            historial.append(TurnoEntrevista(quien: .agente, texto: pregunta))
            voice.speak(pregunta)
        }
        if let u = r.usuario { app.usuario = u }
        if r.terminado { terminado = true }
    }
}

private struct Bubble: View {
    let turno: TurnoEntrevista

    var body: some View {
        let mine = turno.quien == .yo
        HStack {
            if mine { Spacer(minLength: 48) }
            Text(turno.texto)
                .font(.body)
                .foregroundStyle(mine ? Theme.onAccent : Theme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(mine ? Theme.accent : Theme.surface, in: .rect(cornerRadius: 18))
            if !mine { Spacer(minLength: 48) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel((mine ? "Tú: " : "Agente: ") + turno.texto)
    }
}

private struct LevelBars: View {
    let level: Float
    let active: Bool
    private let weights: [CGFloat] = [0.3, 0.6, 0.9, 0.5, 1, 0.7, 0.4, 0.8, 0.35]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(weights.indices, id: \.self) { i in
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: 4, height: 6 + 22 * weights[i] * (active ? CGFloat(max(0.15, level)) : 0.1))
            }
        }
        .animation(.easeOut(duration: 0.12), value: level)
        .accessibilityHidden(true)
    }
}
