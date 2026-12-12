import XCTest

/// Sin servidor la app no cae a datos de ejemplo: enseña el aviso con Reintentar y el acceso a Yo › Servidor.
final class QuedadaSinServidorUITests: XCTestCase {
    /// Puerto cerrado: el servidor nunca responde.
    private let sinServidor = ["-kith.serverURL", "http://127.0.0.1:9"]

    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testSinServidorMuestraAvisoYNingunaPersona() {
        let app = XCUIApplication()
        app.launchArguments = sinServidor + ["-kith.paso", "listo"]
        app.launch()

        XCTAssertTrue(app.staticTexts["No hay conexión con el servidor"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["Reintentar"].exists)
        XCTAssertTrue(app.buttons["Yo › Servidor"].exists)
        // Ni tarjetas de propuesta ni quedadas.
        XCTAssertFalse(app.buttons["Quiero conocerte"].exists)
        XCTAssertFalse(app.staticTexts["Esta semana"].exists)
        attach(app, "sin-servidor")

        // Reintentar sigue sin servidor y no cambia nada.
        app.buttons["Reintentar"].tap()
        XCTAssertTrue(app.staticTexts["No hay conexión con el servidor"].waitForExistence(timeout: 8))

        // Acceso a Yo › Servidor.
        app.buttons["Yo › Servidor"].tap()
        XCTAssertTrue(app.buttons["Probar"].waitForExistence(timeout: 5))
        attach(app, "yo-servidor")
    }

    @MainActor
    private func attach(_ app: XCUIApplication, _ nombre: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = nombre
        a.lifetime = .keepAlways
        add(a)
    }
}
