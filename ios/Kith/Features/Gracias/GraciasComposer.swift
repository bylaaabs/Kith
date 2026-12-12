import SwiftUI

/// Dar las gracias después del café: uno o dos rasgos verdaderos y, si quieres, una frase.
/// Todo blanco sobre el azul. Al enviar, el contenido se pliega en un sobre blanco que sube y se va.
/// Con «Reducir movimiento», un fundido. Se presenta como hoja (trae su propio fondo y tamaño).
struct GraciasComposer: View {
    let conexion: Conexion
    /// Al terminar: enviadas, «Ahora no» o la hoja cerrada.
    let alTerminar: () -> Void

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var elegidos: [RasgoGracias] = []
    @State private var texto = ""
    @State private var enviando = false
    @State private var fase = Fase.escribiendo
    @State private var cerrado = false
    @FocusState private var escribiendo: Bool

    private enum Fase { case escribiendo, plegando, volando, enviadas }

    static let maxTexto = 200
    private var nombre: String { GraciasTexto.nombreCorto(conexion.otra.nombre) }

    var body: some View {
        ZStack {
            formulario
                .scaleEffect(fase == .escribiendo || reduceMotion ? 1 : 0.2, anchor: .center)
                .opacity(fase == .escribiendo ? 1 : 0)
                .blur(radius: fase == .escribiendo || reduceMotion ? 0 : 8)
                .allowsHitTesting(fase == .escribiendo)
                .accessibilityHidden(fase != .escribiendo)

            if !reduceMotion, fase == .plegando || fase == .volando {
                Image(systemName: "envelope.fill")
                    .font(.system(size: 64, weight: .semibold))
                    .foregroundStyle(.white)
                    .shadow(color: Theme.noche.opacity(0.18), radius: 18, y: 8)
                    .scaleEffect(fase == .volando ? 0.6 : 1)
                    .offset(y: fase == .volando ? -700 : 0)
                    .rotationEffect(.degrees(fase == .volando ? -8 : 0))
                    .transition(.scale(scale: 0.2).combined(with: .opacity))
                    .accessibilityHidden(true)
            }

            if fase == .enviadas {
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44, weight: .semibold))
                        .accessibilityHidden(true)
                    Text("Enviadas. Le va a gustar.")
                        .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .transition(.opacity.combined(with: .scale(scale: reduceMotion ? 1 : 0.94)))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.white)
        .presentationDetents([.large])
        .presentationBackground { FondoKith(fondo: .red) }
        .presentationCornerRadius(Theme.cardRadius)
        .presentationDragIndicator(fase == .escribiendo ? .visible : .hidden)
        .interactiveDismissDisabled(fase != .escribiendo)
        .sensoryFeedback(Haptics.elegir, trigger: elegidos)
        .sensoryFeedback(Haptics.confirmar, trigger: fase) { antes, nueva in antes == .escribiendo && nueva != .escribiendo }
        .onDisappear { terminar() }
    }

    // MARK: Formulario

    private var formulario: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Dale las gracias a \(nombre)")
                        .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("¿Qué te ha dado? Elige una o dos.")
                        .font(.kithTexto(17, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                }
                .padding(.top, 28)

                FlujoChips(espacio: 10) {
                    ForEach(RasgoGracias.allCases, id: \.self) { rasgo in
                        ChipRasgo(rasgo: rasgo, elegido: elegidos.contains(rasgo)) { alternar(rasgo) }
                    }
                }

                TextField("", text: $texto, prompt: Text("Lo que te llevas, en una frase (opcional)").foregroundStyle(Theme.blancoSuave), axis: .vertical)
                    .font(.kithTexto(17, .semibold))
                    .foregroundStyle(.white)
                    .tint(.white)
                    .lineLimit(2...4)
                    .focused($escribiendo)
                    .submitLabel(.done)
                    .padding(16)
                    .background(Theme.velo, in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
                    .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
                    .onChange(of: texto) { _, nuevo in
                        if nuevo.count > Self.maxTexto { texto = String(nuevo.prefix(Self.maxTexto)) }
                        // Una frase: el salto de línea cierra el teclado.
                        if nuevo.contains("\n") { texto = nuevo.replacingOccurrences(of: "\n", with: ""); escribiendo = false }
                    }
                    .accessibilityLabel("Lo que te llevas, en una frase. Opcional.")

                if !elegidos.isEmpty {
                    Text("\(nombre) verá: «\(GraciasTexto.vista(elegidos))»")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .contentTransition(.opacity)
                        .transition(.opacity)
                        .animation(.smooth(duration: 0.2), value: elegidos)
                }

                Spacer(minLength: 12)

                VStack(spacing: 6) {
                    Button {
                        Task { await enviar() }
                    } label: {
                        if enviando { ProgressView().tint(Theme.noche) } else { Text("Enviar gracias") }
                    }
                    .buttonStyle(BotonBlancoKith())
                    .disabled(elegidos.isEmpty || enviando)

                    Button("Ahora no") { cerrar() }
                        .font(.kithTexto(17, .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                        .disabled(enviando)
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: Acciones

    /// Máximo dos: el tercero sustituye al más antiguo.
    private func alternar(_ rasgo: RasgoGracias) {
        withAnimation(.snappy(duration: 0.22)) {
            if let i = elegidos.firstIndex(of: rasgo) {
                elegidos.remove(at: i)
            } else {
                if elegidos.count >= 2 { elegidos.removeFirst() }
                elegidos.append(rasgo)
            }
        }
    }

    private func enviar() async {
        guard !elegidos.isEmpty, !enviando else { return }
        escribiendo = false
        enviando = true
        let enviada = await app.enviarGracias(conexion: conexion.id, rasgos: elegidos, texto: texto)
        enviando = false
        guard enviada != nil else { return }
        AccessibilityNotification.Announcement("Gracias enviadas").post()
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.3)) { fase = .enviadas }
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { fase = .plegando }
            try? await Task.sleep(for: .milliseconds(380))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { fase = .volando }
            try? await Task.sleep(for: .milliseconds(420))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { fase = .enviadas }
        }
        try? await Task.sleep(for: .seconds(1.2))
        cerrar()
    }

    private func cerrar() {
        terminar()
        dismiss()
    }

    /// Una sola vez, se cierre como se cierre.
    private func terminar() {
        guard !cerrado else { return }
        cerrado = true
        alTerminar()
    }
}

/// Chip de un rasgo: contorno blanco cuando no está elegido; blanco lleno con texto noche cuando sí.
private struct ChipRasgo: View {
    let rasgo: RasgoGracias
    let elegido: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(rasgo.etiqueta)
                .font(.kithTexto(17, .semibold))
                .foregroundStyle(elegido ? Theme.noche : .white)
                .padding(.horizontal, 18)
                .frame(minHeight: Theme.minTouch)
                .background {
                    if elegido { Capsule().fill(.white) }
                }
                .kithGlass(in: Capsule())
                .overlay { Capsule().strokeBorder(Color.white.opacity(elegido ? 0 : 0.9), lineWidth: 1.5) }
                .contentShape(.capsule)
        }
        .buttonStyle(.softPlain)
        .accessibilityLabel(rasgo.etiqueta)
        .accessibilityAddTraits(elegido ? [.isButton, .isSelected] : .isButton)
    }
}
