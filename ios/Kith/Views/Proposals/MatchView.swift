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

    private var propuestaKith: Quedada? {
        guard let q = quedada, q.estado == .propuesta, q.propuestaPorKith else { return nil }
        return q
    }

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle()
                    .strokeBorder(Theme.accent, lineWidth: 10)
                    .frame(width: 130, height: 130)
                    .offset(x: juntos ? -38 : -170)
                Circle()
                    .strokeBorder(Theme.accentAlt, lineWidth: 10)
                    .frame(width: 130, height: 130)
                    .offset(x: juntos ? 38 : 170)
                    .blendMode(.screen)
            }
            .scaleEffect(propuestaKith == nil ? 1 : 0.6)
            .frame(height: propuestaKith == nil ? 150 : 90)
            .accessibilityHidden(true)

            VStack(spacing: 10) {
                Text("¡Os queréis conocer los dos!")
                    .font(propuestaKith == nil ? .largeTitle.weight(.bold) : .title.weight(.bold))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.center)
                Text(propuestaKith == nil
                     ? "\(propuesta.otro.rol) también ha dicho que sí. Os veis en persona y, al juntar los iPhone, sabréis quiénes sois."
                     : "\(propuesta.otro.rol) también ha dicho que sí. Al juntar los iPhone sabréis quiénes sois.")
                    .fixedSize(horizontal: false, vertical: true)
                    .font(.body)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(texto ? 1 : 0)
            .offset(y: texto || reduceMotion ? 0 : 16)
            Spacer()
            VStack(spacing: 12) {
                if let q = propuestaKith {
                    PropuestaKithCard(quedada: q, ocupado: ocupado, alturaMapa: 96, onAceptar: { Task { await aceptar(q) } },
                                      onCambiar: onCambiar ?? onElegir)
                    if q.yoAcepto == true {
                        Button("Ver la quedada", action: onElegir).buttonStyle(.kithPrimary)
                    }
                } else {
                    Button("Elegir sitio y hora", systemImage: "mappin.and.ellipse", action: onElegir)
                        .buttonStyle(.kithPrimary)
                }
                Button("Luego", action: onCerrar)
                    .font(.headline)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            }
            .opacity(texto ? 1 : 0)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RadialGradient(colors: [Theme.accent.opacity(0.35), Theme.background], center: .center, startRadius: 10, endRadius: 420)
                .ignoresSafeArea()
        }
        .sensoryFeedback(.success, trigger: juntos)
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
                withAnimation(.spring(duration: 0.8, bounce: 0.45).delay(0.2)) { juntos = true }
                withAnimation(.smooth(duration: 0.5).delay(0.75)) { texto = true }
            }
        }
    }

    private func aceptar(_ q: Quedada) async {
        ocupado = true
        defer { ocupado = false }
        guard let nueva = await app.intentar(sinFallbackDemo: true, { try await $0.confirmar(quedada: q.id) }) else { return }
        quedada = nueva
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
                Circle().fill(Theme.accent.opacity(0.18)).frame(width: 76, height: 76)
                Image(systemName: "mappin.and.ellipse").font(.system(size: 32, weight: .semibold)).foregroundStyle(Theme.accent)
            }
            VStack(spacing: 6) {
                Text("Estás en \(evento.nombre)")
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)
                HStack(spacing: 8) {
                    LiveDot().colorMultiply(Theme.accent)
                    Text("\(evento.asistentes) personas aquí").foregroundStyle(Theme.textSecondary)
                }
                .font(.body)
            }
            Text("Agita el iPhone a la vez que alguien y te decimos si os conviene hablar. A ciegas, como siempre.")
                .font(.callout)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Button("Entrar al evento", systemImage: "arrow.right.circle.fill", action: onEntrar)
                .buttonStyle(.kithPrimary)
        }
        .padding(Theme.margin)
        .padding(.top, 12)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.surface)
    }
}
