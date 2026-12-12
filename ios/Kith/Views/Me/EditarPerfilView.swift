import SwiftUI

// MARK: - Piezas sobre el azul

/// Campo sobre el azul: cristal blanco, texto blanco, borde que se enciende al enfocar.
private struct CampoYo: View {
    let placeholder: String
    @Binding var texto: String
    var varias = false
    @FocusState private var enfocado: Bool

    var body: some View {
        TextField("", text: $texto, prompt: Text(placeholder).foregroundStyle(Color.white.opacity(0.6)), axis: varias ? .vertical : .horizontal)
            .font(.kithTexto(17, .semibold, relativeTo: .body))
            .foregroundStyle(Color.white)
            .tint(Color.white)
            .lineLimit(varias ? 1...4 : 1...1)
            .focused($enfocado)
            .padding(.horizontal, 16).padding(.vertical, 14)
            .frame(minHeight: 52)
            .background(Color.white.opacity(enfocado ? 0.24 : 0.16), in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.white.opacity(enfocado ? 1 : 0.45), lineWidth: enfocado ? 2 : 1.2))
            .animation(.smooth(duration: 0.15), value: enfocado)
    }
}

private struct RotuloYo: View {
    let texto: String
    var body: some View {
        Text(texto)
            .font(.kithTexto(14, .bold, relativeTo: .subheadline))
            .foregroundStyle(Theme.blancoSuave)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Chip de un toque: cristal en reposo, blanco lleno con texto noche al elegirlo.
private struct ChipYo: View {
    let texto: String
    var detalle: String?
    let elegido: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(spacing: 2) {
                Text(texto).font(.kithTexto(16, .semibold, relativeTo: .callout))
                if let detalle {
                    Text(detalle).font(.kithTexto(13, .semibold, relativeTo: .caption))
                        .opacity(0.8)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(elegido ? Theme.noche : Color.white)
            .background(elegido ? Color.white : Color.white.opacity(0.16), in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.white.opacity(elegido ? 0 : 0.45), lineWidth: 1.2))
            .animation(.smooth(duration: 0.2), value: elegido)
            .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.softPlain)
        .accessibilityAddTraits(elegido ? .isSelected : [])
    }
}

// MARK: - Editar tu carta

/// Edita lo que buscas, lo que ofreces, cómo escribirte, tu rol y tu ciudad (`POST /api/perfil`).
/// Al guardar, el servidor vuelve a buscar en Nova y prepara las propuestas con lo nuevo.
struct EditarPerfilView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let usuario: Usuario

    @State private var rol: String
    @State private var ciudad: String
    @State private var busca: [String]
    @State private var ofrece: [String]
    @State private var regla: String
    @State private var guardando = false
    @State private var fallo: String?
    @State private var cambiosLista = 0

    static let maximo = 3

    init(usuario: Usuario) {
        self.usuario = usuario
        _rol = State(initialValue: usuario.puesto)
        _ciudad = State(initialValue: usuario.ciudad)
        _busca = State(initialValue: usuario.busca.isEmpty ? [""] : Array(usuario.busca.prefix(Self.maximo)))
        _ofrece = State(initialValue: usuario.ofrece.isEmpty ? [""] : Array(usuario.ofrece.prefix(Self.maximo)))
        _regla = State(initialValue: usuario.regla ?? "")
    }

    private func limpia(_ xs: [String]) -> [String] {
        xs.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// Con el perfil importado, el servidor conserva el puesto (si lo hay) y la ciudad: no se ofrecen para editar.
    private var rolFijo: Bool { usuario.novaImportado && !usuario.puesto.isEmpty }
    private var ciudadFija: Bool { usuario.novaImportado }

    private var valido: Bool { !limpia(busca).isEmpty && !limpia(ofrece).isEmpty }
    private var cambiado: Bool {
        rol.trimmingCharacters(in: .whitespacesAndNewlines) != usuario.puesto
            || ciudad.trimmingCharacters(in: .whitespacesAndNewlines) != usuario.ciudad
            || limpia(busca) != usuario.busca || limpia(ofrece) != usuario.ofrece
            || regla.trimmingCharacters(in: .whitespacesAndNewlines) != (usuario.regla ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Tu carta")
                        .font(.kithDisplay(28, .heavy, relativeTo: .title))
                        .accessibilityAddTraits(.isHeader)
                    lista("Qué buscas ahora", $busca, placeholder: "A quién y para qué")
                    lista("En qué puedes ayudar", $ofrece, placeholder: "Lo que a ti te sale fácil")
                    VStack(alignment: .leading, spacing: 8) {
                        RotuloYo(texto: "Cómo escribirte")
                        CampoYo(placeholder: "Qué hace que contestes a un desconocido", texto: $regla, varias: true)
                    }
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            RotuloYo(texto: "Rol")
                            CampoYo(placeholder: "Qué haces", texto: $rol)
                                .disabled(rolFijo).opacity(rolFijo ? 0.6 : 1)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            RotuloYo(texto: "Ciudad")
                            CampoYo(placeholder: "Madrid", texto: $ciudad)
                                .disabled(ciudadFija).opacity(ciudadFija ? 0.6 : 1)
                        }
                    }
                    if rolFijo || ciudadFija {
                        Text("Tu rol y tu ciudad vienen de tu perfil importado y no se cambian aquí.")
                            .font(.kithTexto(14, .semibold))
                            .foregroundStyle(Theme.blancoSuave)
                    }
                    if let fallo {
                        Text(fallo).font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                    }
                    Text("Solo se enseña a quien te toque, sin tu nombre ni tu empresa. Sin enlaces ni datos de contacto.")
                        .font(.kithTexto(14, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                    Button { Task { await guardar() } } label: {
                        if guardando { ProgressView().tint(Theme.noche) } else { Text("Guardar") }
                    }
                    .buttonStyle(BotonBlancoKith())
                    .disabled(!valido || !cambiado || guardando)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.margin)
                .padding(.vertical, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }.tint(.white)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .sensoryFeedback(Haptics.elegir, trigger: cambiosLista)
            .sensoryFeedback(.error, trigger: fallo) { _, ahora in ahora != nil }
        }
        .interactiveDismissDisabled(cambiado && !guardando)
    }

