import XCTest

/// Alta entera por la demo (sin Apple): nombre, rol, busca, ofrece, regla y el sobre final, hasta ver propuestas.
/// Necesita el servidor local en el puerto 8796 (`PORT=8796 DEMO=1 node server/api/index.ts`).
final class AltaUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    /// Carpeta de capturas.
    private let carpeta = "/private/tmp/claude-502/s/248123077238/scratchpad/caps"

    @MainActor
    func testAltaPorLaDemoHastaLasPropuestas() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-kith.serverURL", "http://localhost:8796", "-kith.paso", "bienvenida"]
        app.launch()

        XCTAssertTrue(app.buttons["Entrar con la demo"].waitForExistence(timeout: 15))
        sleep(3)
        captura(app, "onb-01-bienvenida")
        app.buttons["Entrar con la demo"].tap()

        // Nombre
        let nombre = app.textFields.firstMatch
        XCTAssertTrue(nombre.waitForExistence(timeout: 5))
        sleep(1)
        captura(app, "onb-02-nombre")
        nombre.tap()
        nombre.typeText("Lucía Prado")
        app.buttons["Empezar"].tap()

        // Rol y ciudad
        XCTAssertTrue(app.staticTexts["¿A qué te dedicas?"].waitForExistence(timeout: 8))
        sleep(1)
        app.buttons["Product manager"].tap()
        captura(app, "onb-03-rol")
        app.buttons["Esto soy"].tap()

        // Busca
        XCTAssertTrue(app.staticTexts["¿Qué buscas ahora?"].waitForExistence(timeout: 5))
        sleep(1)
        XCTAssertFalse(app.buttons["Esto busco"].isEnabled)
        app.buttons["Un cofundador técnico"].tap()
        app.buttons["Mi primer cliente"].tap()
        captura(app, "onb-04-busca")
        app.buttons["Esto busco"].tap()

        // Ofrece
        XCTAssertTrue(app.staticTexts["¿En qué te piden consejo?"].waitForExistence(timeout: 5))
        sleep(1)
        app.buttons["Producto y diseño"].tap()
        let detalle = app.textFields.firstMatch
        detalle.tap()
        detalle.typeText("apps móviles de consumo")
        captura(app, "onb-05-ofrece")
        app.staticTexts["¿En qué te piden consejo?"].tap()
        app.buttons["Esto aporto"].tap()

        // Regla
        XCTAssertTrue(app.buttons["Que vaya al grano"].waitForExistence(timeout: 5))
        sleep(1)
        app.buttons["Que vaya al grano"].tap()
        captura(app, "onb-06-regla")
        app.buttons["Enviar mi carta"].tap()

        // Sobre final
        for (i, t) in [(1, 0.4), (2, 1.0), (3, 0.9), (4, 0.9), (5, 0.9)] {
            Thread.sleep(forTimeInterval: t)
            captura(app, "onb-07-sobre-\(i)")
        }
        // Propuestas
        XCTAssertTrue(app.tabBars.buttons["Propuestas"].waitForExistence(timeout: 40))
        sleep(2)
        captura(app, "onb-08-propuestas")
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
