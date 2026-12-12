import XCTest

/// Sin servidor la app no cae a datos de ejemplo: enseña el aviso con "Probar otra vez".
final class QuedadaSinServidorUITests: XCTestCase {
    /// Puerto cerrado: el servidor nunca responde.
    private let sinServidor = ["-kith.serverURL", "http://127.0.0.1:9"]

    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testSinServidorMuestraAvisoYNingunaPersona() {
        let app = XCUIApplication()
        // Con sesión (sin ella la app vuelve a la bienvenida, que es lo correcto) y sin servidor.
        app.launchArguments = sinServidor + ["-kith.paso", "listo", "-kithTokenPrueba", "token-de-prueba"]
        app.launch()

        XCTAssertTrue(app.staticTexts["No hemos podido cargar tu café"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.buttons["Probar otra vez"].exists)
        // Ni tarjetas de propuesta ni quedadas.
        XCTAssertFalse(app.buttons["Aceptar el café"].exists)
        XCTAssertFalse(app.staticTexts["Esta semana"].exists)
        attach(app, "sin-servidor")

        // Probar otra vez sigue sin servidor y no cambia nada.
        app.buttons["Probar otra vez"].tap()
        XCTAssertTrue(app.staticTexts["No hemos podido cargar tu café"].waitForExistence(timeout: 8))
    }

    @MainActor
    private func attach(_ app: XCUIApplication, _ nombre: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = nombre
        a.lifetime = .keepAlways
        add(a)
    }
}
