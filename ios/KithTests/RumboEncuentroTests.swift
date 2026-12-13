import Foundation
import Testing
@testable import Kith

@Suite("Flecha del encuentro")
struct RumboEncuentroTests {
    @Test func normalizaYGiraPorElCaminoCorto() {
        #expect(abs(Angulo.normalizado(3 * .pi) - .pi) < 1e-9)
        #expect(abs(Angulo.normalizado(-3 * .pi / 2) - .pi / 2) < 1e-9)
        // De 170° a -170°: 20° más, no 340° hacia atrás.
        let desde = 170 * Double.pi / 180
        let c = Angulo.continuo(desde: desde, hacia: -170 * .pi / 180)
        #expect(abs(c - 190 * .pi / 180) < 1e-9)
        // Tras varias vueltas acumuladas sigue sin saltar.
        let lejos = Angulo.continuo(desde: 4 * .pi + 0.1, hacia: -0.1)
        #expect(abs(lejos - (4 * .pi - 0.1)) < 1e-9)
    }

    @Test func suavizaSinSaltarAlCruzarPi() {
        var r = RumboSuave(alfa: 0.5)
        _ = r.lectura(3.0, en: 0)
        let a = r.lectura(-3.0, en: 0.1)!
        // El promedio de 3 y -3 rad está detrás (±π), nunca cerca de 0.
        #expect(abs(abs(a) - .pi) < 0.05)
    }

    @Test func mantieneElRumboUnRatoYLuegoLoSuelta() {
        var r = RumboSuave(caducidad: 1.5)
        #expect(abs(r.lectura(0.5, en: 0)! - 0.5) < 1e-9)
        #expect(abs((r.lectura(nil, en: 1.0) ?? 9) - 0.5) < 1e-9)
        #expect(r.lectura(nil, en: 1.6) == nil)
        // La siguiente lectura empieza de cero, sin arrastrar la vieja.
        #expect(abs(r.lectura(-1, en: 2)! + 1) < 1e-9)
    }

    @Test func histeresisEntraCercaYSaleLejos() {
        var c = CercaniaEncuentro()
        #expect(c.lectura(5) == false)
        #expect(c.lectura(1.5) == false)
        #expect(c.lectura(1.1) == true)
        // Entre 1,2 y 2,5 m sigue en la mesa.
        #expect(c.lectura(2.0) == true)
        // Un pico suelto por encima de 2,5 m no la saca.
        #expect(c.lectura(3) == true)
        #expect(c.lectura(1.8) == true)
        // Tres lecturas seguidas lejos, sí.
        #expect(c.lectura(3) == true)
        #expect(c.lectura(3) == true)
        #expect(c.lectura(3) == false)
        // Sin medida no cambia nada.
        #expect(c.lectura(nil) == false)
    }

    @Test func flechaConElIphoneDePieYPlano() {
        #expect(abs(Bearing.arrowAngle(x: 0, y: 1, z: 0)) < 0.001)
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: 0, y: -1, z: 0)) == "detrás de ti")
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: 0.5, y: 0.86, z: 0)) == "delante, a tu derecha")
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: -0.8, y: 0.6, z: -0.6)) == "delante, a tu izquierda")
    }

    /// El guion pasa por todo lo que hay que ver: lejos con flecha, la mesa, alejarse (vuelve la flecha, con un
    /// tramo sin dirección) y quedarse a un paso al final.
    @Test func guionDeLaSimulacion() {
        var c = CercaniaEncuentro()
        var fases: [Bool] = []
        var sinDireccionLejos = false
        var t = 0.0
        while t <= SimulacionEncuentro.duracion + 2 {
            let m = SimulacionEncuentro.muestra(en: t)
            let cerca = c.lectura(m.distancia)
            if fases.last != cerca { fases.append(cerca) }
            if !cerca, m.angulo == nil, fases.count > 1 { sinDireccionLejos = true }
            t += 0.1
        }
        #expect(fases == [false, true, false, true])
        #expect(sinDireccionLejos)
        #expect(SimulacionEncuentro.muestra(en: 2).angulo != nil)
        #expect(SimulacionEncuentro.muestra(en: 1000).distancia < CercaniaEncuentro.entrar)
    }

    /// En la demo del servidor (sin «Simular el encuentro») solo se acerca: nunca vuelve a la flecha en directo.
    @Test func acercamientoDeLaDemoNoSeAleja() {
        var c = CercaniaEncuentro()
        var cambios = 0
        var antes = false
        for i in 0...300 {
            let cerca = c.lectura(SimulacionEncuentro.muestra(en: Double(i) * 0.1, guion: SimulacionEncuentro.acercamiento).distancia)
            if cerca != antes { cambios += 1; antes = cerca }
        }
        #expect(cambios == 1)
        #expect(antes)
    }
}
