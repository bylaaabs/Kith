import EventKit
import Foundation
import Testing
@testable import Kith

struct ContractDecodingTests {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try KithJSON.decoder().decode(type, from: Data(json.utf8))
    }

    @Test func propuestasSemana() throws {
        let json = """
        { "semana": "2026-W50", "nadie_encaja": false, "propuestas": [{
            "id": "P1",
            "otro": { "rol": "Product Lead en logística", "nivel": "Senior", "ciudad": "Madrid", "sector": "Logística", "distancia_km": 1.2 },
            "porque_para_ti": "a", "porque_para_el_otro": "b", "pregunta": "¿c?",
            "citas": [{ "campo": "experiencia", "texto": "4 años" }],
            "estado": "match", "quedada_id": "Q1", "semana": "2026-W50" }] }
        """
        let s = try decode(PropuestasSemana.self, json)
        #expect(s.nadieEncaja == false)
        let p = try #require(s.propuestas.first)
        #expect(p.otro.distanciaKm == 1.2)
        #expect(p.porqueParaElOtro == "b")
        #expect(p.estado == .match)
        #expect(p.quedadaId == "Q1")
        #expect(p.citas.first?.campo == "experiencia")
    }

    @Test func quedadaConLocales() throws {
        let json = """
        { "id": "Q1", "propuesta_id": "P1",
          "otro": { "rol": "r", "nivel": "Mid", "ciudad": "Madrid", "sector": "s" },
          "locales": [{ "id": "L1", "nombre": "Local A", "barrio": "Bilbao", "minutos_a": 6, "minutos_b": 7,
                        "patrocinado": true, "oferta": "-20 %", "lat": 40.4, "lon": -3.7 }],
          "estado": "llegado", "yo_llegado": true, "otro_llegado": true, "otro_ni_token": "QUJD", "pregunta": "¿?" }
        """
        let q = try decode(Quedada.self, json)
        #expect(q.estado == .llegado)
        #expect(q.otroNiToken == "QUJD")
        #expect(q.locales.first?.minutosB == 7)
        #expect(q.locales.first?.patrocinado == true)
        #expect(q.local == nil)
        #expect(q.otro.distanciaKm == nil)
    }

    @Test func quedadaSinSuMovil() throws {
        let base = """
        { "id": "Q2", "propuesta_id": "P2", "otro": { "rol": "", "nivel": "Mid", "ciudad": "Madrid", "sector": "s" },
          "locales": [], "estado": "llegado", "yo_llegado": true, "otro_llegado": false, "pregunta": "?"%@ }
        """
        let con = try decode(Quedada.self, base.replacingOccurrences(of: "%@", with: ", \"otro_sin_movil\": true"))
        #expect(con.sinSuMovil)
        let sin = try decode(Quedada.self, base.replacingOccurrences(of: "%@", with: ""))
        #expect(!sin.sinSuMovil, "un servidor antiguo sin el campo: se busca su iPhone")
    }

    @Test func redLocalDenegada() {
        #expect(PeerLink.esPermisoDenegado(NSError(domain: "NSNetServicesErrorDomain", code: -72008)))
        #expect(PeerLink.esPermisoDenegado(NSError(domain: "x", code: 0, userInfo: ["NSNetServicesErrorCode": -65570])))
        #expect(!PeerLink.esPermisoDenegado(NSError(domain: "x", code: -72004)))
    }

    @Test func tapYConexion() throws {
        let json = """
        { "estado": "conectados", "conexion": { "id": "C1",
          "otra": { "id": "R112", "nombre": "Persona Revelada", "puesto": "Puesto", "empresa": "Empresa", "ciudad": "Madrid" },
          "donde": "Local A", "cuando": "2026-12-12T10:00:00Z", "origen": "quedada" } }
        """
        let r = try decode(RespuestaTap.self, json)
        #expect(r.estado == .conectados)
        #expect(r.conexion?.otra.nombre == "Persona Revelada")
        #expect(r.conexion?.servido == nil)
        #expect(r.conexion?.origen == .quedada)
    }

    @Test func sesionYUsuario() throws {
        let json = """
        { "token": "t", "usuario": { "id": "R007", "nombre": "Nombre", "puesto": "Puesto", "empresa": "Empresa", "ciudad": "Madrid",
          "busca": ["a"], "ofrece": ["b"], "regla": "c", "nova_importado": true } }
        """
        let s = try decode(Sesion.self, json)
        #expect(s.usuario.novaImportado)
        #expect(s.usuario.fotoUrl == nil)
    }

    @Test func eventoNulo() throws {
        #expect(try decode(Evento?.self, "null") == nil)
        let e = try decode(Evento?.self, #"{ "id": "E1", "nombre": "Hack", "lugar": "Nova", "asistentes": 38 }"#)
        #expect(e?.asistentes == 38)
        #expect(e?.radioM == nil)
    }

    @Test func eventoConGeocerca() throws {
        let e = try decode(Evento.self, #"{ "id": "E1", "nombre": "Hack", "lugar": "Nova", "asistentes": 38, "lat": 40.459, "lon": -3.7, "radio_m": 250 }"#)
        #expect(e.radioM == 250)
        #expect(Geocerca.dentro(de: e, lat: 40.4595, lon: -3.7005))
        #expect(!Geocerca.dentro(de: e, lat: 40.47, lon: -3.7))
        let sinGeo = Evento(id: "E2", nombre: "x", lugar: "y", asistentes: 1)
        #expect(!Geocerca.dentro(de: sinGeo, lat: 40.459, lon: -3.7))
    }

    @Test func propuestaConEncajeYAportes() throws {
        let json = """
        { "id": "P1", "otro": { "rol": "r", "nivel": "Senior", "ciudad": "Madrid", "sector": "s" },
          "porque_para_ti": "a", "porque_para_el_otro": "b", "pregunta": "¿c?", "citas": [], "estado": "pendiente", "semana": "2026-W50",
          "encaje_para_ti": 90, "encaje_para_el_otro": 60, "te_aporta": ["Mentoría", "Producto"], "le_aportas": ["Diseño y UX"] }
        """
        let p = try decode(Propuesta.self, json)
        #expect(p.encajeParaTi == 90 && p.encajeParaElOtro == 60)
        #expect(p.teAporta == ["Mentoría", "Producto"] && p.leAportas == ["Diseño y UX"])
        #expect(p.encajeMutuo == 72)
        let viejo = try decode(Propuesta.self, #"{ "id": "P2", "otro": { "rol": "r", "nivel": "", "ciudad": "", "sector": "" }, "porque_para_ti": "a", "porque_para_el_otro": "b", "pregunta": "c", "citas": [], "estado": "pendiente", "semana": "w" }"#)
        #expect(viejo.encajeMutuo == nil && viejo.teAporta == nil)
    }

    @Test func cuentaAtrasHastaElLunes() {
        let cal = Calendar(identifier: .iso8601)
        let sabado = cal.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 12))!
        let lunes = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 9))!
        let domingo = cal.date(from: DateComponents(year: 2026, month: 12, day: 13, hour: 9))!
        #expect(Tirada.diasHastaLunes(desde: sabado, calendario: cal) == 2)
        #expect(Tirada.diasHastaLunes(desde: domingo, calendario: cal) == 1)
        #expect(Tirada.diasHastaLunes(desde: lunes, calendario: cal) == 7)
    }

    @Test func iconoDeAporte() {
        #expect(AporteChip.icono("Mentoría") == "graduationcap")
        #expect(AporteChip.icono("Logística") == "shippingbox")
        #expect(AporteChip.icono("Algo raro") == "sparkle")
    }

    @Test func peticionesEnSnakeCase() throws {
        struct In: Encodable { let personaId: String; let niToken: String?; let localId: String }
        let data = try KithJSON.encoder().encode(In(personaId: "R007", niToken: "x", localId: "L1"))
        let s = String(decoding: data, as: UTF8.self)
        #expect(s.contains("\"persona_id\""))
        #expect(s.contains("\"ni_token\""))
        #expect(s.contains("\"local_id\""))
    }
}

