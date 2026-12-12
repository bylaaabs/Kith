import SwiftUI

/// Yo: tu ficha, el repaso semanal y cerrar sesión. Lo técnico (servidor, preparar el iPhone, demo)
/// queda detrás de una pulsación larga sobre el wordmark.
struct MeView: View {
    @Environment(AppModel.self) private var app
    @State private var reviewing = false
    @State private var editandoContacto = false
    @State private var ajustes = false
    @State private var preparacion = PreparacionDemo()
    @State private var conexiones: [Conexion] = []
    /// Los números de "Lo que has construido" suben desde 0 cuando llegan los datos.
    @State private var cifrasListas = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Hola, \(nombrePila)")
                            .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                            .accessibilityAddTraits(.isHeader)
                    }
                    if let u = app.usuario {
                        ProfileCard(usuario: u).entradaKith(0.05)
                    }
                    construido.entradaKith(0.12)
                    Button { reviewing = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Repaso semanal").font(.kith(.headline))
                                Text("30 s. ¿Sigue valiendo lo que buscas?")
                                    .font(.kithTexto(15, .semibold))
                                    .foregroundStyle(Theme.blancoSuave)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.kith(.subheadline, .semibold))
                                .accessibilityHidden(true)
                        }
                        .kithFila(padding: 16)
                        .contentShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
                    }
                    .buttonStyle(.softPlain)
                    .entradaKith(0.18)
                    Button { editandoContacto = true } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Tu contacto para tus kith").font(.kith(.headline))
                                Text(resumenContacto)
                                    .font(.kithTexto(15, .semibold))
                                    .foregroundStyle(Theme.blancoSuave)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.kith(.subheadline, .semibold))
                                .accessibilityHidden(true)
                        }
                        .kithFila(padding: 16)
                        .contentShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
                    }
                    .buttonStyle(.softPlain)
                    .entradaKith(0.22)
                    Button { app.cerrarSesion() } label: {
                        Text("Cerrar sesión")
                            .font(.kith(.headline))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .frame(minHeight: Theme.minTouch)
                            .kithGlass(in: Capsule())
                    }
                    .buttonStyle(.softPlain)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .kithFondo(.datos)
            .cabeceraKith(alMantener: { ajustes = true })
            .accessibilityAction(named: "Ajustes") { ajustes = true }
            .toolbar(.hidden, for: .navigationBar)
            .task { if let u = await app.intentar({ try await $0.yo() }) { app.usuario = u } }
            .task { await cargarCifras() }
            #if DEBUG
            .task { if DebugNav.abrir == "ajustes" { try? await Task.sleep(for: .seconds(1)); ajustes = true } }
            #endif
            .sensoryFeedback(Haptics.golpeSuave, trigger: cifrasListas) { _, listas in listas }
            .sheet(isPresented: $reviewing) {
                WeeklyReviewView()
                    .presentationDetents([.medium, .large])
                    .presentationBackground { FondoKith(fondo: .faro) }
                    .presentationCornerRadius(Theme.cardRadius)
            }
            .sheet(isPresented: $editandoContacto) {
                ContactoKithView()
                    .presentationDetents([.large])
                    .presentationBackground { FondoKith(fondo: .datos) }
                    .presentationCornerRadius(Theme.cardRadius)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $ajustes) { ajustesDemo }
        }
    }

    private var nombrePila: String {
        let nombre = app.usuario?.nombre ?? ""
        return nombre.split(separator: " ").first.map(String.init) ?? "de nuevo"
    }

    /// Qué compartes con tus kith tras el tap (LinkedIn, correo o nada).
    private var resumenContacto: String {
        let c = app.usuario?.contacto
        let partes = [c?.linkedin.map { _ in "LinkedIn" }, c?.email.map { _ in "correo" }].compactMap { $0 }
        return partes.isEmpty ? "Opcional. Solo lo ven tras el tap." : "Compartes \(partes.joined(separator: " y "))"
    }

    // MARK: Lo que has construido

    private var cuantosKith: Int { conexiones.count }
    private var cafesUtiles: Int { conexiones.filter { $0.servido == true }.count }
    private var presentados: Int {
        app.presentaciones.filter { $0.papel == .presentas && $0.estado != .sugerida }.count
    }

    @ViewBuilder private var construido: some View {
        let a = cifrasListas ? cuantosKith : 0
        let b = cifrasListas ? cafesUtiles : 0
        let c = cifrasListas ? presentados : 0
        VStack(alignment: .leading, spacing: 12) {
            Text("Lo que has construido")
                .font(.kith(.headline))
            HStack(alignment: .top, spacing: 8) {
                cifra(a, "kith")
                cifra(b, b == 1 ? "café útil" : "cafés útiles")
                cifra(c, c == 1 ? "presentado" : "presentados")
            }
            if cifrasListas, cuantosKith + cafesUtiles + presentados == 0 {
                Text("Tu primer café empieza aquí.")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
        }
        .kithFila(padding: 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lo que has construido: \(cuantosKith) kith, \(cafesUtiles) cafés útiles, \(presentados) presentados")
    }

    private func cifra(_ valor: Int, _ etiqueta: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(valor)")
                .font(.kithDato(28, .heavy, relativeTo: .title))
                .contentTransition(.numericText(value: Double(valor)))
            Text(etiqueta)
                .font(.kithTexto(13, .semibold, relativeTo: .caption))
                .foregroundStyle(Theme.blancoSuave)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func cargarCifras() async {
        if let c = await app.intentar(silencioso: true, { try await $0.red() }) { conexiones = c }
        await app.cargarPresentaciones()
        withAnimation(.spring(duration: 0.6, bounce: 0.15)) { cifrasListas = true }
    }

    private var ajustesDemo: some View {
        NavigationStack {
            Form {
                Group {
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
                .listRowBackground(Color.clear.kithGlass(in: Rectangle()))
            }
            .tint(.white)
            .foregroundStyle(.white)
            .scrollContentBackground(.hidden)
            .background { FondoKith(fondo: .datos) }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
        .presentationBackground { FondoKith(fondo: .datos) }
        .presentationCornerRadius(Theme.cardRadius)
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
                Text(serverStatus).font(.kith(.footnote)).foregroundStyle(.secondary)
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
            Text("¿Sigue valiendo lo que buscas?")
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .padding(.top, 28)
                .accessibilityAddTraits(.isHeader)
            if let busca = app.usuario?.busca.first {
                Text("Ahora mismo: «\(busca)»")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
            TextField("Cuéntaselo a tu agente", text: $text, axis: .vertical)
                .font(.kithTexto(17, .semibold))
                .lineLimit(3...6)
                .tint(.white)
                .kithFila(padding: 14)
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
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
                        .kithGlass(in: Capsule())
                        .contentShape(.capsule)
                }
                .buttonStyle(.softPlain)
                Button {
                    Task { await enviar() }
                } label: {
                    if sending { ProgressView().tint(.white) } else { Text("Enviar") }
                }
                .buttonStyle(.kithPrimarySobreClaro)
                .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty || sending)
            }
            Spacer()
        }
        .foregroundStyle(.white)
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
            // La hoja se va antes de que vibre una `sensoryFeedback`: vibración imperativa.
            Haptics.confirmarAhora()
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
                Text(result).font(.kith(.footnote)).foregroundStyle(.secondary)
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