    private func lista(_ titulo: String, _ items: Binding<[String]>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RotuloYo(texto: titulo)
            ForEach(items.wrappedValue.indices, id: \.self) { i in
                HStack(spacing: 8) {
                    CampoYo(placeholder: placeholder, texto: Binding(
                        get: { items.wrappedValue.indices.contains(i) ? items.wrappedValue[i] : "" },
                        set: { if items.wrappedValue.indices.contains(i) { items.wrappedValue[i] = $0 } }), varias: true)
                    if items.wrappedValue.count > 1 {
                        Button {
                            withAnimation(.smooth(duration: 0.2)) { _ = items.wrappedValue.remove(at: i) }
                            cambiosLista += 1
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.kith(.title3))
                                .frame(width: Theme.minTouch, height: Theme.minTouch)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.softPlain)
                        .accessibilityLabel("Quitar")
                    }
                }
            }
            if items.wrappedValue.count < Self.maximo {
                Button {
                    withAnimation(.smooth(duration: 0.2)) { items.wrappedValue.append("") }
                    cambiosLista += 1
                } label: {
                    Label("Añadir otra", systemImage: "plus")
                        .font(.kith(.subheadline, .semibold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: Theme.minTouch)
                        .kithGlass(in: Capsule())
                        .contentShape(.capsule)
                }
                .buttonStyle(.softPlain)
            }
        }
    }

    private func guardar() async {
        guardando = true
        defer { guardando = false }
        fallo = nil
        let r = rol.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = ciudad.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = limpia(busca), o = limpia(ofrece)
        let rg = regla.trimmingCharacters(in: .whitespacesAndNewlines)
        if let respuesta = await app.intentar(silencioso: true, {
            try await $0.perfil(rol: r, ciudad: c, busca: b, ofrece: o, regla: rg.isEmpty ? nil : rg)
        }) {
            app.usuario = respuesta.usuario
            Haptics.confirmarAhora()
            dismiss()
        } else {
            fallo = app.ultimoError ?? "No se ha podido guardar. Prueba otra vez."
        }
    }
}

// MARK: - Cuándo te va bien

/// Franjas en las que te va bien un café (`PUT /api/yo`). Kith propone sitio y hora dentro de ellas.
struct DisponibilidadView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let inicial: [String]
    @State private var elegidas: Set<String>
    @State private var guardando = false
    @State private var fallo: String?

    init(inicial: [String]) {
        self.inicial = inicial
        _elegidas = State(initialValue: Set(inicial))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("¿Cuándo te va bien un café?")
                    .font(.kithDisplay(28, .heavy, relativeTo: .title))
                    .padding(.top, 28)
                    .accessibilityAddTraits(.isHeader)
                Text("Kith propone sitio y hora dentro de tus franjas. Elige todas las que te sirvan.")
                    .font(.kithTexto(16, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                ForEach(Franjas.dias, id: \.self) { dia in
                    VStack(alignment: .leading, spacing: 8) {
                        RotuloYo(texto: dia.titulo)
                        HStack(spacing: 8) {
                            ForEach(Franjas.momentos, id: \.self) { m in
                                let id = Franjas.id(dia, m)
                                ChipYo(texto: m.titulo, detalle: m.horas, elegido: elegidas.contains(id)) {
                                    if elegidas.contains(id) { elegidas.remove(id) } else { elegidas.insert(id) }
                                }
                                .accessibilityLabel("\(dia.titulo), \(m.titulo.lowercased()), de \(m.horas)")
                            }
                        }
                    }
                }
                if elegidas.isEmpty {
                    Text("Elige al menos una franja.")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                }
                if let fallo {
                    Text(fallo).font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                }
                Button { Task { await guardar() } } label: {
                    if guardando { ProgressView().tint(Theme.noche) } else { Text("Guardar") }
                }
                .buttonStyle(BotonBlancoKith())
                .disabled(elegidas.isEmpty || elegidas == Set(inicial) || guardando)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 20)
        }
        .sensoryFeedback(Haptics.elegir, trigger: elegidas)
        .sensoryFeedback(.error, trigger: fallo) { _, ahora in ahora != nil }
    }

    private func guardar() async {
        guardando = true
        defer { guardando = false }
        fallo = nil
        let franjas = Franjas.normalizar(elegidas)
        if let u = await app.intentar(silencioso: true, { try await $0.guardarDisponibilidad(franjas) }) {
            app.usuario = u
            Haptics.confirmarAhora()
            dismiss()
        } else {
            fallo = app.ultimoError ?? "No se ha podido guardar. Prueba otra vez."
        }
    }
}
