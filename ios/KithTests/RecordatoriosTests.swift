import Foundation
import Testing
@testable import Kith

/// Centro de avisos falso: guarda lo programado por identificador, como hace el sistema.
final class CentroFalso: CentroAvisos {
    var pendientes: [String: AvisoQuedada] = [:]
    var pendientePermiso = true
    var concede = true
    var permisosPedidos = 0

    func permisoPendiente() async -> Bool { pendientePermiso }
    func pedirPermiso() async -> Bool {
        permisosPedidos += 1
        pendientePermiso = false
        return concede
    }
    var vecesProgramado = 0
    func programar(_ aviso: AvisoQuedada) async { pendientes[aviso.id] = aviso; vecesProgramado += 1 }
    /// El sistema entrega el aviso: deja de estar pendiente.
    func entregar(_ id: String) { pendientes[id] = nil }
    func quitar(_ ids: [String]) { ids.forEach { pendientes[$0] = nil } }
}

struct RecordatoriosTests {
    private let ahora = Date(timeIntervalSince1970: 1_797_000_000)
    private let madrid = TimeZone(identifier: "Europe/Madrid")!

    private func quedada(_ id: String = "Q1", estado: EstadoQuedada = .confirmada, dentro: TimeInterval = 3 * 3600,
                         aCiegas: Bool? = nil) -> Quedada {
        let local = Local(id: "L1", nombre: "Café Pepe", barrio: "Chamberí", minutosA: 5, minutosB: 7,
                          patrocinado: false, oferta: nil, fotoUrl: nil, lat: 40.43, lon: -3.70)
        let hora = ISO8601DateFormatter().string(from: ahora.addingTimeInterval(dentro))
        return Quedada(id: id, propuestaId: "P1",
                       otro: Ficha(rol: "Diseñadora sénior", nivel: "Senior", ciudad: "Madrid", sector: "Fintech", distanciaKm: nil),
                       locales: [local], local: local, hora: hora, propuestaPorMi: nil, estado: estado,
                       yoLlegado: false, otroLlegado: false, otroNiToken: nil, pregunta: "¿Qué te trajo aquí?", aCiegas: aCiegas)
    }

    private func servicio(_ centro: CentroFalso) -> Recordatorios {
        Recordatorios(centro: centro, ahora: { [ahora] in ahora }, zona: madrid)
    }

    @Test func unaHoraAntesYSinDatosDelOtro() throws {
        let q = quedada()
        let a = try #require(Recordatorios.aviso(para: q, ahora: ahora, zona: madrid))
        let inicio = try #require(Formato.fecha(q.hora))
        #expect(a.fecha == inicio.addingTimeInterval(-3600))
        #expect(a.id == "kith.recordatorio.Q1")
        let f = DateFormatter()
        f.timeZone = madrid
        f.dateFormat = "HH:mm"
        #expect(a.cuerpo == "Tu café a ciegas en Café Pepe a las \(f.string(from: inicio))")
        for dato in ["Diseñadora", "Senior", "Fintech", "Madrid", "¿Qué te trajo"] {
            #expect(!a.cuerpo.contains(dato) && !a.titulo.contains(dato))
        }
    }

    @Test func cafeDirectoNoEsACiegas() throws {
        let a = try #require(Recordatorios.aviso(para: quedada(aCiegas: false), ahora: ahora, zona: madrid))
        #expect(a.cuerpo.hasPrefix("Tu café en Café Pepe"))
    }

    @Test func menosDeUnaHoraAvisaAlMinutoYCasiYaNoAvisa() throws {
        let pronto = try #require(Recordatorios.aviso(para: quedada(dentro: 30 * 60), ahora: ahora, zona: madrid))
        #expect(pronto.fecha == ahora.addingTimeInterval(60))
        #expect(Recordatorios.aviso(para: quedada(dentro: 4 * 60), ahora: ahora, zona: madrid) == nil)
        #expect(Recordatorios.aviso(para: quedada(dentro: -600), ahora: ahora, zona: madrid) == nil)
    }

    @Test func soloConfirmadasConSitioYHora() {
        for estado in [EstadoQuedada.eligiendo, .propuesta, .llegado, .conectados, .cancelada] {
            #expect(Recordatorios.aviso(para: quedada(estado: estado), ahora: ahora) == nil)
        }
        var sinSitio = quedada()
        sinSitio.local = nil
        #expect(Recordatorios.aviso(para: sinSitio, ahora: ahora) == nil)
    }

    @Test func idempotentePorQuedadaYSeQuitaAlCancelar() async {
        let centro = CentroFalso()
        centro.pendientePermiso = false
        let r = servicio(centro)
        await r.sincronizar([quedada("Q1"), quedada("Q2", estado: .propuesta)])
        await r.sincronizar(quedada("Q1", dentro: 5 * 3600))
        #expect(Array(centro.pendientes.keys) == ["kith.recordatorio.Q1"])
        #expect(centro.pendientes["kith.recordatorio.Q1"]?.fecha == ahora.addingTimeInterval(4 * 3600))
        await r.sincronizar(quedada("Q1", estado: .cancelada))
        #expect(centro.pendientes.isEmpty)
    }

