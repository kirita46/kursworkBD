import XCTest

final class ScreenshotTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launch()
    }

    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testCaptureScreens() throws {
        sleep(3)
        snap("01_login")

        let login = app.textFields["Логин"]
        XCTAssertTrue(login.waitForExistence(timeout: 8), "Поле логина не найдено")
        login.tap()
        login.typeText("admin")

        let password = app.secureTextFields["Пароль"]
        XCTAssertTrue(password.exists, "Поле пароля не найдено")
        password.tap()
        password.typeText("password123")

        app.buttons["Войти"].tap()

        let dataTab = app.tabBars.buttons["Данные"]
        XCTAssertTrue(dataTab.waitForExistence(timeout: 15), "Вход не выполнен")
        sleep(2)
        snap("02_main_menu")

        dataTab.tap()
        let candidates = app.staticTexts["Кандидаты"]
        if candidates.waitForExistence(timeout: 8) {
            candidates.tap()
            sleep(3)
            snap("03_candidates")
        }

        app.tabBars.buttons["Аналитика"].tap()
        sleep(4)
        snap("04_analytics")

        app.tabBars.buttons["Документы"].tap()
        sleep(3)
        snap("05_documents")

        app.tabBars.buttons["Справка"].tap()
        sleep(2)
        snap("06_help")

        app.tabBars.buttons["Разное"].tap()
        sleep(2)
        snap("07_settings")
    }
}
