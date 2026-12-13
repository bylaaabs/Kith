import XCTest

/// Recorrido real de una cuenta nueva. Usar un simulador sin sesión previa
/// y el servidor de demo local en el puerto 8796.
final class AltaUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private var carpeta: String {
        ProcessInfo.processInfo.environment["KITH_CAPTURAS"] ?? NSTemporaryDirectory() + "kith-capturas"
    }

    @MainActor
    func testAltaPorLaDemoHastaLasPropuestas() throws {
        // Sin el servidor de demo en 8796 (`DEMO=1 PORT=8796 npm start`) no se puede recorrer: se salta, no falla.
        try XCTSkipUnless(servidorDemoResponde(), "arranca el servidor de demo en el puerto 8796")
        let app = XCUIApplication()
        app.launchArguments = ["-kith.serverURL", "http://localhost:8796", "-kith.paso", "bienvenida", "-kithSinBorrador"]
        app.launch()

        let sobre = app.buttons["bienvenida.abrir"].firstMatch
        XCTAssertTrue(sobre.waitForExistence(timeout: 15))
        XCTAssertTrue(sobre.wait(for: \.isHittable, toEqual: true, timeout: 6))
        captura(app, "onb-01-bienvenida")
        sobre.tap()

        // Rol y ciudad
        XCTAssertTrue(app.staticTexts["¿A qué te dedicas?"].waitForExistence(timeout: 8))
        sleep(1)
        captura(app, "onb-02-rol")
        app.buttons["Product manager"].tap()

        // Busca
        XCTAssertTrue(app.staticTexts["¿Qué buscas ahora?"].waitForExistence(timeout: 5))
        sleep(1)
        XCTAssertFalse(app.buttons["Esto busco"].isEnabled)
        app.buttons["Un cofundador técnico"].tap()
        app.buttons["Mi primer cliente"].tap()
        captura(app, "onb-03-busca")
        app.buttons["Esto busco"].tap()

        // Ofrece
        XCTAssertTrue(app.staticTexts["¿En qué te piden consejo?"].waitForExistence(timeout: 5))
        sleep(1)
        app.buttons["Producto y diseño"].tap()
        let detalle = app.textFields.firstMatch
        detalle.tap()
        detalle.typeText("apps móviles de consumo")
        captura(app, "onb-04-ofrece")
        app.staticTexts["¿En qué te piden consejo?"].tap()
        app.buttons["Esto aporto"].tap()

        // Regla
        XCTAssertTrue(app.buttons["Que vaya al grano"].waitForExistence(timeout: 5))
        sleep(1)
        captura(app, "onb-05-regla")
        app.buttons["Que vaya al grano"].tap()

        XCTAssertTrue(app.staticTexts["¿Cómo te llamas?"].waitForExistence(timeout: 5))
        let nombre = app.textFields.element(boundBy: 0)
        let correo = app.textFields.element(boundBy: 1)
        let ver = app.buttons["Ver mi carta"]
        XCTAssertTrue(ver.waitForExistence(timeout: 5))
        XCTAssertFalse(ver.isEnabled)
        nombre.tap()
        nombre.typeText("Lucía Prado")
        XCTAssertFalse(ver.isEnabled)
        correo.tap()
        correo.typeText("lucia")
        XCTAssertFalse(ver.isEnabled)
        correo.typeText("@example.com")
        XCTAssertTrue(ver.wait(for: \.isEnabled, toEqual: true, timeout: 3))
        captura(app, "onb-06-datos")
        ver.tap()

        XCTAssertTrue(app.staticTexts["Esta es tu carta."].waitForExistence(timeout: 5))
        let demo = app.buttons["Entrar con la demo"]
        XCTAssertTrue(demo.wait(for: \.isHittable, toEqual: true, timeout: 6))
        captura(app, "onb-07-firma")
        demo.tap()

        // Sobre final
        for (i, t) in [(1, 0.4), (2, 1.0), (3, 0.9), (4, 0.9), (5, 0.9)] {
            Thread.sleep(forTimeInterval: t)
            captura(app, "onb-08-sobre-\(i)")
        }
        // Propuestas
        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 40))
        sleep(2)
        captura(app, "onb-09-propuestas")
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

    /// En localhost, con el puerto cerrado la conexión se rechaza al momento.
    private func servidorDemoResponde() -> Bool {
        guard let url = URL(string: "http://localhost:8796/api/salud") else { return false }
        return (try? Data(contentsOf: url)) != nil
    }
}
