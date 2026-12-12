import Foundation
import Testing
@testable import Kith

struct AltaFrasesTests {
    private func opcion(_ texto: String, _ frase: String) -> OpcionAlta { .init(texto: texto, frase: frase, ejemplo: "") }

    @Test func unirConcretaConPreposicion() {
        #expect(Frases.unir("un cofundador técnico", detalle: "fintech B2B") == "un cofundador técnico en fintech B2B")
        #expect(Frases.unir("cambiar de sector", detalle: "a fintech") == "cambiar de sector a fintech")
        #expect(Frases.unir("mi primer cliente", detalle: "  ") == "mi primer cliente")
        #expect(Frases.unir("experiencia en ventas", detalle: "B2B para sanidad", coma: true) == "experiencia en ventas, B2B para sanidad")
    }

    @Test func listaPegaElDetalleALaPrimera() {
        let a = opcion("A", "un mentor"), b = opcion("B", "inversión para mi proyecto")
        #expect(Frases.lista(elegidas: [a, b], detalle: "en ventas") == ["un mentor en ventas", "inversión para mi proyecto"])
        #expect(Frases.lista(elegidas: [], detalle: "pasar de consultoría a producto en fintech") == ["pasar de consultoría a producto en fintech"])
        #expect(Frases.lista(elegidas: [], detalle: " ").isEmpty)
    }

    @Test func maximoTresOpciones() {
        let o = (1...4).map { opcion("\($0)", "f\($0)") }
        let r = o.reduce([OpcionAlta]()) { AltaModel.alternado($0, $1) }
        #expect(r.map(\.texto) == ["2", "3", "4"])
        #expect(AltaModel.alternado(r, o[1]).map(\.texto) == ["3", "4"])
    }

    @Test func reglaYPasos() {
        #expect(Frases.regla([]) == nil)
        #expect(Frases.regla(["Que vaya al grano", "Que sea breve y concreto"]) == "Que vaya al grano. Que sea breve y concreto.")
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        #expect(m.pasos == [.rol, .busca, .ofrece, .regla, .carta])
        #expect(m.segmentosLlenos == 1)
        #expect(!m.puedeSeguir)
        m.pedirNombre()
        #expect(m.paso == .nombre)
        #expect(m.segmentosLlenos == AltaModel.segmentos)
        m.retroceder()
        #expect(m.paso == .carta)
        #expect(!m.pasos.contains(.nombre))
    }