struct ShakeDetectorTests {
    @Test func tresPicosRapidosSonUnAgitado() {
        var d = ShakeDetector()
        var fired = false
        for (i, t) in [0.0, 0.1, 0.2, 0.3, 0.4, 0.5].enumerated() {
            fired = d.add(magnitude: i.isMultiple(of: 2) ? 2.5 : 0.2, at: t) || fired
        }
        #expect(fired)
    }

    @Test func movimientoSuaveNoDispara() {
        var d = ShakeDetector()
        var fired = false
        for i in 0..<100 { fired = d.add(magnitude: 0.6, at: Double(i) * 0.02) || fired }
        #expect(!fired)
    }

    @Test func picosSeparadosNoDisparan() {
        var d = ShakeDetector()
        var fired = false
        for t in stride(from: 0.0, to: 6.0, by: 1.0) {
            fired = d.add(magnitude: 2.5, at: t) || fired
            fired = d.add(magnitude: 0.1, at: t + 0.05) || fired
        }
        #expect(!fired)
    }

    @Test func esperaEntreAgitados() {
        var d = ShakeDetector()
        func burst(_ start: Double) -> Bool {
            var f = false
            for k in 0..<4 {
                f = d.add(magnitude: 2.5, at: start + Double(k) * 0.1) || f
                f = d.add(magnitude: 0.1, at: start + Double(k) * 0.1 + 0.05) || f
            }
            return f
        }
        #expect(burst(0))
        #expect(!burst(0.6))      // dentro de la pausa
        #expect(burst(3))
    }

