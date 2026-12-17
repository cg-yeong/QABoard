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

    /// 열려 있는 카드 입력 시트에 카드 한 장을 입력하고 추가한다.
    func addCard(question: String, answer: String) {
        type(question, into: AccessibilityID.CardEditor.questionField)
        type(answer, into: AccessibilityID.CardEditor.answerField)
        buttons[AccessibilityID.CardEditor.saveButton].tap()
    }

    /// Deck 상세에서 카드들을 차례로 추가하고 입력 시트를 닫는다.
    func addCards(_ cards: [(question: String, answer: String)]) {
        let countBefore = rows(withPrefix: AccessibilityID.DeckDetail.rowPrefix).count
        buttons[AccessibilityID.DeckDetail.addButton].tap()
        for card in cards {
            addCard(question: card.question, answer: card.answer)
        }
        buttons[AccessibilityID.CardEditor.closeButton].tap()
        let lastRow = rows(withPrefix: AccessibilityID.DeckDetail.rowPrefix).element(boundBy: countBefore + cards.count - 1)
        XCTAssertTrue(lastRow.waitForExistence(timeout: 5))
    }

    /// 접근성 ID로 찾은 입력칸을 눌러 글자를 입력한다.
    func type(_ text: String, into identifier: String) {
        let field = element(identifier)
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(text)
    }
}
