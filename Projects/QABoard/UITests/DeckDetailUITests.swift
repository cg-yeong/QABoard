import XCTest

/// Deck 상세(카드 목록)의 카드 추가·수정·삭제·순서 변경 흐름
final class DeckDetailUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = .launchForUITesting()
        app.createDeck("Vocab")
        app.rows(withPrefix: AccessibilityID.DeckList.rowPrefix).firstMatch.tap()
    }

    @MainActor
    func testOpeningDeckShowsEmptyState() {
        XCTAssertTrue(app.element(AccessibilityID.DeckDetail.emptyState).waitForExistence(timeout: 5))
        XCTAssertTrue(app.navigationBars["Vocab"].exists)
    }

    @MainActor
    func testAddingCardsInARow() {
        app.buttons[AccessibilityID.DeckDetail.addButton].tap()
        app.addCard(question: "apple", answer: "A")
        XCTAssertEqual(app.element(AccessibilityID.CardEditor.questionField).value as? String, "")
        app.addCard(question: "banana", answer: "B")
        XCTAssertTrue(app.element(AccessibilityID.CardEditor.addedCount).label.contains("2"))
        app.buttons[AccessibilityID.CardEditor.closeButton].tap()

        XCTAssertTrue(cardRows().element(boundBy: 1).waitForExistence(timeout: 5))
        XCTAssertEqual(cardQuestions(), ["apple", "banana"])
    }

    @MainActor
    func testSaveIsDisabledUntilBothFieldsAreFilled() {
        app.buttons[AccessibilityID.DeckDetail.addButton].tap()
        let save = app.buttons[AccessibilityID.CardEditor.saveButton]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)

        app.type("apple", into: AccessibilityID.CardEditor.questionField)
        XCTAssertFalse(save.isEnabled)

        app.type("A", into: AccessibilityID.CardEditor.answerField)
        XCTAssertTrue(save.isEnabled)
    }

    @MainActor
    func testEditingCard() {
        app.addCards([("apple", "A")])

        cardRows().firstMatch.tap()
        let question = app.element(AccessibilityID.CardEditor.questionField)
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        XCTAssertEqual(question.value as? String, "apple")
        app.type("s", into: AccessibilityID.CardEditor.questionField)
        app.buttons[AccessibilityID.CardEditor.saveButton].tap()

        XCTAssertTrue(app.staticTexts["apples"].waitForExistence(timeout: 5))
        XCTAssertEqual(cardQuestions(), ["apples"])
    }

    @MainActor
    func testDeletingCardBySwipe() {
        app.addCards([("apple", "A")])

        cardRows().firstMatch.swipeLeft()
        app.buttons[AccessibilityID.DeckDetail.deleteButton].tap()

        XCTAssertTrue(app.element(AccessibilityID.DeckDetail.emptyState).waitForExistence(timeout: 5))
    }

    @MainActor
    func testReorderingCardsInEditMode() {
        app.addCards([("one", "1"), ("two", "2")])

        app.buttons[AccessibilityID.DeckDetail.editButton].tap()
        // 순서 손잡이의 이름은 기기 언어를 따른다("one 재정렬", "Reorder one").
        let handles = app.buttons.matching(NSPredicate(format: "label ENDSWITH '재정렬' OR label BEGINSWITH 'Reorder'"))
        XCTAssertTrue(handles.element(boundBy: 1).waitForExistence(timeout: 5))
        // 대상 행의 가운데에서 놓으면 순서가 바뀌는 경계라서, 느려지면 가끔 그대로 남는다.
        // 리스트 밖(첫 행 위)까지 끌면 iOS 27에서는 순서 변경이 취소되므로,
        // 첫 행 안의 위쪽까지 천천히 끌고 잠깐 머문 뒤 놓는다.
        let source = handles.element(boundBy: 1).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let firstRow = cardRows().element(boundBy: 0).frame
        let target = source.withOffset(CGVector(dx: 0, dy: firstRow.minY + firstRow.height * 0.2 - source.screenPoint.y))
        source.press(forDuration: 0.5, thenDragTo: target, withVelocity: .slow, thenHoldForDuration: 0.3)
        app.buttons[AccessibilityID.DeckDetail.editButton].tap()

        XCTAssertEqual(cardQuestions(), ["two", "one"])
    }

    // MARK: - 도우미

    @MainActor
    private func cardRows() -> XCUIElementQuery {
        app.rows(withPrefix: AccessibilityID.DeckDetail.rowPrefix)
    }

    /// 각 행의 질문(첫 줄)
    @MainActor
    private func cardQuestions() -> [String] {
        cardRows().allElementsBoundByIndex.map { row in
            row.staticTexts.firstMatch.label
        }
    }
}
