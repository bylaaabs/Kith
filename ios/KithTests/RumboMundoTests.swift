import Testing
@testable import Kith

@Suite("Flecha anclada al mundo")
struct RumboMundoTests {
    @Test func laLecturaSaleIgualSinGirar() {
        var m = RumboMundo()
        m.lectura(relativo: 0.5, rumbo: 1.0, en: 0)
        #expect(abs((m.flecha(rumbo: 1.0, en: 0.1) ?? 99) - 0.5) < 1e-9)
    }

    @Test func alGirarALaDerechaLaFlechaGiraALaIzquierda() {
        var m = RumboMundo()
        // El otro justo delante; giras 90° a la derecha (el rumbo baja): queda a tu izquierda.
        m.lectura(relativo: 0, rumbo: 0, en: 0)
        #expect(abs((m.flecha(rumbo: -.pi / 2, en: 1) ?? 99) - (-.pi / 2)) < 1e-9)
    }

    @Test func mirandoAlNorteConElOtroAlSurApuntaAtras() {
        var m = RumboMundo()
        // Lo viste delante mirando al sur (rumbo -π/2) y ahora miras al norte (π/2): la flecha apunta hacia atrás.
        m.lectura(relativo: 0, rumbo: -.pi / 2, en: 0)
        let a = m.flecha(rumbo: .pi / 2, en: 2) ?? 0
        #expect(abs(abs(a) - .pi) < 1e-9)
    }

    @Test func caducaSinLecturas() {
        var m = RumboMundo(caducidad: 25)
        m.lectura(relativo: 0, rumbo: 0, en: 0)
        #expect(m.flecha(rumbo: 0, en: 26) == nil)
    }

    @Test func rumboDelIPhonePlanoYDePie() {
        // Plano: manda el eje y. De pie: manda -z. Casi vertical sin componente horizontal: nil.
        #expect(abs((RumboMundo.rumbo(ejeY: (0, 1, 0), ejeZ: (0, 0, 1)) ?? 99) - .pi / 2) < 1e-9)
        #expect(abs((RumboMundo.rumbo(ejeY: (0, 0, 1), ejeZ: (-1, 0, 0)) ?? 99) - 0) < 1e-9)
        #expect(RumboMundo.rumbo(ejeY: (0, 0, 1), ejeZ: (0, 0, 0)) == nil)
    }
}
