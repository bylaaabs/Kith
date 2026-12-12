import SwiftUI

/// Yo: tu ficha, el repaso semanal y cerrar sesión. Lo técnico (servidor, preparar el iPhone, demo)
/// queda detrás de una pulsación larga sobre el wordmark.
struct MeView: View {
    @Environment(AppModel.self) private var app
    @State private var reviewing = false
    @State private var ajustes = false
    @State private var preparacion = PreparacionDemo()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        KithWordmark()
                            .contentShape(.rect)
                            .onLongPressGesture(minimumDuration: 0.8) { ajustes = true }
                            .accessibilityAction(named: "Ajustes") { ajustes = true }
                        Spacer(minLength: 0)
                    }
                    Text("Yo").font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                    if let u = app.usuario { ProfileCard(usuario: u) }
                    VStack(alignment: .leading, spacing: 8) {
                        Button { reviewing = true } label: {
                            Text("Repaso semanal (30 s)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 18)
                                .frame(minHeight: Theme.buttonHeight)
                                .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))
                        }
                        .buttonStyle(.plain)
                        .font(.kith(.headline))
                        Text("Tu agente te pregunta si sigue valiendo lo que buscas. Sin chat.")
                            .font(.kithTexto(14)).foregroundStyle(Theme.textSecondary)
                    }
                    Button("Cerrar sesión") { app.cerrarSesion() }
                        .font(.kith(.headline))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .toolbar(.hidden, for: .navigationBar)
            .task { if let u = await app.intentar({ try await $0.yo() }) { app.usuario = u } }
            .sheet(isPresented: $reviewing) {
                WeeklyReviewView()
                    .presentationDetents([.medium, .large])
                    .presentationBackground(Theme.background)
            }
            .sheet(isPresented: $ajustes) { ajustesDemo }
        }
    }

    private var ajustesDemo: some View {
        NavigationStack {
            Form {
                ServidorSection()
                Section {
                    Button {
                        Task { await preparacion.preparar(ubicacion: app.ubicacion) }
                    } label: {
                        Label(preparacion.preparando ? "Preparando…" : "Preparar este iPhone", systemImage: "checklist")
                    }
                    .disabled(preparacion.preparando)
                    ForEach(preparacion.pasos) { paso in
                        LabeledContent(paso.nombre) {
                            Text(paso.estado).font(.kith(.footnote)).multilineTextAlignment(.trailing)
                        }
                    }
                } footer: {
                    Text("Pide uno a uno los permisos del encuentro (red local, dispositivos cercanos, cámara y ubicación) para que no salten en mitad de la demostración. Acepta todos.")
                }
                if app.atajosDemo || app.servidorDemo { DemoPresentacionesSection() }
                DemoPairSection()
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
    }
}

/// URL del servidor y botón Probar (en Yo y en la hoja del aviso sin conexión).
struct ServidorSection: View {
    @Environment(AppModel.self) private var app
    @State private var serverDraft = ""
    @State private var serverStatus: String?

    var body: some View {
        Section {
            LabeledContent("URL") {
                TextField(AppModel.defaultServerURL, text: $serverDraft)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(.trailing)
                    .onSubmit(guardarServidor)
            }
            Button("Probar", systemImage: "antenna.radiowaves.left.and.right", action: guardarServidor)
            if serverDraft != AppModel.defaultServerURL {
                Button("Usar la del build (\(AppModel.defaultServerURL))") {
                    serverDraft = AppModel.defaultServerURL
                    guardarServidor()
                }
                .font(.kith(.footnote))
            }
            if let serverStatus {
                Text(serverStatus).font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
            }
        } header: {
            Text("Servidor")
        } footer: {
            Text("Pon la IP del Mac con el servidor (p. ej. http://192.168.1.20:8787) y pulsa Probar: se guarda si responde. La app solo usa datos del servidor.")
        }
        .onAppear { serverDraft = app.serverURL }
    }

    private func guardarServidor() {
        let url = serverDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = URL(string: url), parsed.scheme?.hasPrefix("http") == true else {
            serverStatus = "La URL no es válida."
            return
        }
        serverStatus = "Comprobando…"
        Task {
            do {
                let salud = try await APIClient(baseURL: parsed, token: nil, timeout: 4).salud()
                app.serverURL = url
                app.servidorDemo = salud.demo; app.atajosDemo = salud.atajos ?? salud.demo
                let motor = salud.motorDegradado == true ? " Motor degradado (\(salud.motor ?? "?")): las propuestas salen del stub." : ""
                serverStatus = (salud.demo ? "Conectado (servidor en modo demo, un solo iPhone)." : "Conectado.") + motor
                if app.sinServidor {
                    app.sinServidor = false
                    app.recargas += 1
                }
            } catch {
                serverStatus = "No responde. Comprueba que el Mac y el iPhone están en la misma wifi y que el servidor está arrancado."
            }
        }
    }
}

/// Repaso semanal de 30 s, por voz o escrito.
struct WeeklyReviewView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var voice = Voice()
    @State private var text = ""
    @State private var seconds = 30
    @State private var sending = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("¿Sigue valiendo lo que buscas?").font(.kith(.title2, .bold)).padding(.top, 24)
            if let busca = app.usuario?.busca.first {
                Text("Ahora mismo: «\(busca)»").font(.kith(.callout)).foregroundStyle(Theme.textSecondary)
            }
            TextField("Cuéntaselo a tu agente", text: $text, axis: .vertical)
                .lineLimit(3...6)
                .padding(14)
                .background(Theme.surface, in: .rect(cornerRadius: 16))
            HStack(spacing: 12) {
                Button {
                    if voice.isListening {
                        text = voice.stopListening()
                    } else {
                        try? voice.startListening()
                        seconds = 30
                    }
                } label: {
                    Label(voice.isListening ? "Parar (\(seconds) s)" : "Hablar", systemImage: voice.isListening ? "stop.fill" : "mic.fill")
                }
                .buttonStyle(.kithSecondary)
                Button {
                    Task { await enviar() }
                } label: {
                    if sending { ProgressView().tint(Theme.onAccent) } else { Text("Enviar") }
                }
                .buttonStyle(.kithPrimary)
                .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty || sending)
            }
            Spacer()
        }
        .padding(.horizontal, Theme.margin)
        .onChange(of: voice.transcript) { text = voice.transcript }
        .task {
            _ = await voice.authorize()
            voice.speak("¿Sigue valiendo lo que buscas?")
        }
        .task(id: voice.isListening) {
            guard voice.isListening else { return }
            while seconds > 0, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                seconds -= 1
            }
            if voice.isListening { text = voice.stopListening() }
        }
        .onDisappear { voice.stopListening(); voice.stopSpeaking() }
    }

    private func enviar() async {
        sending = true
        defer { sending = false }
        let t = text
        if let u = await app.intentar({ try await $0.repaso(texto: t) }) {
            app.usuario = u
            dismiss()
        }
    }
}

