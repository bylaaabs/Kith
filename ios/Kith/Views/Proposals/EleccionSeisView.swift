import SwiftUI

/// La primera vez: seis sobres cerrados y sin nada de nadie. Eliges tres y los otros se quedan sin abrir.
struct EleccionSeisView: View {
    let candidatas: [Propuesta]
    let elegir: Int
    let semana: String
    let onListo: ([String]) async -> Void

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var estado: EleccionEstado
    @State private var temblando: String?
    @State private var temblor: CGFloat = 0
    @State private var avisoCupo = false
    @State private var saliendo = false
    /// Los sobres entran creciendo, uno tras otro y siempre opacos (regla de CartaKith).
    @State private var entra = false
    @State private var enviando = false
    @State private var confirmacion: Task<Void, Never>?

    init(candidatas: [Propuesta], elegir: Int, semana: String, onListo: @escaping ([String]) async -> Void) {
        self.candidatas = candidatas
        self.elegir = elegir
        self.semana = semana
        self.onListo = onListo
        let ids = candidatas.map(\.id)
        _estado = State(initialValue: EleccionEstado(
            elegir: elegir, total: candidatas.count,
            marcados: EleccionGuardado.recuperar(semana: semana, candidatas: ids)))
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(avisoCupo ? estado.avisoCupo : estado.contador)
                .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.margin)
                .contentTransition(.numericText())
                .animation(.snappy, value: avisoCupo)
                .animation(.snappy, value: estado.marcados.count)
                .opacity(entra || reducirMovimiento ? 1 : 0)
                .animation(.easeOut(duration: 0.3), value: entra)
            Text(estado.apoyo)
                .font(.kithTexto(15, .medium))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.margin)
                .opacity(entra || reducirMovimiento ? 1 : 0)
                .animation(.easeOut(duration: 0.3), value: entra)
            GeometryReader { geo in rejilla(geo.size).frame(width: geo.size.width, height: geo.size.height) }
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .onAppear { entra = true }
        #if DEBUG
        .task {
            // `-kithAbrir guion`: marca, intenta un cuarto, desmarca y vuelve a marcar, para grabar sin tocar.
            guard DebugNav.abrir == "guion", candidatas.count >= 4 else { return }
            func espera(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
            await espera(2.5)
            // La confirmación sale 0,7 s después del tercero: el cuarto y el desmarcar van antes.
            for i in [0, 1] { tocar(candidatas[i].id); await espera(1.0) }
            tocar(candidatas[2].id); await espera(0.3)
            tocar(candidatas[3].id); await espera(0.3)
            tocar(candidatas[2].id); await espera(1.5)
            guard !Task.isCancelled else { return }
            tocar(candidatas[4].id)
        }
        #endif
        .onChange(of: candidatas.map(\.id)) { _, ids in
            estado = EleccionEstado(elegir: elegir, total: candidatas.count,
                                    marcados: estado.marcados.filter(ids.contains))
        }
    }

    private func rejilla(_ medida: CGSize) -> some View {
        let filas = CGFloat(max(1, (candidatas.count + 1) / 2))
        let disponible = (medida.height - 28 - (filas - 1) * 16) / filas
        let ancho = min(max(1, (medida.width - 2 * Theme.margin - 16) / 2),
                        max(108, disponible / SobresMedidas.proporcion))
        let columnas = Array(repeating: GridItem(.fixed(ancho), spacing: 16), count: 2)
        return ScrollView {
            LazyVGrid(columns: columnas, spacing: 16) {
                ForEach(Array(candidatas.enumerated()), id: \.element.id) { i, p in
                    sobre(p, indice: i, ancho: ancho)
                }
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: medida.height)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func sobre(_ p: Propuesta, indice i: Int, ancho: CGFloat) -> some View {
        let marcado = estado.estaMarcado(p.id)
        let sale = saliendo && !marcado
        let retraso = Double(candidatas.filter { !estado.estaMarcado($0.id) }.firstIndex { $0.id == p.id } ?? 0) * 0.07
        return Button { tocar(p.id) } label: {
            CartaKith(ancho: ancho, fase: .sellada)
                .overlay(alignment: .topTrailing) {
                    if marcado {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(Theme.accent, in: .circle)
                            .offset(x: 6, y: -6)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                // Entrada: crecen desde el centro de su hueco, 50 ms entre uno y otro.
                .scaleEffect(entra || reducirMovimiento ? 1 : 0.01)
                .animation(.spring(duration: 0.5, bounce: 0.25).delay(Double(i) * 0.05), value: entra)
                .offset(y: marcado && !reducirMovimiento ? -6 : 0)
                .offset(x: temblando == p.id ? temblor : 0)
                .animation(reducirMovimiento ? nil : .spring(duration: 0.25, bounce: 0.3), value: marcado)
                // Los no elegidos se encogen y caen, siempre opacos; con menos movimiento, fundido.
                .scaleEffect(sale && !reducirMovimiento ? 0.01 : 1)
                .opacity(sale && reducirMovimiento ? 0 : 1)
                .offset(y: sale && !reducirMovimiento ? 24 : 0)
                .animation(.easeIn(duration: 0.35).delay(retraso), value: sale)
        }
        // Sin atenuar al desactivarse: mientras se envía, los elegidos siguen opacos.
        .buttonStyle(SoftPressStyle(base: LabelButtonStyle()))
        .disabled(enviando || saliendo)
        .accessibilityLabel("Sobre \(i + 1) de \(candidatas.count)")
        .accessibilityValue(marcado ? "Elegido" : "Sin elegir")
        .accessibilityHint("Toca para elegirlo")
    }

    private func tocar(_ id: String) {
        guard !enviando, !saliendo else { return }
        let r = estado.alternando(id)
        withAnimation(.snappy) { estado = r.estado }
        EleccionGuardado.guardar(estado.marcados, semana: semana)
        switch r.resultado {
        case .cupoLleno: avisarCupo(id)
        case .desmarcado: confirmacion?.cancel(); confirmacion = nil
        case .marcado: if estado.completa { confirmar() }
        }
    }

    /// Al marcar el último hay 0,7 s para arrepentirse; pasado ese tiempo se confirma sola.
    private func confirmar() {
        confirmacion?.cancel()
        confirmacion = Task {
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled, estado.completa else { return }
            enviando = true
            let ids = estado.marcados
            saliendo = true
            try? await Task.sleep(for: .milliseconds(reducirMovimiento ? 100 : 560))
            await onListo(ids)
            saliendo = false
            enviando = false
        }
    }

    private func avisarCupo(_ id: String) {
        avisoCupo = true
        Task {
            if !reducirMovimiento {
                temblando = id
                for _ in 0..<3 {
                    withAnimation(.linear(duration: 0.04)) { temblor = 2 }
                    try? await Task.sleep(for: .milliseconds(40))
                    withAnimation(.linear(duration: 0.04)) { temblor = -2 }
                    try? await Task.sleep(for: .milliseconds(40))
                }
                withAnimation(.linear(duration: 0.02)) { temblor = 0 }
                temblando = nil
            }
            try? await Task.sleep(for: .milliseconds(1500))
            avisoCupo = false
        }
    }
}