    /// Serie a 50 Hz: `f(t)` en g durante `segundos`.
    private func serie(_ segundos: Double, _ f: (Double) -> Double) -> Bool {
        var d = ShakeDetector()
        var fired = false
        for i in 0..<Int(segundos * 50) {
            let t = Double(i) / 50
            fired = d.add(magnitude: f(t), at: t) || fired
        }
        return fired
    }

    @Test func sacudidaNormalDispara() {
        // ~4 Hz, picos de 1,8 g: |sin| da dos picos por ciclo.
        #expect(serie(1.0) { 0.1 + 1.7 * abs(sin(2 * .pi * 2 * $0)) })
    }

    @Test func sacudidaSuaveDe1_5gDispara() {
        #expect(serie(1.2) { 0.05 + 1.5 * abs(sin(2 * .pi * 1.8 * $0)) })
    }

    @Test func golpeEnLaMesaNoDispara() {
        // Pico fuerte y rebote muy rápido que se apaga (muestras cada 20 ms).
        let golpe: [Double] = [0.05, 3.2, 0.5, 2.1, 0.3, 1.5, 0.2, 0.9, 0.1, 0.4, 0.05, 0.05]
        var d = ShakeDetector()
        var fired = false
        for (i, m) in golpe.enumerated() { fired = d.add(magnitude: m, at: Double(i) * 0.02) || fired }
        #expect(!fired)
    }

    @Test func andarNoDispara() {
        // Pasos a 2 Hz, aceleración del usuario de hasta ~0,7 g.
        #expect(!serie(5) { 0.15 + 0.55 * abs(sin(2 * .pi * 1 * $0)) })
    }

    @Test func vibracionRapidaSinBajarNoCuenta() {
        // Señal pegada por encima del umbral: sin histéresis contaría muchos picos.
        #expect(!serie(1) { 1.6 + 0.2 * sin(2 * .pi * 10 * $0) })
    }
}

struct TapDetectorTests {
    private func run(_ samples: [Float?]) -> [Bool] {
        var d = TapDetector()
        return samples.map { d.update(distance: $0) }
    }

    @Test func necesitaDosLecturasCerca() {
        #expect(run([0.5, 0.05, 0.04]) == [false, false, true])
    }

    @Test func unaLecturaLejosReinicia() {
        #expect(run([0.05, 0.3, 0.05, nil, 0.05]) == [false, false, false, false, false])
    }

    @Test func lecturasPegadasDeUWBDisparan() {
        // Con UWB a pocos centímetros la distancia se queda en 0,15-0,2 m y se repite.
        #expect(run([0.6, 0.18, 0.18]) == [false, false, true])
    }

    @Test func perderAlOtroPegadoEsTap() {
        var d = TapDetector()
        _ = d.update(distance: 0.25)
        let pegado = d.objectLost()
        #expect(pegado)
        var lejos = TapDetector()
        _ = lejos.update(distance: 1.2)
        let perdidoLejos = lejos.objectLost()
        #expect(!perdidoLejos)
    }

