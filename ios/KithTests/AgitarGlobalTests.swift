import Foundation
import Testing
@testable import Kith

/// A dónde va un agitado del sistema según lo que hay en pantalla.
struct AgitarGlobalTests {
    private func decidir(activo: Bool = true, desde: TimeInterval = 10, completa: Bool = false,
                         receptor: Bool = false, hoja: Bool = false) -> AgitarGlobal.Destino {
        AgitarGlobal.decidir(activo: activo, desdeUltimo: desde, pantallaCompleta: completa, hayReceptor: receptor, hojaAbierta: hoja)
    }

    @Test func sinSesionNoHaceNada() { #expect(decidir(activo: false) == .nada) }
    @Test func reboteNoRepite() { #expect(decidir(desde: 0.4) == .nada) }
    @Test func conElEncuentroAbiertoNoInterrumpe() { #expect(decidir(completa: true, hoja: true) == .nada) }
    @Test func enCualquierPantallaAbreLaHoja() { #expect(decidir() == .abrir) }
    @Test func enElEventoAgitaAhi() { #expect(decidir(receptor: true) == .receptor) }
    @Test func conLaHojaAbiertaVuelveABuscar() { #expect(decidir(receptor: true, hoja: true) == .hoja) }

    @MainActor @Test func inactivoNoLlamaANadie() {
        let g = AgitarGlobal()
        var abierta = false
        g.abrir = { _ in abierta = true }
        #expect(g.agitado(forzado: true) == .nada)
        #expect(!abierta)
    }

    @MainActor @Test func receptorRecibeYSeQuita() {
        let g = AgitarGlobal()
        g.activo = true
        var veces = 0
        let id = g.registrar { veces += 1 }
        #expect(g.agitado(forzado: true) == .receptor)
        g.quitar(id)
        var abierta = false
        g.abrir = { _ in abierta = true }
        #expect(g.agitado(forzado: true) == .abrir)
        #expect(veces == 1 && abierta)
    }
}