    @Test func losChipsSinAreaPidenAreaYLaMeten() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        let mentor = OpcionesAlta.busca.first { $0.texto == "Un mentor" }!
        let cambio = OpcionesAlta.busca.first { $0.texto == "Cambiar de sector" }!
        m.indice = 1
        m.alternar(mentor, en: .busca)
        #expect(m.necesitaArea)
        // El área es la pregunta siguiente, en su propia pantalla: busca ya deja seguir.
        #expect(m.puedeSeguir)
        #expect(m.pasos == [.rol, .busca, .area, .ofrece, .regla, .carta])
        m.avanzar()
        #expect(m.paso == .area)
        #expect(!m.puedeSeguir)
        m.buscaArea = "producto"
        #expect(m.puedeSeguir)
        #expect(m.busca == ["un mentor en producto"])
        m.alternar(cambio, en: .busca)
        m.buscaArea = "salud"
        #expect(m.busca == ["un mentor en salud", "cambiar de sector a salud"])
        let cofundador = OpcionesAlta.busca[0]
        m.buscaElegidas = []
        m.alternar(cofundador, en: .busca)
        #expect(!m.necesitaArea)
        #expect(!m.pasos.contains(.area))
    }

    @Test func laBarraNoCuentaElPasoDelArea() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        m.alternar(OpcionesAlta.busca.first { $0.texto == "Un mentor" }!, en: .busca)
        m.indice = 2  // área
        #expect(m.segmentosLlenos == 2)
        m.indice = 3  // ofrece
        #expect(m.segmentosLlenos == 3)
    }

    @Test func otroEnBuscaVaComoFraseYSeCortaEnDiezPalabras() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        m.indice = 1
        #expect(!m.puedeSeguir)
        m.buscaOtro = "  socios para abrir una cafetería en Lavapiés  "
        #expect(m.puedeSeguir)
        #expect(m.busca == ["socios para abrir una cafetería en Lavapiés"])
        #expect(m.resumenBusca == "socios para abrir una cafetería en Lavapiés")
        m.alternar(OpcionesAlta.busca[0], en: .busca)
        #expect(m.busca == ["un cofundador técnico", "socios para abrir una cafetería en Lavapiés"])
        #expect(AltaModel.recortarPalabras("uno dos tres cuatro cinco seis siete ocho nueve diez once doce") == "uno dos tres cuatro cinco seis siete ocho nueve diez")
        #expect(AltaModel.recortarPalabras("uno dos ") == "uno dos ")
    }

    @Test func borradorSeGuardaYSeRestaura() {
        let almacen = UserDefaults(suiteName: "kith.test.borrador")!
        almacen.removePersistentDomain(forName: "kith.test.borrador")
        let a = AltaModel(tieneSesion: false, usuario: nil, almacen: almacen)
        a.rol = "Fundador/a"
        a.buscaElegidas = [OpcionesAlta.busca[0]]
        a.buscaOtro = "socios para una cafetería"
        a.indice = 2
        let b = AltaModel(tieneSesion: false, usuario: nil, almacen: almacen)
        #expect(b.rol == "Fundador/a")
        #expect(b.buscaElegidas == [OpcionesAlta.busca[0]])
        #expect(b.buscaOtro == "socios para una cafetería")
        #expect(b.indice == 2)
        b.olvidarBorrador()
        #expect(BorradorAlta.leer(almacen) == nil)
    }

    /// Firmó con Apple y la app se cerró antes de enviar la carta: con sesión el borrador vuelve y va directo a la carta.
    @Test func conSesionElBorradorVuelveYVaALaCarta() {
        let almacen = UserDefaults(suiteName: "kith.test.borrador.sesion")!
        almacen.removePersistentDomain(forName: "kith.test.borrador.sesion")
        let a = AltaModel(tieneSesion: false, usuario: nil, almacen: almacen)
        a.rol = "CTO"
        a.ciudad = "Sevilla"
        a.buscaElegidas = [OpcionesAlta.busca[0]]
        a.ofreceElegidas = [OpcionesAlta.ofrece[0]]
        a.indice = 1
        let b = AltaModel(tieneSesion: true, usuario: nil, almacen: almacen)
        #expect(b.rol == "CTO")
        #expect(b.ciudad == "Sevilla")
        #expect(b.respuestasCompletas)
        #expect(b.paso == .carta)
        #expect(b.cartaAbierta)
        b.olvidarBorrador()
    }

    @Test func elNombreConAppleSeOlvidaAlVolverALaCarta() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        m.pedirNombre(apple: CredencialApple(user: "001.abc", nombre: "", email: nil, token: "t"))
        #expect(m.paso == .nombre)
        #expect(m.applePendiente != nil)
        m.retroceder()
        #expect(m.applePendiente == nil)
    }

    @Test func errorDelServidorVuelveAlPasoQueToca() {
        let m = AltaModel(tieneSesion: false, usuario: nil, persistir: false)
        #expect(m.paso(paraError: "Cuéntanos qué buscas ahora: …") == .busca)
        #expect(m.paso(paraError: "Cuéntanos en qué puedes ofrecer ayuda: …") == .ofrece)
        #expect(m.paso(paraError: "Error 500") == nil)
    }
}

struct OdometroTests {
    /// Al acabar la cuenta, cada columna enseña su cifra entera: ninguna se queda a medio rodar.
    @Test func alFinalCadaColumnaQuedaEntera() {
        for n in [7, 48, 199, 1238, 4999, 12_389] {
            let digitos = String(n).count
            for i in 0..<digitos {
                let potencia = pow(10, Double(digitos - 1 - i))
                let esperado = Double((n / Int(potencia)) % 10)
                #expect(OdometroView.posicion(valor: Double(n), potencia: potencia) == esperado, "n=\(n) columna \(i)")
            }
        }
    }

    /// Una columna solo rueda cuando la de su derecha pasa de 9 a 0.
    @Test func lasDecenasRuedanSoloAlLlevarse() {
        #expect(OdometroView.posicion(valor: 18.5, potencia: 10) == 1)
        #expect(OdometroView.posicion(valor: 19.5, potencia: 10) == 1.5)
        #expect(OdometroView.posicion(valor: 18.5, potencia: 1) == 8.5)
    }
}