    @Test func nombreMultipeerSiempreValido() {
        #expect(PeerLink.displayName(for: "") == "kith-anon")
        #expect(PeerLink.displayName(for: "R001") == "kith-R001")
        let largo = PeerLink.displayName(for: String(repeating: "ñ😀a", count: 40))
        #expect(largo.utf8.count <= 63 && !largo.isEmpty)
    }

    @Test func tapManualSinUWB() {
        #expect(TapDetector.manualTap(peerConnected: true, confirmed: true))
        #expect(!TapDetector.manualTap(peerConnected: false, confirmed: true))
    }

    @Test func flechaYTexto() {
        #expect(abs(Bearing.arrowAngle(x: 0, y: 0, z: -1)) < 0.001)
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: 1, y: 0, z: 0)) == "a tu derecha")
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: -1, y: 0, z: 0)) == "a tu izquierda")
        #expect(Bearing.text(angle: Bearing.arrowAngle(x: 0, y: 0, z: 1)) == "detrás de ti")
    }
}

/// Quedada genérica para las pruebas: no es un dato de la app.
private func quedadaDePrueba(estado: EstadoQuedada = .confirmada) -> Quedada {
    Quedada(id: "Q-T1", propuestaId: "P-T1", otro: Ficha(rol: "Rol", nivel: "Nivel", ciudad: "Ciudad", sector: "Sector", distanciaKm: nil),
            locales: [], local: Local(id: "L-T1", nombre: "Local A", barrio: "Barrio", minutosA: 5, minutosB: 5, patrocinado: false,
                                     oferta: nil, fotoUrl: nil, lat: 40.0, lon: -3.0),
            hora: "2026-12-13T09:00:00Z", propuestaPorMi: true, estado: estado, yoLlegado: false, otroLlegado: false,
            otroNiToken: nil, pregunta: "¿Pregunta?")
}

struct QuedadaTests {
    @Test func cuentaAtrasHumana() {
        let ahora = Date(timeIntervalSince1970: 1_800_000_000)
        let iso = { (s: Double) in ISO8601DateFormatter().string(from: ahora.addingTimeInterval(s)) }
        #expect(Formato.cuentaAtras(iso(25 * 60), desde: ahora) == "en 25 min")
        #expect(Formato.cuentaAtras(iso(7 * 3600), desde: ahora) == "en 7 h")
        #expect(Formato.cuentaAtras(iso(30 * 3600), desde: ahora) == "en 1 día")
        #expect(Formato.cuentaAtras(iso(-60), desde: ahora) == "ahora")
    }

    @Test func calendarioHoyMientrasNoPaseLaHora() {
        let ahora = Date(timeIntervalSince1970: 1_800_000_000)
        let iso = { (s: Double) in ISO8601DateFormatter().string(from: ahora.addingTimeInterval(s)) }
        #expect(Formato.aunNoHaPasado(iso(30 * 60), ahora: ahora))
        #expect(!Formato.aunNoHaPasado(iso(-60), ahora: ahora))
        #expect(!Formato.aunNoHaPasado(nil, ahora: ahora))
    }

    @Test func diaDelRevelado() {
        // El servidor manda el día suelto ("2026-12-13"): nunca debe salir crudo.
        #expect(Formato.dia("2026-12-13") == "13 dic")
        #expect(Formato.dia("2026-12-13T18:00:00Z") == "13 dic")
        #expect(Formato.dia("sin fecha") == "sin fecha")
    }

    @Test func pasoSegunEstado() {
        var q = quedadaDePrueba()
        #expect(PasoQuedada(q) == .confirmada)
        q.estado = .eligiendo
        #expect(PasoQuedada(q) == .sitio)
        q.estado = .conectados
        #expect(PasoQuedada(q) == .conectados)
    }

    @Test func eventoDeCalendarioSinNombre() throws {
        let q = quedadaDePrueba()
        let e = try #require(AccionesQuedada.evento(q, en: EKEventStore()))
        #expect(e.title == "Café a ciegas (Kith)")
        #expect(e.alarms?.first?.relativeOffset == -1800)
        #expect(e.structuredLocation?.geoLocation != nil)
        #expect(e.notes?.contains(q.pregunta) == true)
    }
}

struct FranjasTests {
    private let iso = ISO8601DateFormatter()
    /// Jueves 10 dic 2026, 9:00 en Madrid.
    private var jueves: Date { iso.date(from: "2026-12-10T08:00:00Z")! }

