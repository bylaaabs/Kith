import SwiftUI

/// "Así te ha encontrado Nova": el embudo de la comunidad a esta persona, lo que Nova entiende que buscas,
/// cuánto del encaje viene de Nova y dónde estaría sin Nova. Todo en blanco sobre el azul.
struct TrazaNovaView: View {
    let propuestaId: String

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var cerrar
    @Environment(\.accessibilityReduceMotion) private var reducir

    private enum Estado: Equatable { case cargando, lista(TrazaNova), sinTraza }
    @State private var estado: Estado = .cargando

    // Animación por pasos.
    @State private var chipsVisibles = 0
    @State private var filasVisibles = 0
    @State private var valores: [Int] = []
    @State private var barraVisible = false
    @State private var sinNova = false
    @State private var rangoMostrado = 1
    @State private var respira = false

    var body: some View {
        ZStack {
            FondoKith(fondo: .propuestas)
            switch estado {
            case .cargando: cargando
            case .sinTraza: vacio
            case .lista(let t): contenido(t)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button("Cerrar") { cerrar() }
                .font(.kith(.subheadline, .semibold))
                .foregroundStyle(.white)
                .frame(minWidth: Theme.minTouch, minHeight: Theme.minTouch)
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.accent)
        .task { await cargar() }
    }

    // MARK: - Estados

    private var cargando: some View {
        KithArtwork(mark: .drop)
            .fill(.white)
            .frame(width: 44, height: 64)
            .scaleEffect(respira ? 1.08 : 0.92)
            .opacity(respira ? 1 : 0.75)
            .onAppear {
                guard !reducir else { return }
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { respira = true }
            }
            .accessibilityLabel("Cargando cómo te ha encontrado Nova")
    }

    private var vacio: some View {
        VStack(spacing: 14) {
            KithArtwork(mark: .drop).fill(.white).frame(width: 30, height: 44)
            Text("Esta propuesta no tiene traza.")
                .font(.kithDisplay(22, .bold, relativeTo: .title3))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.margin)
    }

    private func contenido(_ t: TrazaNova) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                Text("Así te ha encontrado Nova")
                    .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 44)
                    .accessibilityAddTraits(.isHeader)
                criterios(t)
                if let e = t.embudo { embudo(e) }
                motivos(t)
                if let d = t.desglose { aporte(t, d) }
                if let c = t.contrafactual { conSinNova(t, c) }
                if let e = t.embudo {
                    Text("Nova te ha elegido a esta persona entre \(e.comparten).")
                        .font(.kithDisplay(20, .bold, relativeTo: .title3))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 30)
                }
            }
            .padding(.horizontal, Theme.margin)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - 1. Lo que Nova entiende que buscas

    @ViewBuilder private func criterios(_ t: TrazaNova) -> some View {
        let todos = t.criterios?.todos ?? []
        if !todos.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                titulo("Lo que Nova entiende que buscas", detalle: t.leidoPorNova ? "Leído por Nova Recruiter" : "Leído por Kith")
                FlujoChipsTraza(espacio: 8) {
                    ForEach(Array(todos.enumerated()), id: \.offset) { i, c in
                        Text(c)
                            .font(.kith(.subheadline, .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(Theme.velo, in: .capsule)
                            .kithGlass(in: Capsule())
                            .opacity(i < chipsVisibles ? 1 : 0)
                            .offset(y: i < chipsVisibles ? 0 : -14)
                    }
                }
                .sensoryFeedback(Haptics.golpeSuave, trigger: chipsVisibles)
            }
        }
    }

    // MARK: - 2. El embudo

    private struct Fila { let valor: Int; let etiqueta: String }

    private func filas(_ e: TrazaNova.Embudo) -> [Fila] {
        var f = [Fila(valor: e.comunidad, etiqueta: "personas en tu comunidad")]
        if e.deNova > 0 { f.append(Fila(valor: e.deNova, etiqueta: "perfiles traídos por Nova")) }
        f += [
            Fila(valor: e.comparten, etiqueta: "comparten comunidad contigo"),
            Fila(valor: e.pasanTau, etiqueta: "pasan el corte de encaje mutuo"),
            Fila(valor: e.aClaude, etiqueta: "llegan a Claude"),
            Fila(valor: e.porSemana, etiqueta: "por semana"),
            Fila(valor: 1, etiqueta: "esta persona"),
        ]
        return f
    }

    private func embudo(_ e: TrazaNova.Embudo) -> some View {
        let lista = filas(e)
        let maximo = Double(max(1, lista.map(\.valor).max() ?? 1))
        return VStack(alignment: .leading, spacing: 12) {
            titulo("De tu comunidad a esta persona")
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(lista.enumerated()), id: \.offset) { i, fila in
                    let visible = i < filasVisibles
                    let mostrado = i < valores.count ? valores[i] : 0
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(mostrado)")
                                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                                .monospacedDigit()
                                .contentTransition(.numericText(value: Double(mostrado)))
                            Text(fila.etiqueta)
                                .font(.kith(.subheadline, .semibold))
                                .foregroundStyle(Theme.blancoSuave)
                        }
                        .foregroundStyle(.white)
                        GeometryReader { geo in
                            // Raíz cuadrada: de 200 a 1 la barra sigue viéndose, y nunca crece de una fila a la siguiente.
                            let ancho = max(0.05, (Double(fila.valor) / maximo).squareRoot())
                            Capsule()
                                .fill(Color.white.opacity(1 - Double(i) * 0.1))
                                .frame(width: geo.size.width * (visible ? ancho : 0.02))
                        }
                        .frame(height: 8)
                    }
                    .opacity(visible ? 1 : 0)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(fila.valor) \(fila.etiqueta)")
                    .accessibilityHidden(!visible)
                }
            }
            .padding(16)
            .background(Theme.velo, in: .rect(cornerRadius: Theme.cornerRadius))
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .sensoryFeedback(Haptics.elegir, trigger: filasVisibles)
        }
    }

    // MARK: - 3. Por qué encaja

    @ViewBuilder private func motivos(_ t: TrazaNova) -> some View {
        if let m = t.nova?.motivos, !m.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                titulo("Por qué encaja con lo que buscas")
                ForEach(m, id: \.self) { motivo in
                    Label {
                        Text(motivo).font(.kithTexto(17, .medium)).foregroundStyle(.white)
                    } icon: {
                        Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(.white)
                    }
                }
            }
        }
    }

    // MARK: - 4. Cuánto aporta Nova

    private func aporte(_ t: TrazaNova, _ d: TrazaNova.Desglose) -> some View {
        let f = t.fraccionNova
        return VStack(alignment: .leading, spacing: 10) {
            titulo("Cuánto aporta Nova")
            GeometryReader { geo in
                HStack(spacing: 3) {
                    Capsule().fill(Color.white.opacity(0.4))
                        .frame(width: geo.size.width * (barraVisible ? 1 - f : 1))
                    if f > 0 {
                        Capsule().fill(Color.white)
                            .frame(width: max(0, geo.size.width * (barraVisible ? f : 0) - 3))
                    }
                }
            }
            .frame(height: 16)
            HStack {
                Text("Tu perfil").foregroundStyle(Theme.blancoSuave)
                Spacer()
                if f > 0 { Text("Nova").foregroundStyle(.white) }
            }
            .font(.kith(.caption, .semibold))
            Text(f > 0 ? "Nova aporta el \(TrazaFormato.porcentaje(f)) de este encaje" : "Esta vez el encaje sale de tu perfil: Nova no lo ha subido.")
                .font(.kithTexto(17, .semibold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(f > 0 ? "Nova aporta el \(TrazaFormato.porcentaje(f)) de este encaje" : "El encaje sale de tu perfil")
    }

    // MARK: - 5. Con Nova | Sin Nova

    private func conSinNova(_ t: TrazaNova, _ c: TrazaNova.Contrafactual) -> some View {
        let iguales = c.rangoSinNova == c.rangoConNova
        let rangoObjetivo = sinNova ? c.rangoSinNova : c.rangoConNova
        return VStack(alignment: .leading, spacing: 14) {
            titulo("¿Y sin Nova?")
            HStack(spacing: 0) {
                segmento("Con Nova", activo: !sinNova) { cambiar(a: false, c) }
                segmento("Sin Nova", activo: sinNova) { cambiar(a: true, c) }
            }
            .padding(4)
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.6), lineWidth: 1))
            .sensoryFeedback(Haptics.elegir, trigger: sinNova)

            HStack(alignment: .center, spacing: 14) {
                VStack(spacing: 0) {
                    Text(TrazaFormato.ordinal(rangoMostrado))
                        .font(.kithDisplay(30, .heavy, relativeTo: .title))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(rangoMostrado)))
                    Text("en tu lista").font(.kith(.caption2, .semibold))
                }
                .foregroundStyle(Theme.noche)
                .frame(width: 92, height: 92)
                .background(Color.white, in: .circle)
                .sensoryFeedback(Haptics.elegir, trigger: rangoMostrado)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Esta persona, \(TrazaFormato.ordinal(rangoObjetivo)) en tu lista \(sinNova ? "sin Nova" : "con Nova")")

                ZStack(alignment: .leading) {
                    if sinNova, let alt = c.sinNova.first, !iguales {
                        tarjeta("Te habría tocado", alt.linea.isEmpty ? "Otra persona de tu comunidad" : alt.linea)
                            .transition(.opacity)
                    } else {
                        tarjeta(sinNova ? "Te habría tocado" : "Te ha tocado", "Esta persona")
                            .transition(.opacity)
                    }
                }
                .animation(reducir ? nil : .easeInOut(duration: 0.35), value: sinNova)
            }

            Text(frase(t, c))
                .font(.kithTexto(17, .medium))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func frase(_ t: TrazaNova, _ c: TrazaNova.Contrafactual) -> String {
        if c.rangoSinNova == c.rangoConNova { return "Esta vez Nova y tu perfil coinciden." }
        let sin = TrazaFormato.ordinal(c.rangoSinNova)
        if c.rangoSinNova > c.rangoConNova {
            if let m = t.nova?.motivos.first { return "Sin Nova, esta persona estaría la \(sin). Nova la ha subido porque buscas «\(m)»." }
            return "Sin Nova, esta persona estaría la \(sin). Nova la ha subido por cómo encaja con lo que buscas."
        }
        return "Sin Nova, esta persona estaría la \(sin). Con Nova queda la \(TrazaFormato.ordinal(c.rangoConNova)): otras encajan más con lo que buscas, pero esta sigue siendo para ti."
    }

    private func segmento(_ texto: String, activo: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Text(texto)
                .font(.kith(.subheadline, .bold))
                .foregroundStyle(activo ? Theme.noche : .white)
                .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                .background { if activo { Capsule().fill(Color.white) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(activo ? .isSelected : [])
    }

    private func tarjeta(_ arriba: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(arriba).font(.kith(.caption, .semibold)).foregroundStyle(Theme.blancoSuave)
            Text(texto).font(.kithDisplay(17, .bold, relativeTo: .headline)).foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.velo, in: .rect(cornerRadius: Theme.cornerRadius))
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func titulo(_ texto: String, detalle: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(texto).font(.kithDisplay(20, .bold, relativeTo: .title3)).foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
            if let detalle {
                Label(detalle, systemImage: "sparkles")
                    .font(.kith(.caption, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
        }
    }

    // MARK: - Carga y animación

    private func cargar() async {
        guard case .cargando = estado else { return }
        guard let api = app.service as? APIClient,
              let t = try? await api.traza(propuesta: propuestaId), t.disponible else {
            estado = .sinTraza
            return
        }
        let total = t.embudo.map { filas($0).count } ?? 0
        valores = Array(repeating: 0, count: total)
        rangoMostrado = t.contrafactual?.rangoConNova ?? 1
        estado = .lista(t)
        if reducir {
            chipsVisibles = t.criterios?.todos.count ?? 0
            filasVisibles = total
            valores = t.embudo.map { filas($0).map(\.valor) } ?? []
            barraVisible = true
            return
        }
        await animar(t)
    }

    private func animar(_ t: TrazaNova) async {
        let chips = t.criterios?.todos.count ?? 0
        for i in 0..<chips {
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { chipsVisibles = i + 1 }
        }
        if let e = t.embudo {
            let lista = filas(e)
            for (i, fila) in lista.enumerated() {
                try? await Task.sleep(for: .milliseconds(350))
                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { filasVisibles = i + 1 }
                withAnimation(.snappy(duration: 0.6)) { if i < valores.count { valores[i] = fila.valor } }
            }
        }
        try? await Task.sleep(for: .milliseconds(300))
        withAnimation(.spring(response: 0.7, dampingFraction: 0.85)) { barraVisible = true }
    }

    /// Cambia Con/Sin Nova y cuenta el puesto paso a paso hasta el nuevo.
    private func cambiar(a nuevo: Bool, _ c: TrazaNova.Contrafactual) {
        guard nuevo != sinNova else { return }
        withAnimation(reducir ? nil : .snappy) { sinNova = nuevo }
        let destino = nuevo ? c.rangoSinNova : c.rangoConNova
        if reducir { rangoMostrado = destino; return }
        let desde = nuevo ? 1 : rangoMostrado
        Task { @MainActor in
            let pasos = Array(stride(from: desde, through: destino, by: desde <= destino ? 1 : -1))
            // Como mucho ~12 saltos: con puestos grandes se salta de varios en varios.
            let salto = max(1, pasos.count / 12)
            for (i, n) in pasos.enumerated() where i % salto == 0 || n == destino {
                guard sinNova == nuevo else { return }
                withAnimation(.snappy(duration: 0.2)) { rangoMostrado = n }
                try? await Task.sleep(for: .milliseconds(70))
            }
        }
    }
}

/// Fila de chips que salta de línea cuando no caben.
private struct FlujoChipsTraza: Layout {
    var espacio: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ancho = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, alto: CGFloat = 0, maxX: CGFloat = 0
        for s in subviews {
            let t = s.sizeThatFits(.unspecified)
            if x > 0, x + t.width > ancho { x = 0; y += alto + espacio; alto = 0 }
            x += t.width + espacio
            maxX = max(maxX, x - espacio)
            alto = max(alto, t.height)
        }
        return CGSize(width: proposal.width ?? maxX, height: y + alto)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, alto: CGFloat = 0
        for s in subviews {
            let t = s.sizeThatFits(.unspecified)
            if x > bounds.minX, x + t.width > bounds.maxX { x = bounds.minX; y += alto + espacio; alto = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(t))
            x += t.width + espacio
            alto = max(alto, t.height)
        }
    }
}

/// Entrada desde el porqué de una propuesta: abre la traza de Nova en su propia hoja.
/// Sobre fondo claro (la hoja del porqué) va como cápsula azul oscuro con texto blanco (5:1).
struct BotonTrazaNova: View {
    let propuestaId: String
    @Environment(AppModel.self) private var app
    @State private var abierta = false

    var body: some View {
        Button {
            abierta = true
        } label: {
            Label("Cómo te ha encontrado Nova", systemImage: "sparkles")
                .font(.kith(.subheadline, .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(minHeight: Theme.minTouch)
                .background(Theme.accentDeep, in: .capsule)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(Haptics.pulsar, trigger: abierta) { _, nuevo in nuevo }
        .sheet(isPresented: $abierta) {
            TrazaNovaView(propuestaId: propuestaId).environment(app)
        }
    }
}
