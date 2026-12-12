import XCTest

/// Reproduce lo que vio Antonio: sin servidor, la app cae en demo, guarda una sesión de demo
/// y en "¿Dónde os veis?" el botón Proponer no avanza.
final class QuedadaSinServidorUITests: XCTestCase {
    /// Puerto cerrado: el servidor nunca responde.
    private let sinServidor = ["-kith.serverURL", "http://127.0.0.1:9"]

    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testProponerSitioYHoraSinServidorAvanza() {
        // 1. Alta sin servidor: entra como persona de demo (se guarda la sesión en el Llavero).
        let alta = XCUIApplication()
        alta.launchArguments = sinServidor + ["-kith.paso", "bienvenida", "-kith.demoMode", "NO"]
        alta.launch()
        let entrar = alta.buttons["Entrar como persona de demo"]
        XCTAssertTrue(entrar.waitForExistence(timeout: 10))
        entrar.tap()
        sleep(2)
        alta.terminate()

        // 2. Con esa sesión, abre "¿Dónde os veis?" y propone sitio y hora.
        let app = XCUIApplication()
        app.launchArguments = sinServidor + ["-kithPantalla", "quedada-elegir"]
        app.launch()
        XCTAssertTrue(app.staticTexts["¿Dónde os veis?"].waitForExistence(timeout: 10))
        let proponer = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Proponer'")).firstMatch
        for _ in 0..<6 where !proponer.isHittable { app.swipeUp() }
        attach(app, "antes-de-proponer")
        proponer.tap()

        // 3. Debe pasar a confirmada; no puede salir la alerta de error.
        let alerta = app.alerts["Algo ha fallado"]
        let avanza = app.buttons["Añadir al Calendario"]
        _ = avanza.waitForExistence(timeout: 8) || alerta.waitForExistence(timeout: 1)
        attach(app, "despues-de-proponer")
        XCTAssertFalse(alerta.exists, "Alerta: \(alerta.staticTexts.allElementsBoundByIndex.map(\.label))")
        XCTAssertTrue(avanza.exists, "No ha pasado a «Confirmada»")
    }

    @MainActor
    private func attach(_ app: XCUIApplication, _ nombre: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = nombre
        a.lifetime = .keepAlways
        add(a)
    }
}