    @Test func permisoSoloCuandoLaPersonaLoPide() async {
        let centro = CentroFalso()
        let r = servicio(centro)
        await r.sincronizar(quedada(estado: .propuesta), pedirPermiso: true)
        #expect(centro.permisosPedidos == 0)
        // Sin "Avisarme", nunca salta la alerta del sistema ni se programa nada.
        await r.sincronizar(quedada())
        #expect(centro.permisosPedidos == 0 && centro.pendientes.isEmpty)
        await r.sincronizar(quedada(), pedirPermiso: true)
        await r.sincronizar(quedada(), pedirPermiso: true)
        #expect(centro.permisosPedidos == 1)
        #expect(centro.pendientes["kith.recordatorio.Q1"]?.quedadaId == "Q1")
    }

    @Test func sinPermisoNoProgramaNada() async {
        let centro = CentroFalso()
        centro.concede = false
        await servicio(centro).sincronizar(quedada(), pedirPermiso: true)
        #expect(centro.pendientes.isEmpty)
    }

    /// QA: tras sonar el aviso de 1 h, cada visita a Quedadas programaba otro "al minuto".
    @Test func noRepiteElAvisoAlVolverAAbrir() async {
        let centro = CentroFalso()
        centro.pendientePermiso = false // ya concedido: el permiso solo se pide con «Avisarme»
        var t = ahora
        let r = Recordatorios(centro: centro, ahora: { t }, zona: madrid)
        let q = quedada(dentro: 2 * 3600)
        await r.sincronizar([q])
        #expect(centro.vecesProgramado == 1)
        centro.entregar("kith.recordatorio.Q1")
        for minutos in [61.0, 70, 90, 110] {
            t = ahora.addingTimeInterval(minutos * 60)
            await r.sincronizar([q])
        }
        #expect(centro.vecesProgramado == 1)
        #expect(centro.pendientes.isEmpty)
        // Si cambian sitio u hora, sí hay aviso nuevo.
        t = ahora
        await r.sincronizar(quedada(dentro: 3 * 3600))
        #expect(centro.vecesProgramado == 2)
    }

    @Test func listaCompletaQuitaLasQueYaNoEstan() async {
        let centro = CentroFalso()
        centro.pendientePermiso = false // ya concedido: el permiso solo se pide con «Avisarme»
        let r = servicio(centro)
        await r.sincronizar([quedada("Q1"), quedada("Q2")])
        #expect(centro.pendientes.count == 2)
        await r.sincronizar([quedada("Q2")])
        #expect(Array(centro.pendientes.keys) == ["kith.recordatorio.Q2"])
        // El detalle (una sola quedada) no toca las demás.
        await r.sincronizar(quedada("Q3"))
        #expect(centro.pendientes.count == 2)
    }

    @Test func cerrarSesionOlvidaTodosLosAvisos() async {
        let centro = CentroFalso()
        centro.pendientePermiso = false // ya concedido: el permiso solo se pide con «Avisarme»
        let r = servicio(centro)
        await r.sincronizar([quedada("Q1"), quedada("Q2")])
        await r.olvidarTodo()
        #expect(centro.pendientes.isEmpty)
        // Al volver a entrar se programan de nuevo.
        await r.sincronizar([quedada("Q1")])
        #expect(centro.pendientes.count == 1)
    }

    // MARK: Valorar el café

    private func conexion(_ id: String = "C1", haceMin: TimeInterval = 0, servido: Bool? = nil) -> Conexion {
        Conexion(id: id, otra: PersonaRevelada(id: "R1", nombre: "Bruno Cid", fotoUrl: nil, puesto: "CTO", empresa: "Acme", ciudad: "Madrid"),
                 donde: "Café Pepe", cuando: ISO8601DateFormatter().string(from: ahora.addingTimeInterval(-haceMin * 60)),
                 pregunta: nil, servido: servido, origen: .quedada)
    }

    @Test func valorarUnaHoraDespuesSinDatosDelOtro() throws {
        let a = try #require(Recordatorios.avisoValoracion(para: conexion(), ahora: ahora))
        #expect(a.id == "kith.valorar.C1")
        #expect(a.fecha == ahora.addingTimeInterval(3600))
        #expect(a.datos == ["conexion": "C1"])
        for dato in ["Bruno", "CTO", "Acme", "Café Pepe"] { #expect(!a.cuerpo.contains(dato) && !a.titulo.contains(dato)) }
        // Si el café fue hace más de 1 h, al minuto; ya valorado, nada.
        #expect(Recordatorios.avisoValoracion(para: conexion(haceMin: 120), ahora: ahora)?.fecha == ahora.addingTimeInterval(60))
        #expect(Recordatorios.avisoValoracion(para: conexion(servido: true), ahora: ahora) == nil)
    }

    @Test func valorarNoPidePermisoYSeQuita() async {
        let centro = CentroFalso()
        let r = servicio(centro)
        await r.programarValoracion(conexion())
        #expect(centro.pendientes.isEmpty && centro.permisosPedidos == 0, "no interrumpe el revelado con la alerta del sistema")
        centro.pendientePermiso = false
        await r.programarValoracion(conexion())
        #expect(Array(centro.pendientes.keys) == ["kith.valorar.C1"])
        r.quitarValoracion("C1")
        #expect(centro.pendientes.isEmpty)
    }
}
