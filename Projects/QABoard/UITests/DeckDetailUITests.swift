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
        addCard(question: "apple", answer: "A")
        XCTAssertEqual(app.element(AccessibilityID.CardEditor.questionField).value as? String, "")
        addCard(question: "banana", answer: "B")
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

        type("apple", into: AccessibilityID.CardEditor.questionField)
        XCTAssertFalse(save.isEnabled)

        type("A", into: AccessibilityID.CardEditor.answerField)
        XCTAssertTrue(save.isEnabled)
    }

    @MainActor
    func testEditingCard() {
        addSingleCard(question: "apple", answer: "A")

        cardRows().firstMatch.tap()
        let question = app.element(AccessibilityID.CardEditor.questionField)
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        XCTAssertEqual(question.value as? String, "apple")
        type("s", into: AccessibilityID.CardEditor.questionField)
        app.buttons[AccessibilityID.CardEditor.saveButton].tap()

        XCTAssertTrue(app.staticTexts["apples"].waitForExistence(timeout: 5))
        XCTAssertEqual(cardQuestions(), ["apples"])
    }

    @MainActor
    func testDeletingCardBySwipe() {
        addSingleCard(question: "apple", answer: "A")

        cardRows().firstMatch.swipeLeft()
        app.buttons[AccessibilityID.DeckDetail.deleteButton].tap()

        XCTAssertTrue(app.element(AccessibilityID.DeckDetail.emptyState).waitForExistence(timeout: 5))
    }

    @MainActor
    func testReorderingCardsInEditMode() {
        app.buttons[AccessibilityID.DeckDetail.addButton].tap()
        addCard(question: "one", answer: "1")
        addCard(question: "two", answer: "2")
        app.buttons[AccessibilityID.CardEditor.closeButton].tap()
        XCTAssertTrue(cardRows().element(boundBy: 1).waitForExistence(timeout: 5))

        app.buttons[AccessibilityID.DeckDetail.editButton].tap()
        // 순서 손잡이의 이름은 기기 언어를 따른다("one 재정렬", "Reorder one").
        let handles = app.buttons.matching(NSPredicate(format: "label ENDSWITH '재정렬' OR label BEGINSWITH 'Reorder'"))
        XCTAssertTrue(handles.element(boundBy: 1).waitForExistence(timeout: 5))
        handles.element(boundBy: 1).press(forDuration: 0.5, thenDragTo: handles.element(boundBy: 0))
        app.buttons[AccessibilityID.DeckDetail.editButton].tap()

        XCTAssertEqual(cardQuestions(), ["two", "one"])
    }

    // MARK: - 도우미

    /// 열려 있는 입력 시트에 카드 한 장을 입력하고 추가한다.
    @MainActor
    private func addCard(question: String, answer: String) {
        type(question, into: AccessibilityID.CardEditor.questionField)
        type(answer, into: AccessibilityID.CardEditor.answerField)
        app.buttons[AccessibilityID.CardEditor.saveButton].tap()
    }

    /// 카드 한 장을 추가하고 시트를 닫는다.
    @MainActor
    private func addSingleCard(question: String, answer: String) {
        app.buttons[AccessibilityID.DeckDetail.addButton].tap()
        addCard(question: question, answer: answer)
        app.buttons[AccessibilityID.CardEditor.closeButton].tap()
        XCTAssertTrue(cardRows().firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    private func type(_ text: String, into identifier: String) {
        let field = app.element(identifier)
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(text)
    }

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
