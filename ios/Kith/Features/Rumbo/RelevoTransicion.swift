import SwiftUI

/// La brújula de la ruta con el relevo: de camino es la flecha (o la taza al llegar), igual que en `RutaView`;
/// al entrar en el café la taza gira y se encoge mientras crece la silueta a ciegas de tu kith.
/// Se lee como una sola flecha de la calle a la persona.
struct BrujulaRelevo: View {
    let fase: Relevo.Fase
    /// Ángulo acumulado de la flecha (grados).
    let angulo: Double
    let alineado: Bool
    /// Menos de 30 m: la flecha deja paso a la taza.
    let llegado: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mitad = 0

    private var persona: Bool { fase == .dentro || fase == .persona }
    private var lleno: Bool { alineado || llegado || persona }

    /// Paso del relevo: 0 recién empezado, 1 terminado (en reposo siempre 1).
    nonisolated struct Paso {
        var p: Double = 1
    }

    var body: some View {
        ZStack {
            Circle().fill(lleno ? Theme.accent : Theme.hielo)
            if reduceMotion {
                ZStack {
                    taza.opacity(persona ? 0 : 1)
                    silueta.opacity(persona ? 1 : 0)
                }
                .animation(Movimiento.fundido, value: persona)
            } else {
                relevo
            }
        }
        .frame(width: 84, height: 84)
        .animation(reduceMotion ? nil : Movimiento.cambio, value: lleno)
        .sensoryFeedback(Haptics.confirmar, trigger: mitad)
        .onChange(of: persona) { _, ahora in
            guard ahora else { return }
            // El golpe cae a mitad del relevo (~350 ms), cuando la taza ya se va y la silueta asoma.
            Task {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 350))
                mitad += 1
            }
        }
        .accessibilityHidden(true)
    }

    private var relevo: some View {
        KeyframeAnimator(initialValue: Paso(), trigger: persona) { paso in
            let p = paso.p
            // Hacia la persona: la taza se va (1→0) y la silueta llega (0→1). De vuelta, al revés.
            let ida = persona ? p : 1 - p
            ZStack {
                taza
                    .scaleEffect(max(0.001, 1 - ida))
                    .rotationEffect(.degrees(persona ? -120 * ida : 0))
                    .opacity(1 - ida)
                silueta
                    .scaleEffect(max(0.001, ida))
                    .opacity(ida)
            }
        } keyframes: { _ in
            KeyframeTrack(\.p) {
                LinearKeyframe(0, duration: 0.001)
                CubicKeyframe(0.55, duration: 0.35)
                SpringKeyframe(1, duration: 0.35, spring: .bouncy(duration: 0.35, extraBounce: 0.1))
            }
        }
    }

    /// Igual que la brújula de `RutaView`: flecha que gira o taza al llegar.
    private var taza: some View {
        Image(systemName: llegado || persona ? "cup.and.saucer.fill" : "location.north.fill")
            .font(.kith(.largeTitle, .bold))
            .foregroundStyle(lleno ? Theme.textPrimary : Theme.azul700)
            .rotationEffect(.degrees(llegado || persona ? 0 : angulo))
    }

    /// Tu kith, aún a ciegas.
    private var silueta: some View {
        Image(systemName: "person.fill.questionmark")
            .font(.kith(.largeTitle, .bold))
            .foregroundStyle(Color.white)
    }
}
