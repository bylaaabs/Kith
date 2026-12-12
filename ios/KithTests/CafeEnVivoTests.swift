import Foundation
import Testing
@testable import Kith

/// Qué enseña "Tu café" en la isla según el estado real de la quedada y la hora.
struct CafeEnVivoTests {
    private let ahora = Date(timeIntervalSince1970: 1_797_000_000)

    private func quedada(estado: EstadoQuedada = .confirmada, dentro: TimeInterval,
                         yo: Bool = false, otro: Bool = false) -> Quedada {
        let local = Local(id: "L1", nombre: "Pez Tortilla", barrio: "Malasaña", minutosA: 5, minutosB: 7,
                          patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.42, lon: -3.70)
        let hora = ISO8601DateFormatter().string(from: ahora.addingTimeInterval(dentro))
        return Quedada(id: "Q1", propuestaId: "P1",
                       otro: Ficha(rol: "Diseñadora sénior", nivel: "Senior", ciudad: "Madrid", sector: "Fintech", distanciaKm: nil),
                       locales: [local], local: local, hora: hora, propuestaPorMi: nil, estado: estado,
                       yoLlegado: yo, otroLlegado: otro, otroNiToken: nil, pregunta: "¿Qué te trajo aquí?")
    }

    private func fase(_ q: Quedada, demo: Bool = false) -> CafeAtributos.ContentState.Fase? {
        CafeEnVivo.contenido(para: q, ahora: ahora, demo: demo)?.fase
    }

    @Test func nueveHorasAntesNoHayIsla() {
        #expect(fase(quedada(dentro: 9 * 3600)) == nil)
    }

    @Test func sieteHorasAntesEsHoy() {
        #expect(fase(quedada(dentro: 7 * 3600)) == .hoy)
    }

    @Test func otroLlegadoEsYaEstaAlli() {
        #expect(fase(quedada(estado: .llegado, dentro: 5 * 60, otro: true)) == .yaEstaAlli)
    }

    @Test func yoLlegadoEsEstoyAqui() {
        #expect(fase(quedada(estado: .llegado, dentro: 5 * 60, yo: true)) == .estoyAqui)
    }

    @Test func losDosLlegados() {
        #expect(fase(quedada(estado: .llegado, dentro: -60, yo: true, otro: true)) == .losDos)
    }

    @Test func conectadosEsJuntos() {
        #expect(fase(quedada(estado: .conectados, dentro: -30 * 60)) == .juntos)
    }

    @Test func canceladaEsCancelada() {
        #expect(fase(quedada(estado: .cancelada, dentro: 3600)) == .cancelada)
    }

    @Test func tresHorasDespuesNoHayIsla() {
        #expect(fase(quedada(dentro: -3 * 3600)) == nil)
    }

    @Test func propuestaSinConfirmarNoHayIsla() {
        #expect(fase(quedada(estado: .propuesta, dentro: 3600)) == nil)
    }

    @Test func demoACualquierHoraEsHoy() {
        #expect(fase(quedada(dentro: 3 * 24 * 3600), demo: true) == .hoy)
        #expect(fase(quedada(dentro: -5 * 3600), demo: true) == .hoy)
    }

    @Test func soloAvisanLlegarYLosDos() {
        #expect(CafeEnVivo.aviso(de: .hoy, a: .yaEstaAlli)?.cuerpo == "Ya está allí")
        #expect(CafeEnVivo.aviso(de: .yaEstaAlli, a: .losDos)?.cuerpo == "Los dos habéis llegado")
        #expect(CafeEnVivo.aviso(de: .yaEstaAlli, a: .yaEstaAlli) == nil)
        #expect(CafeEnVivo.aviso(de: .hoy, a: .estoyAqui) == nil)
        #expect(CafeEnVivo.aviso(de: .losDos, a: .juntos) == nil)
    }
}
