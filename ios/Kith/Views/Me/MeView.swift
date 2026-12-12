import SwiftUI

/// Yo: perfil (busca / ofrece), repaso semanal de 30 s, servidor y modo demo.
struct MeView: View {
    @Environment(AppModel.self) private var app
    @State private var reviewing = false
    @State private var serverDraft = ""
    @State private var serverStatus: String?
    @State private var preparacion = PreparacionDemo()

    var body: some View {
        @Bindable var app = app
        NavigationStack {
            Form {
                Section {
                    if let u = app.usuario {
                        ProfileCard(usuario: u)
                            .listRowInsets(.init())
                            .listRowBackground(Color.clear)
                    }
                }
                Section {
                    Button {
                        reviewing = true
                    } label: {
                        Label("Repaso semanal (30 s)", systemImage: "waveform")
                    }
                } footer: {
                    Text("Tu agente te pregunta si sigue valiendo lo que buscas. Nada más: sin chat.")
                }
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
                    Toggle("Modo demo", isOn: Binding(
                        get: { app.demoMode },
                        set: { app.demoMode = $0 }
                    ))
                } header: {
                    Text("Servidor")
                } footer: {
                    Text("Pon la IP del Mac con el servidor (p. ej. http://192.168.1.20:8787) y pulsa Probar: se guarda si responde. En modo demo la app usa datos de ejemplo guardados en el iPhone y no necesita red; se activa sola si el servidor no responde al abrir.")
                }
                Section {
                    Button {
                        Task { await preparacion.preparar(ubicacion: app.ubicacion) }
                    } label: {
                        Label(preparacion.preparando ? "Preparando…" : "Preparar este iPhone para la demo", systemImage: "checklist")
                    }
                    .disabled(preparacion.preparando)
                    ForEach(preparacion.pasos) { paso in
                        LabeledContent(paso.nombre) {
                            Text(paso.estado).font(.kith(.footnote)).multilineTextAlignment(.trailing)
                        }
                    }
                } footer: {
                    Text("Pide uno a uno los permisos del encuentro (red local, dispositivos cercanos, cámara y ubicación) para que no salten en mitad de la demo. Acepta todos.")
                }
                DemoPairSection()
                Section {
                    Button("Cerrar sesión", role: .destructive) { app.cerrarSesion() }
                }
            }
            .scrollContentBackground(.hidden)
            .kithFondo(.red)
            .scrollContentBackground(.hidden)
            .navigationTitle("Yo")
            .onAppear { serverDraft = app.serverURL }
            .task { if let u = await app.intentar({ try await $0.yo() }) { app.usuario = u } }
            .sheet(isPresented: $reviewing) {
                WeeklyReviewView()
                    .presentationDetents([.medium, .large])
                    .presentationBackground(Theme.background)
            }
        }
    }

    private func guardarServidor() {
        let url = serverDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = URL(string: url), parsed.scheme?.hasPrefix("http") == true else {
            serverStatus = "La URL no es válida."
            return
        }
        app.serverURL = url
        serverStatus = "Comprobando…"
        Task {
            do {
                let salud = try await APIClient(baseURL: parsed, token: nil, timeout: 4).salud()
                app.servidorDemo = salud.demo
                let motor = salud.motorDegradado == true ? " Motor degradado (\(salud.motor ?? "?")): las propuestas salen del stub." : ""
                serverStatus = (salud.demo ? "Conectado (servidor en modo demo, un solo iPhone)." : "Conectado.") + motor
                app.demoMode = false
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
            Text("¿Sigue valiendo lo que buscas?").font(.kith(.title2).weight(.bold)).padding(.top, 24)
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
            Toggle("Estoy en el evento", isOn: $app.simularEnEvento)
            TextField("Id de la otra persona (U… o R…)", text: $otherId)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
            Button("Emparejarnos con match") { Task { await pair() } }
                .disabled(otherId.trimmingCharacters(in: .whitespaces).isEmpty || app.usuario == nil)
            if let result {
                Text(result).font(.kith(.footnote)).foregroundStyle(Theme.textSecondary)
            }
        } header: {
            Text("Demo")
        } footer: {
            Text("«Estoy en el evento» simula que estás en el sitio del evento (sin GPS). Tu id: \(app.usuario?.id ?? "—"). Crea la propuesta y la quedada entre los dos para probar Buscar y el tap con dos iPhone.")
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
