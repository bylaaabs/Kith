import Foundation
import Testing
@testable import Kith

@Suite("Relevo del café a la persona")
struct RelevoTests {
    private func fase(_ anterior: Relevo.Fase, _ d: Double?, par: Bool = false, uwb: Float? = nil) -> Relevo.Fase {
        Relevo.fase(anterior: anterior, distanciaCafe: d, otroLlegado: false, parConectado: par, uwb: uwb)
    }

    @Test func umbralesDeEntrada() {
        #expect(fase(.cafe, 200) == .cafe)
        #expect(fase(.cafe, 60) == .cafe)
        #expect(fase(.cafe, 59) == .llegando)
        #expect(fase(.cafe, 40) == .llegando)
        #expect(fase(.cafe, 39) == .dentro)
        #expect(fase(.llegando, 39) == .dentro)
    }

    @Test func histeresisDeDentro() {
        // Sale de .dentro solo por encima de 60 m.
        #expect(fase(.dentro, 55) == .dentro)
        #expect(fase(.dentro, 60) == .dentro)
        #expect(fase(.dentro, 61) == .llegando)
        #expect(fase(.dentro, 120) == .cafe)
    }

    @Test func histeresisDeLlegando() {
        // Sale de .llegando solo por encima de 90 m.
        #expect(fase(.llegando, 75) == .llegando)
        #expect(fase(.llegando, 90) == .llegando)
        #expect(fase(.llegando, 91) == .cafe)
    }

    @Test func ruidoDelGPSNoParpadea() {
        var f: Relevo.Fase = .cafe
        for d in [38.0, 45, 39, 55] {
            f = fase(f, d)
            #expect(f == .dentro)
        }
    }

    @Test func sinUbicacionSeQuedaIgual() {
        #expect(fase(.cafe, nil) == .cafe)
        #expect(fase(.llegando, nil) == .llegando)
        #expect(fase(.dentro, nil) == .dentro)
    }

    @Test func personaConSenal() {
        #expect(fase(.cafe, 500, par: true) == .persona)
        #expect(fase(.dentro, 20, uwb: 3.2) == .persona)
        // Se pierde la señal: vuelve a lo que diga el GPS.
        #expect(fase(.persona, 20) == .dentro)
        #expect(fase(.persona, nil) == .dentro)
    }
}
