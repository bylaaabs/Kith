import Foundation
import Testing
@testable import Kith

struct EncuentroVistoTests {
    private func defaults() -> UserDefaults {
        let nombre = "EncuentroVistoTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: nombre)!
        d.removePersistentDomain(forName: nombre)
        return d
    }

    @Test func laPrimeraVezAbre() {
        #expect(EncuentroVisto.abrirSolo(quedadaId: "Q1", ocupado: false, en: defaults()))
    }

    @Test func despuesDeMarcarNoAbre() {
        let d = defaults()
        EncuentroVisto.marcar("Q1", en: d)
        #expect(!EncuentroVisto.abrirSolo(quedadaId: "Q1", ocupado: false, en: d))
    }

    @Test func otraQuedadaVuelveAAbrir() {
        let d = defaults()
        EncuentroVisto.marcar("Q1", en: d)
        #expect(EncuentroVisto.abrirSolo(quedadaId: "Q2", ocupado: false, en: d))
    }

    @Test func ocupadoNoAbre() {
        #expect(!EncuentroVisto.abrirSolo(quedadaId: "Q1", ocupado: true, en: defaults()))
    }

    @Test func sinQuedadaNoAbre() {
        #expect(!EncuentroVisto.abrirSolo(quedadaId: nil, ocupado: false, en: defaults()))
    }
}