    @Test func normalizaYResume() {
        #expect(Franjas.todas.count == 6)
        #expect(Franjas.normalizar(["fin-tarde", "x", "lab-manana", "fin-tarde"]) == ["lab-manana", "fin-tarde"])
        #expect(Franjas.resumen(["lab-manana", "lab-tarde", "fin-comida"]) == "Entre semana: mañana y tarde · Fin de semana: comida")
        #expect(Franjas.resumen([]) == "Sin franjas")
    }

    @Test func horaComoElServidor() {
        // Mismos casos que server/api/api.test.ts.
        #expect(iso.string(from: Franjas.horaParaQuedada(["lab-tarde", "fin-manana"], ["fin-manana", "lab-tarde"], desde: jueves)) == "2026-12-10T17:00:00Z")
        #expect(iso.string(from: Franjas.horaParaQuedada(["fin-manana"], ["fin-manana", "lab-comida"], desde: jueves)) == "2026-12-12T09:00:00Z")
        #expect(iso.string(from: Franjas.horaParaQuedada(["lab-comida"], ["fin-tarde"], desde: jueves)) == "2026-12-10T12:30:00Z")
        #expect(iso.string(from: Franjas.horaParaQuedada([], [], desde: jueves)) == "2026-12-11T17:00:00Z")
        let casiLas10 = iso.date(from: "2026-12-10T08:30:00Z")!
        #expect(iso.string(from: Franjas.horaParaQuedada(["lab-manana"], ["lab-manana"], desde: casiLas10)) == "2026-12-11T09:00:00Z")
    }

    @Test func diaYHoraParaLaPropuesta() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Madrid")!
        #expect(Formato.diaYHora("2026-12-10T17:00:00Z", ahora: jueves, calendario: cal) == "hoy 18:00")
        #expect(Formato.diaYHora("2026-12-11T09:00:00Z", ahora: jueves, calendario: cal) == "mañana 10:00")
        #expect(Formato.diaYHora("2026-12-12T17:00:00Z", ahora: jueves, calendario: cal) == "sábado 18:00")
        #expect(Formato.diaYHora("2026-12-24T17:00:00Z", ahora: jueves, calendario: cal)?.hasPrefix("jueves, 24 dic") == true)
    }

    @Test func decodificaLosCamposNuevos() throws {
        let u = try KithJSON.decoder().decode(Usuario.self, from: Data("""
        { "id": "U1", "nombre": "A", "puesto": "", "empresa": "", "ciudad": "Madrid", "busca": [], "ofrece": [],
          "nova_importado": false, "disponibilidad": ["lab-tarde"] }
        """.utf8))
        #expect(u.disponibilidad == ["lab-tarde"])
        let viejo = try KithJSON.decoder().decode(Usuario.self, from: Data("""
        { "id": "U1", "nombre": "A", "puesto": "", "empresa": "", "ciudad": "Madrid", "busca": [], "ofrece": [], "nova_importado": false }
        """.utf8))
        #expect(viejo.disponibilidad == nil)
    }
}

@MainActor
struct SinServidorTests {
    /// Estado limpio (UserDefaults y Llavero) antes de cada prueba; puerto cerrado: el servidor nunca responde.
    private func modelo() -> AppModel {
        Keychain.delete("kith.token")
        let app = AppModel()
        app.serverURL = "http://127.0.0.1:9"
        return app
    }

    /// Quita la URL de prueba de UserDefaults (la app de pruebas comparte los del simulador).
    private func limpiar() { UserDefaults.standard.removeObject(forKey: "kith.serverURL") }

    @Test func sinServidorAvisaYNoInventaNada() async {
        let app = modelo()
        defer { limpiar() }
        let q: Quedada? = await app.intentar(reintentos: 0) { try await $0.quedada(id: "Q-1") }
        #expect(q == nil)
        #expect(app.sinServidor)
        #expect(app.errorMessage?.contains("No hay conexión con Kith") == true)
    }

    @Test func arrancarSinServidorMarcaElAviso() async {
        let app = modelo()
        defer { limpiar() }
        await app.arrancar()
        #expect(app.sinServidor)
        #expect(app.usuario == nil)
    }

