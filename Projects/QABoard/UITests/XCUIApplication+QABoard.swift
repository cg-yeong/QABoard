import XCTest

/// 여러 UI 테스트가 함께 쓰는 조작과 조회
extension XCUIApplication {
    /// 메모리 전용 저장소로 앱을 띄운다.
    static func launchForUITesting() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [LaunchArgument.uiTesting]
        app.launch()
        return app
    }

    /// 종류와 관계없이 접근성 ID로 찾은 첫 요소
    func element(_ identifier: String) -> XCUIElement {
        descendants(matching: .any)[identifier].firstMatch
    }

    /// 접근성 ID가 `prefix`로 시작하는 요소들(목록의 행)
    func rows(withPrefix prefix: String) -> XCUIElementQuery {
        descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
    }

    /// Deck 목록에서 Deck을 하나 만든다.
    func createDeck(_ title: String) {
        let countBefore = rows(withPrefix: AccessibilityID.DeckList.rowPrefix).count
        buttons[AccessibilityID.DeckList.addButton].tap()
        let field = textFields[AccessibilityID.DeckEditor.titleField]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.typeText(title)
        buttons[AccessibilityID.DeckEditor.saveButton].tap()
        XCTAssertTrue(rows(withPrefix: AccessibilityID.DeckList.rowPrefix).element(boundBy: countBefore).waitForExistence(timeout: 5))
    }
}
