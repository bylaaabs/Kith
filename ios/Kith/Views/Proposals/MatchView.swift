import SwiftUI

/// Pantalla completa de match: los dos círculos del logo se juntan. Kith ya trae sitio y hora:
/// Aceptar los confirma por tu parte y Cambiar abre el selector de siempre.
struct MatchView: View {
    let propuesta: Propuesta
    /// Abre la quedada (después de aceptar, o si aún no hay propuesta de Kith).
    let onElegir: () -> Void
    var onCambiar: (() -> Void)?
    let onCerrar: () -> Void

    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var juntos = false
    @State private var texto = false
    @State private var quedada: Quedada?
    @State private var ocupado = false
    @State private var aceptada = 0
    @State private var fallo = 0

    private var propuestaKith: Quedada? {
        guard let q = quedada, q.estado == .propuesta, q.propuestaPorKith else { return nil }
        return q
    }

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            DosTazas(size: propuestaKith == nil ? 104 : 76, juntas: juntos)
                .frame(height: propuestaKith == nil ? 124 : 90)

            VStack(spacing: 10) {
                Text("Os toca un café.")
                    .font(.kithDisplay(propuestaKith == nil ? 36 : 30, .heavy, relativeTo: .largeTitle))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.center)
                Text("\(propuesta.otro.rol) también ha dicho que sí. Os veis en el bar y, al juntar los iPhone, sabéis quién es.")
                    .fixedSize(horizontal: false, vertical: true)
                    .font(.kithTexto(16))
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .opacity(texto ? 1 : 0)
            .offset(y: texto || reduceMotion ? 0 : 7)
            Spacer()
            VStack(spacing: 12) {
                if let q = propuestaKith {
                    PropuestaKithCard(quedada: q, ocupado: ocupado, onAceptar: { Task { await aceptar(q) } },
                                      onCambiar: onCambiar ?? onElegir)
                    if q.yoAcepto == true {
                        Button("Ver la quedada") { Haptics.confirmarAhora(); onElegir() }.buttonStyle(BotonBlancoKith())
                    }
                } else {
                    Button("Elegir sitio y hora") { Haptics.confirmarAhora(); onElegir() }
                        .buttonStyle(BotonBlancoKith())
                }
                Button(action: onCerrar) {
                    Text("Ahora no")
                        .font(.kith(.headline))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
                        .contentShape(.rect)
                }
                .buttonStyle(.softPlain)
                .accessibilityHint("Vuelves a la tirada. La quedada te espera en Quedadas")
            }
            .opacity(texto ? 1 : 0)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .kithFondo(.match)
        .sensoryFeedback(.success, trigger: juntos)
        .sensoryFeedback(Haptics.aterriza, trigger: aceptada)
        .sensoryFeedback(Haptics.aviso, trigger: fallo)
        .animation(.smooth, value: quedada)
        .task {
            guard let id = propuesta.quedadaId else { return }
            quedada = await app.intentar(silencioso: true) { try await $0.quedada(id: id) }
        }
        .onAppear {
            if reduceMotion {
                juntos = true
                withAnimation(.easeIn(duration: 0.3)) { texto = true }
            } else {
                withAnimation(.easeInOut(duration: 1.7).delay(0.2)) { juntos = true }
                withAnimation(.easeInOut(duration: 0.95).delay(0.75)) { texto = true }
            }
        }
    }

    private func aceptar(_ q: Quedada) async {
        ocupado = true
        defer { ocupado = false }
        guard let nueva = await app.intentar({ try await $0.confirmar(quedada: q.id) }) else { fallo += 1; return }
        quedada = nueva
        aceptada += 1
        // Confirmada (el otro ya había aceptado): a la quedada, donde está "Añadir al Calendario".
        if nueva.estado == .confirmada { onElegir() }
    }
}

/// Hoja que salta una vez al entrar en la geocerca del evento.
struct EventoAvisoSheet: View {
    let evento: Evento
    let onEntrar: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle().fill(.white.opacity(0.18)).frame(width: 76, height: 76)
                Image(systemName: "mappin.and.ellipse").font(.system(size: 32, weight: .semibold)).foregroundStyle(.white)
                    .accessibilityHidden(true)
            }
            VStack(spacing: 6) {
                Text("Estás en \(evento.nombre)")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 8) {
                    LiveDot()
                    Text("\(evento.asistentes) personas aquí").foregroundStyle(.white.opacity(0.9))
                }
                .font(.kith(.body))
            }
            Text("Agita a la vez que alguien. Te decimos por qué os conviene un café.")
                .font(.kithTexto(16))
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
            Button("Ver quién hay") { Haptics.confirmarAhora(); onEntrar() }
                .buttonStyle(BotonBlancoKith())
        }
        .foregroundStyle(.white)
        .padding(Theme.margin)
        .padding(.top, 12)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground { FondoKith(fondo: .propuestas) }
    }
}