/// Yo › Demo: empareja tu usuario con otro real (por id) para probar con dos iPhone.
struct DemoPairSection: View {
    @Environment(AppModel.self) private var app
    @State private var otherId = ""
    @State private var result: String?

    var body: some View {
        @Bindable var app = app
        Section {
            Toggle("Estoy en el sitio", isOn: $app.simularEnEvento)
            TextField("Id de la otra persona (U… o R…)", text: $otherId)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
            Button("Emparejarnos") { Task { await pair() } }
                .disabled(otherId.trimmingCharacters(in: .whitespaces).isEmpty || app.usuario == nil)
            if let result {
                Text(result).font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
            }
        } header: {
            Text("Demo")
        } footer: {
            Text("«Estoy en el sitio» simula que estás en el sitio (sin GPS). Tu id: \(app.usuario?.id ?? "—"). Crea la propuesta y la quedada entre los dos para probar Buscar y el tap con dos iPhone.")
        }
    }

    private func pair() async {
        guard let me = app.usuario?.id else { return }
        let other = otherId.trimmingCharacters(in: .whitespaces)
        guard let r = await app.intentar({ try await $0.demoPareja(a: me, b: other, match: true) }) else { return }
        if let q = r.quedadaId {
            result = "Hecho: quedada \(q)."
            app.quedadaAbierta = q
            app.selectedTab = .quedadas
        } else {
            result = "Hecho: propuesta \(r.propuestaId)."
            app.selectedTab = .propuestas
        }
    }
}
