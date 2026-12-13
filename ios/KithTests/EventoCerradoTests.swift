import Foundation
import Testing
@testable import Kith

struct EventoCerradoTests {
    private func defaults() -> UserDefaults {
        let nombre = "kith.test.eventoCerrado.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: nombre)!
        d.removePersistentDomain(forName: nombre)
        return d
    }

    @Test func cerrarEsPorEvento() {
        let d = defaults()
        #expect(!EventoCerrado.estaCerrado("e1", en: d))
        EventoCerrado.cerrar("e1", en: d)
        #expect(EventoCerrado.estaCerrado("e1", en: d))
        #expect(!EventoCerrado.estaCerrado("e2", en: d))
    }

    @Test func restaurarLaVuelveAMostrar() {
        let d = defaults()
        EventoCerrado.cerrar("e1", en: d)
        EventoCerrado.restaurar("e1", en: d)
        #expect(!EventoCerrado.estaCerrado("e1", en: d))
    }

    @Test func claveDocumentada() {
        #expect(EventoCerrado.clave("abc") == "kith.eventoCerrado.abc")
    }
}
