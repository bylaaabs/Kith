import XCTest

/// Cada pregunta del alta cabe en una pantalla (sin bajar para llegar al último chip ni al botón),
/// los chips no se mueven al elegirlos y la carta final llega cerrada y se abre al tocar el sello.
/// No necesita servidor: usa `-kithAltaIndice` (solo DEBUG) para saltar a cada paso con respuestas de muestra.
/// Capturas en `KITH_CAPTURAS` (pásalo como `TEST_RUNNER_KITH_CAPTURAS`), o en la carpeta temporal.
final class AltaPantallasUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private var carpeta: String {
        ProcessInfo.processInfo.environment["KITH_CAPTURAS"] ?? NSTemporaryDirectory() + "kith-capturas"
    }

    /// (índice, título, último chip de la pantalla, botón de seguir)
    private let pasos: [(Int, String, String, String)] = [
        (0, "¿A qué te dedicas?", "Otra", "Esto soy"),
        (1, "¿Qué buscas ahora?", "Otro", "Esto busco"),
        (2, "¿De qué área?", "Otra", "Esta es mi área"),
        (3, "¿En qué te piden consejo?", "Empezar de cero", "Esto aporto"),
        (4, "Si te escribe alguien que no conoces, ¿qué te gusta?", "Mejor por escrito que por llamada", "Ver mi carta"),
    ]

    @MainActor
    func testCadaPreguntaCabeEnUnaPantalla() throws {
        for (indice, titulo, ultimo, boton) in pasos {
            let app = abrir(en: indice)
            XCTAssertTrue(app.staticTexts[titulo].waitForExistence(timeout: 20), "no sale \(titulo)")
            sleep(1)
            let chip = app.buttons[ultimo].firstMatch
            let seguir = app.buttons[boton].firstMatch
            XCTAssertTrue(chip.isHittable, "\(titulo): el último chip queda fuera de la pantalla")
            XCTAssertTrue(seguir.exists, "\(titulo): no está el botón \(boton)")
            XCTAssertLessThanOrEqual(chip.frame.maxY, seguir.frame.minY, "\(titulo): el último chip queda debajo del botón")
            captura(app, "alta-\(indice)")
            app.terminate()
        }
    }

    @MainActor
    func testLosChipsNoSeMuevenAlElegirlos() throws {
        let app = abrir(en: 0)
        XCTAssertTrue(app.staticTexts["¿A qué te dedicas?"].waitForExistence(timeout: 20))
        sleep(1)
        let nombres = ["Fundador/a", "Product manager", "Ingeniero/a", "Diseñador/a", "Inversor/a", "Estudiante"]
        let antes = nombres.map { app.buttons[$0].frame }
        app.buttons["Diseñador/a"].tap()
        sleep(1)
        app.buttons["Fundador/a"].tap()
        sleep(1)
        let despues = nombres.map { app.buttons[$0].frame }
        XCTAssertEqual(antes, despues, "algún chip ha cambiado de tamaño o de sitio al elegirlo")
    }

    @MainActor
    func testOtroEnBuscaSeCortaEnDiezPalabras() throws {
        let app = abrir(en: 1)
        XCTAssertTrue(app.staticTexts["¿Qué buscas ahora?"].waitForExistence(timeout: 20))
        sleep(1)
        app.buttons["Otro"].tap()
        let campo = app.textFields["socios para abrir una cafetería"].firstMatch
        XCTAssertTrue(campo.waitForExistence(timeout: 5))
        campo.tap()
        campo.typeText("uno dos tres cuatro cinco seis siete ocho nueve diez once doce")
        let valor = ((campo.value as? String) ?? "").trimmingCharacters(in: .whitespaces)
        XCTAssertEqual(valor, "uno dos tres cuatro cinco seis siete ocho nueve diez", "pasada la décima palabra se sigue escribiendo")
        captura(app, "alta-1-otro")
    }

    @MainActor
    func testLaCartaLlegaCerradaYSeAbre() throws {
        let app = abrir(en: 5)
        XCTAssertTrue(app.staticTexts["Abre tu carta."].waitForExistence(timeout: 20))
        sleep(1)
        XCTAssertFalse(app.buttons["Entrar con la demo"].isHittable, "los botones de firmar salen antes de abrir la carta")
        captura(app, "alta-5-cerrada")
        app.buttons["Abrir tu carta"].tap()
        usleep(450_000)
        captura(app, "alta-5-abriendo")
        sleep(2)
        captura(app, "alta-5-a-los-2s")
        XCTAssertTrue(app.staticTexts["Esta es tu carta."].waitForExistence(timeout: 5))
        captura(app, "alta-5-abierta")
        // Con la carta abierta, la demo lleva al nombre.
        let demo = app.buttons["Entrar con la demo"]
        XCTAssertTrue(demo.waitForExistence(timeout: 5), "no aparece Entrar con la demo al abrir la carta")
        demo.tap()
        XCTAssertTrue(app.staticTexts["¿Cómo te llamas?"].waitForExistence(timeout: 8), "Entrar con la demo no lleva al nombre")
    }

    @MainActor
    private func abrir(en indice: Int) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-kith.paso", "alta", "-kithAltaIndice", "\(indice)", "-kithSinBorrador"]
        app.launch()
        return app
    }

    private func captura(_ app: XCUIApplication, _ nombre: String) {
        let s = app.screenshot()
        try? FileManager.default.createDirectory(atPath: carpeta, withIntermediateDirectories: true)
        try? s.pngRepresentation.write(to: URL(fileURLWithPath: "\(carpeta)/\(nombre).png"))
        let a = XCTAttachment(screenshot: s)
        a.name = nombre
        a.lifetime = .keepAlways
        add(a)
    }
}
