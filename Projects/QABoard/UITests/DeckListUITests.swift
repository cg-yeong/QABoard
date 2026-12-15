import XCTest

/// Deck 목록의 만들기·이름 바꾸기·삭제 흐름
final class DeckListUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [LaunchArgument.uiTesting]
        app.launch()
    }

    @MainActor
    func testEmptyStateIsShownWithoutDecks() {
        XCTAssertTrue(element(AccessibilityID.DeckList.emptyState).waitForExistence(timeout: 5))
    }

    @MainActor
    func testCreatingDecksWithSameTitleShowsDiscriminator() {
        createDeck("Vocab")
        XCTAssertEqual(rowTitles(), ["Vocab"])
        XCTAssertFalse(element(AccessibilityID.DeckList.emptyState).exists)

        createDeck("Vocab")
        XCTAssertEqual(rowTitles(), ["Vocab#2", "Vocab#1"])
    }

    @MainActor
    func testSaveIsDisabledForBlankTitle() {
        app.buttons[AccessibilityID.DeckList.addButton].tap()
        let save = app.buttons[AccessibilityID.DeckEditor.saveButton]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)

        app.textFields[AccessibilityID.DeckEditor.titleField].typeText("   ")
        XCTAssertFalse(save.isEnabled)

        app.buttons[AccessibilityID.DeckEditor.cancelButton].tap()
        XCTAssertTrue(element(AccessibilityID.DeckList.emptyState).waitForExistence(timeout: 5))
    }

    @MainActor
    func testRenamingDeck() {
        createDeck("Vocab")

        firstRow().swipeLeft()
        app.buttons[AccessibilityID.DeckList.renameButton].tap()
        let field = app.textFields[AccessibilityID.DeckEditor.titleField]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertEqual(field.value as? String, "Vocab")
        field.typeText(" Words")
        app.buttons[AccessibilityID.DeckEditor.saveButton].tap()

        XCTAssertTrue(app.staticTexts["Vocab Words"].waitForExistence(timeout: 5))
        XCTAssertEqual(rowTitles(), ["Vocab Words"])
    }

    @MainActor
    func testDeletingDeckAfterConfirmation() {
        createDeck("Vocab")

        firstRow().swipeLeft()
        app.buttons[AccessibilityID.DeckList.deleteButton].tap()
        // iOS 26의 확인창은 같은 버튼을 한 겹 더 감싸 노출하므로 첫 번째 것을 누른다.
        let confirm = app.buttons[AccessibilityID.DeckList.confirmDeleteButton].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()

        XCTAssertTrue(element(AccessibilityID.DeckList.emptyState).waitForExistence(timeout: 5))
        XCTAssertEqual(rowTitles(), [])
    }

    // MARK: - 도우미

    @MainActor
    private func createDeck(_ title: String) {
        let countBefore = rows().count
        app.buttons[AccessibilityID.DeckList.addButton].tap()
        let field = app.textFields[AccessibilityID.DeckEditor.titleField]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.typeText(title)
        app.buttons[AccessibilityID.DeckEditor.saveButton].tap()
        XCTAssertTrue(rows().element(boundBy: countBefore).waitForExistence(timeout: 5))
    }

    @MainActor
    private func rows() -> XCUIElementQuery {
        app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH %@", AccessibilityID.DeckList.rowPrefix))
    }

    @MainActor
    private func firstRow() -> XCUIElement {
        rows().firstMatch
    }

    @MainActor
    private func rowTitles() -> [String] {
        rows().allElementsBoundByIndex.map(\.label)
    }

    @MainActor
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }
}