    @Test func reintentarSigueSinServidor() async {
        let app = modelo()
        defer { limpiar() }
        app.sinServidor = true
        let volvio = await app.reprobarServidor(recargar: true, forzar: true)
        #expect(!volvio)
        #expect(app.sinServidor)
        #expect(app.recargas == 0)
    }

    @Test func guardarSesionVaAlLlavero() {
        let app = modelo()
        defer { limpiar() }
        app.guardarSesion(Sesion(token: "abc", usuario: Usuario(id: "U1", nombre: "A", puesto: "", empresa: "", ciudad: "", fotoUrl: nil,
                                                              busca: [], ofrece: [], regla: nil, novaImportado: false)))
        #expect(Keychain.read("kith.token") == "abc")
        Keychain.delete("kith.token")
    }

    @Test func saludoNoLlevaNombre() throws {
        let json = String(decoding: try JSONEncoder().encode(PeerHello(id: "R1", niToken: "x")), as: UTF8.self)
        #expect(!json.contains("nombre"))
    }
}

struct LatidoEncuentroTests {
    private func cerca(_ a: Double, _ b: Double, tol: Double = 0.001) -> Bool { abs(a - b) < tol }

    @Test func sinDistanciaNoLate() {
        #expect(LatidoEncuentro.latido(distancia: nil) == nil)
        #expect(LatidoEncuentro.latido(distancia: -1) == nil)
        #expect(LatidoEncuentro.latido(distancia: .nan) == nil)
        #expect(LatidoEncuentro.latido(distancia: .infinity) == nil)
    }

    @Test func lejosPulsoSuaveCadaDosSegundos() throws {
        let l = try #require(LatidoEncuentro.latido(distancia: 18))
        #expect(l.intervalo == 2.0)
        #expect(l.intensidad < 0.3)
    }

    @Test func extremosDelTramo() throws {
        let diez = try #require(LatidoEncuentro.latido(distancia: 10))
        #expect(cerca(diez.intervalo, 1.2))
        #expect(cerca(Double(diez.intensidad), 0.3))
        let caraACara = try #require(LatidoEncuentro.latido(distancia: 1.5))
        #expect(cerca(caraACara.intervalo, 0.4))
        #expect(cerca(Double(caraACara.intensidad), 0.8))
    }

    @Test func mitadDelTramo() throws {
        // 5,75 m es justo la mitad entre 10 y 1,5 m.
        let l = try #require(LatidoEncuentro.latido(distancia: 5.75))
        #expect(cerca(l.intervalo, 0.8))
        #expect(cerca(Double(l.intensidad), 0.55))
        #expect(cerca(Double(l.nitidez), 0.5))
    }

    @Test func cuantoMasCercaMasRapidoYMasFuerte() throws {
        let distancias: [Float] = [12, 10, 8, 6, 4, 2, 1.5, 0.5, 0.1]
        let latidos = try distancias.map { try #require(LatidoEncuentro.latido(distancia: $0)) }
        for (a, b) in zip(latidos, latidos.dropFirst()) {
            #expect(b.intervalo <= a.intervalo)
            #expect(b.intensidad >= a.intensidad)
        }
    }

    @Test func caraACaraSeQuedaEnElTope() {
        #expect(LatidoEncuentro.latido(distancia: 0.2) == LatidoEncuentro.latido(distancia: 1.5))
    }

    @Test func elReveladoEncajaEnSuVentana() {
        #expect(TiempoRevelado.pulsos == TiempoRevelado.pulsos.sorted())
        #expect(TiempoRevelado.nombre > (TiempoRevelado.pulsos.last ?? 0))
        #expect(TiempoRevelado.nombre + 6 * TiempoRevelado.escalon <= 1.6)
    }
}

struct TapTrasFalloTests {
    /// Tras un tap que no ha salido, con los iPhone aún pegados no vuelve a disparar hasta que se separan.
    @Test func esperaSeparacion() {
        var d = TapDetector()
        d.esperaSeparacion = true
        let pegados = [d.update(distance: 0.05), d.update(distance: 0.05), d.update(distance: 0.05), d.objectLost()]
        #expect(pegados == [false, false, false, false])
        let separados = [d.update(distance: 0.6), d.update(distance: 0.1), d.update(distance: 0.1)]
        #expect(separados == [false, false, true])
    }
}
