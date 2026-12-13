import Foundation
import Testing
@testable import Kith

/// Quedada genérica para las pruebas: no es un dato de la app.
private let localA = Local(id: "L-A", nombre: "Local A", barrio: "Barrio", minutosA: 5, minutosB: 7,
                           patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.0, lon: -3.0)
private let localB = Local(id: "L-B", nombre: "Local B", barrio: "Barrio", minutosA: 6, minutosB: 6,
                           patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.1, lon: -3.1)

private func quedada(_ estado: EstadoQuedada, por: String? = nil, porMi: Bool? = nil,
                     yoAcepto: Bool? = nil, otroAcepto: Bool? = nil) -> Quedada {
    Quedada(id: "Q-T", propuestaId: "P-T", otro: Ficha(rol: "Rol", nivel: "Nivel", ciudad: "Ciudad", sector: "Sector", distanciaKm: nil),
            locales: [localA, localB], local: estado == .eligiendo ? nil : localA,
            hora: estado == .eligiendo ? nil : "2036-12-14T17:00:00Z", propuestaPorMi: porMi, estado: estado,
            yoLlegado: false, otroLlegado: false, otroNiToken: nil, pregunta: "¿Pregunta?",
            propuestaPor: por, yoAcepto: yoAcepto, otroAcepto: otroAcepto)
}

struct TurnoQuedadaTests {
    @Test func deQuienEsElTurno() {
        #expect(quedada(.eligiendo).turno.esMio)
        #expect(quedada(.propuesta, por: "kith").turno.esMio)
        #expect(!quedada(.propuesta, por: "kith", yoAcepto: true).turno.esMio)
        #expect(!quedada(.propuesta, por: "yo", porMi: true).turno.esMio)
        #expect(quedada(.propuesta, por: "otro", porMi: false).turno.esMio)
        #expect(quedada(.confirmada).turno == .listo("Confirmada"))
    }

    @Test func soloSeAceptaLoQueNoEsTuyo() {
        #expect(quedada(.propuesta, por: "kith").sePuedeAceptar)
        #expect(quedada(.propuesta, por: "otro", porMi: false).sePuedeAceptar)
        #expect(!quedada(.propuesta, por: "yo", porMi: true).sePuedeAceptar)
        #expect(!quedada(.propuesta, por: "kith", yoAcepto: true).sePuedeAceptar)
        #expect(!quedada(.eligiendo).sePuedeAceptar)
        #expect(!quedada(.confirmada).sePuedeAceptar)
    }

    @Test func aceptarAntesDeQueConteste() {
        // Kith: hacen falta los dos; si la otra persona ya dijo que sí, queda cerrada.
        let kith = quedada(.propuesta, por: "kith").aceptando()
        #expect(kith.estado == .propuesta && kith.yoAcepto == true)
        #expect(quedada(.propuesta, por: "kith", otroAcepto: true).aceptando().estado == .confirmada)
        // La propuso la otra persona: al aceptar queda confirmada.
        #expect(quedada(.propuesta, por: "otro", porMi: false).aceptando().estado == .confirmada)
        // Lo que no se puede aceptar no cambia.
        let mia = quedada(.propuesta, por: "yo", porMi: true)
        #expect(mia.aceptando() == mia)
    }

    @Test func proponerAntesDeQueConteste() {
        let q = quedada(.propuesta, por: "kith", yoAcepto: true).proponiendo(local: localB, hora: "2026-12-15T12:30:00Z")
        #expect(q.estado == .propuesta)
        #expect(q.local == localB && q.hora == "2026-12-15T12:30:00Z")
        #expect(q.propuestaPorMi == true && q.propuestaPor == "yo")
        #expect(q.yoAcepto == nil && q.otroAcepto == nil)
        #expect(!q.turno.esMio)
    }

    @Test func confirmadaQuePasoSinVerosTeToca() {
        var q = quedada(.confirmada)
        let despues = Formato.fecha(q.hora)!.addingTimeInterval(4 * 3600)
        #expect(!q.noLlegasteis(ahora: despues.addingTimeInterval(-2 * 3600)))
        #expect(q.noLlegasteis(ahora: despues))
        q.pasada = true
        #expect(q.turno == .teToca("No llegasteis a veros"))
        #expect(q.sePuedeCambiar)
    }

    @Test func cambiarYCancelar() {
        #expect(!quedada(.confirmada).sePuedeCambiar)
        var llegado = quedada(.llegado)
        llegado.yoLlegado = true
        #expect(!llegado.sePuedeCambiar)
        #expect(llegado.sePuedeCancelar)
        #expect(!quedada(.conectados).sePuedeCancelar && !quedada(.cancelada).sePuedeCancelar)
        let c = llegado.cancelando()
        #expect(c.estado == .cancelada && !c.yoLlegado)
    }

    @Test func yaDijeSiEnKith() {
        #expect(quedada(.eligiendo).sePuedeCambiar)
        #expect(!quedada(.propuesta, por: "kith").yaDijeSi)
        #expect(quedada(.propuesta, por: "kith").sePuedeCambiar)
        let acepte = quedada(.propuesta, por: "kith", yoAcepto: true)
        #expect(acepte.yaDijeSi && !acepte.sePuedeCambiar)
        // Que el otro haya dicho que sí no te bloquea a ti.
        #expect(quedada(.propuesta, por: "kith", otroAcepto: true).sePuedeCambiar)
        #expect(quedada(.confirmada).yaDijeSi)
    }

    @Test func proponenteNoPuedeCambiar() {
        let mia = quedada(.propuesta, por: "yo", porMi: true)
        #expect(mia.yaDijeSi && !mia.sePuedeCambiar && !mia.sePuedeAceptar)
    }

    @Test func contrapropuestaDelOtroReabre() {
        // Antes: yo había aceptado la de Kith. Ahora el otro propone otra cosa: vuelvo a decidir.
        let contra = quedada(.propuesta, por: "otro", porMi: false)
        #expect(!contra.yaDijeSi)
        #expect(contra.sePuedeCambiar && contra.sePuedeAceptar)
        #expect(contra.turno.esMio)
    }

    @Test func confirmadaSoloCancelar() {
        let q = quedada(.confirmada)
        #expect(!q.sePuedeCambiar && q.sePuedeCancelar)
    }

    @Test func pasadaSePuedeReproponer() {
        var q = quedada(.confirmada)
        q.pasada = true
        #expect(q.sePuedeCambiar && q.sePuedeCancelar)
        var l = quedada(.llegado)
        l.pasada = true
        #expect(l.sePuedeCambiar)
    }
}
