import Foundation
import Testing
@testable import Kith

@Suite("Traza de Nova")
struct TrazaNovaTests {
    static let json = """
    {"disponible":true,
     "criterios":{"roles":["Head of Product","CPO"],"sectores":[],"seniority":["Senior"],"ubicaciones":["Barcelona"]},
     "fuente_criterios":"nova",
     "embudo":{"comunidad":200,"de_nova":0,"comparten":199,"pasan_tau":27,"a_claude":6,"por_semana":3},
     "nova":{"e":1,"motivos":["rol: Head of Product","ubicación: Barcelona"],"peso":0.45},
     "desglose":{"sin_nova":0.387,"final":0.663,"aporte_nova":0.276},
     "contrafactual":{"rango_con_nova":2,"rango_sin_nova":5,
       "sin_nova":[{"rol":"Diseño","nivel":"Senior","ciudad":"Valencia","sector":"Tecnología"}]}}
    """

    @Test func decodificaLaTraza() throws {
        let t = try KithJSON.decoder().decode(TrazaNova.self, from: Data(Self.json.utf8))
        #expect(t.disponible)
        #expect(t.leidoPorNova)
        #expect(t.criterios?.todos == ["Head of Product", "CPO", "Senior", "Barcelona"])
        #expect(t.embudo?.pasanTau == 27)
        #expect(t.embudo?.aClaude == 6)
        #expect(t.embudo?.porSemana == 3)
        #expect(t.desglose?.aporteNova == 0.276)
        #expect(t.contrafactual?.rangoSinNova == 5)
        #expect(t.contrafactual?.sinNova.first?.linea == "Diseño · Senior · Valencia")
        #expect(abs(t.fraccionNova - 0.276 / 0.663) < 0.0001)
    }

    @Test func sinTraza() throws {
        let t = try KithJSON.decoder().decode(TrazaNova.self, from: Data(#"{"disponible":false}"#.utf8))
        #expect(!t.disponible)
        #expect(t.embudo == nil)
        #expect(t.fraccionNova == 0)
    }

    @Test func porcentaje() {
        #expect(TrazaFormato.porcentaje(0.38) == "38\u{00A0}%")
        #expect(TrazaFormato.porcentaje(0.416) == "42\u{00A0}%")
        #expect(TrazaFormato.porcentaje(-0.2) == "0\u{00A0}%")
        #expect(TrazaFormato.porcentaje(1.5) == "100\u{00A0}%")
        #expect(TrazaFormato.ordinal(9) == "9.ª")
    }
}
