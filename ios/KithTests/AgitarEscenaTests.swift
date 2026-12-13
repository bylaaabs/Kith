import Foundation
import Testing
@testable import Kith

/// Agitar: un solo disparo por agitado, quién decide si estás en el evento y la física de la escena.
struct AgitarEscenaTests {
    /// El sistema (motionEnded) y CoreMotion avisan del mismo agitado: solo cuenta el primero.
    @MainActor @Test func unAgitadoDisparaUnaVez() {
        let g = AgitarGlobal()
        g.activo = true
        var veces = 0
        g.abrir = { _ in veces += 1 }
        let t0 = Date(timeIntervalSinceReferenceDate: 1_000)
        #expect(g.agitado(ahora: t0) == .abrir)
        #expect(g.agitado(ahora: t0.addingTimeInterval(0.4)) == .nada)
        #expect(g.agitado(ahora: t0.addingTimeInterval(2)) == .abrir)
        #expect(veces == 2)
    }

    private func evento(dentro: Bool?) -> Evento {
        Evento(id: "T-agitar", nombre: "Prueba", lugar: "Aquí", asistentes: 2, dentro: dentro)
    }

    /// Manda el servidor: la marca de check-in del iPhone puede ser de otra cuenta.
    @Test func dentroLoDiceElServidor() {
        UserDefaults.standard.set(true, forKey: "kith.checkin.T-agitar")
        defer { UserDefaults.standard.removeObject(forKey: "kith.checkin.T-agitar") }
        #expect(!AgitarParaConectarView.dentro(evento(dentro: false)))
        #expect(AgitarParaConectarView.dentro(evento(dentro: true)))
        #expect(AgitarParaConectarView.dentro(evento(dentro: nil)), "sin dato del servidor vale la marca del iPhone")
    }

    @Test func golpeAmortiguado() {
        #expect(Fisica.golpe(t: -0.1, amplitud: 20, hz: 6, amortiguo: 5) == 0)
        #expect(abs(Fisica.golpe(t: 0.04, amplitud: 20, hz: 6, amortiguo: 5)) > 5)
        #expect(abs(Fisica.golpe(t: 1.2, amplitud: 20, hz: 6, amortiguo: 5)) < 0.1)
        #expect(Fisica.golpe(t: 2, amplitud: 20, hz: 6, amortiguo: 5) == 0)
    }

    @Test func muelleLlegaYRebota() {
        #expect(Fisica.muelle(t: 0, rigidez: 170, amortiguo: 11) == 0)
        let pico = stride(from: 0.0, through: 1, by: 0.01).map { Fisica.muelle(t: $0, rigidez: 170, amortiguo: 11) }.max() ?? 0
        #expect(pico > 1, "rebota un poco")
        #expect(abs(Fisica.muelle(t: 2, rigidez: 170, amortiguo: 11) - 1) < 0.01)
    }

    @Test func azarEstable() {
        #expect(Fisica.azar(3, 7) == Fisica.azar(3, 7))
        #expect((0..<50).allSatisfy { (0..<1).contains(Fisica.azar(9, $0)) })
    }
}
