import XCTest

/// Cada pregunta del alta cabe en una pantalla (sin bajar para llegar al último chip ni al botón),
/// los chips no se mueven al elegirlos y la carta final se abre sola al validar los datos.
/// No necesita servidor: usa `-kithAltaIndice` (solo DEBUG) para saltar a cada paso con respuestas de muestra.
/// Capturas en `KITH_CAPTURAS` (pásalo como `TEST_RUNNER_KITH_CAPTURAS`), o en la carpeta temporal.
final class AltaPantallasUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private var carpeta: String {
        ProcessInfo.processInfo.environment["KITH_CAPTURAS"] ?? NSTemporaryDirectory() + "kith-capturas"
    }

    /// (índice, título, último chip de la pantalla, botón de seguir)
    private let pasos: [(Int, String, String, String?)] = [
        (0, "¿A qué te dedicas?", "Estudiante", nil),
        (1, "¿Qué buscas ahora?", "Otro", "Esto busco"),
        (2, "¿De qué área?", "Otra", nil),
        (3, "¿En qué te piden consejo?", "Empezar de cero", "Esto aporto"),
        (4, "Si te escribe alguien que no conoces, ¿qué te gusta?", "Mejor por escrito que por llamada", nil),
    ]

    @MainActor
    func testCadaPreguntaCabeEnUnaPantalla() throws {
        for (indice, titulo, ultimo, boton) in pasos {
            let app = abrir(en: indice)
            XCTAssertTrue(app.staticTexts[titulo].waitForExistence(timeout: 20), "no sale \(titulo)")
            sleep(1)
            let chip = app.buttons[ultimo].firstMatch
            XCTAssertTrue(chip.isHittable, "\(titulo): el último chip queda fuera de la pantalla")
            if let boton {
                let seguir = app.buttons[boton].firstMatch
                XCTAssertTrue(seguir.isHittable, "No se puede tocar \(boton)")
                XCTAssertLessThanOrEqual(chip.frame.maxY, seguir.frame.minY)
            }
            captura(app, "alta-\(indice)")
            app.terminate()
        }
    }

    @MainActor
    func testLosChipsNoSeMuevenAlElegirlos() throws {
        // Solo las preguntas múltiples mantienen los chips en pantalla al tocarlos.
        let app = abrir(en: 3)
        XCTAssertTrue(app.staticTexts["¿En qué te piden consejo?"].waitForExistence(timeout: 20))
        let nombres = ["Producto y diseño", "Ventas y primeros clientes", "Código e ingeniería"]
        for nombre in nombres { XCTAssertTrue(app.buttons[nombre].isHittable) }
        let antes = nombres.map { app.buttons[$0].frame }
        app.buttons[nombres[1]].tap()
        sleep(1)
        app.buttons[nombres[2]].tap()
        sleep(1)
        let despues = nombres.map { app.buttons[$0].frame }
        // Medio punto de margen: el diseño redondea a fracciones de píxel (232,33332 frente a 232,33333).
        for (a, d) in zip(antes, despues) {
            for (x, y) in [(a.minX, d.minX), (a.minY, d.minY), (a.width, d.width), (a.height, d.height)] {
                XCTAssertEqual(x, y, accuracy: 0.5, "algún chip ha cambiado de tamaño o de sitio al elegirlo")
            }
        }
    }

    @MainActor
    func testOtroEnBuscaSeCortaEnDiezPalabras() throws {
        let app = abrir(en: 1)
        XCTAssertTrue(app.staticTexts["¿Qué buscas ahora?"].waitForExistence(timeout: 20))
        sleep(1)
        app.buttons["Otro"].tap()
        let campo = app.textFields.element(boundBy: 0)
        XCTAssertTrue(campo.waitForExistence(timeout: 5))
        campo.tap()
        campo.typeText("uno dos tres cuatro cinco seis siete ocho nueve diez once doce")
        let valor = ((campo.value as? String) ?? "").trimmingCharacters(in: .whitespaces)
        XCTAssertEqual(valor, "uno dos tres cuatro cinco seis siete ocho nueve diez", "pasada la décima palabra se sigue escribiendo")
        captura(app, "alta-1-otro")
    }

    @MainActor
    func testLaCartaSeAbreSolaDespuesDelCorreo() throws {
        // El perfil de muestra incluye área y nombre. El correo empieza vacío.
        let app = abrir(en: 5)
        XCTAssertTrue(app.staticTexts["¿Cómo te llamas?"].waitForExistence(timeout: 20))
        let correo = app.textFields.element(boundBy: 1)
        let ver = app.buttons["Ver mi carta"]
        XCTAssertTrue(ver.waitForExistence(timeout: 5))
        XCTAssertFalse(ver.isEnabled)
        captura(app, "alta-5-datos")
        correo.tap()
        correo.typeText("prueba@example.com")
        XCTAssertTrue(ver.wait(for: \.isEnabled, toEqual: true, timeout: 3))
        ver.tap()
        XCTAssertTrue(app.staticTexts["Esta es tu carta."].waitForExistence(timeout: 5))
        let demo = app.buttons["Entrar con la demo"]
        XCTAssertTrue(demo.wait(for: \.isHittable, toEqual: true, timeout: 6))
        XCTAssertFalse(app.buttons["Abrir tu carta"].exists)
        captura(app, "alta-6-firma")
    }

    @MainActor
    private func abrir(en indice: Int) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-kith.paso", "alta", "-kithAltaIndice", "\(indice)", "-kithSinBorrador"]
        app.launch()
        return app
    }

    @MainActor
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
