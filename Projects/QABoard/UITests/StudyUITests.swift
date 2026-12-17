import XCTest

/// 암기 세션: 시작 → 뒤집기 → 셀프 채점 → 결과
final class StudyUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = .launchForUITesting()
        app.createDeck("Vocab")
        app.rows(withPrefix: AccessibilityID.DeckList.rowPrefix).firstMatch.tap()
    }

    /// 스모크 테스트: Deck 만들기 → 카드 추가 → 암기 → 결과 확인
    @MainActor
    func testStudyFlowShowsSummary() {
        app.addCards([("apple", "A"), ("pear", "B")])
        startStudy()

        XCTAssertEqual(label(of: AccessibilityID.Study.progress), "1 / 2")
        XCTAssertEqual(label(of: AccessibilityID.Study.question), "apple")
        flipCard()
        XCTAssertEqual(label(of: AccessibilityID.Study.answer), "A")
        app.buttons[AccessibilityID.Study.knownButton].tap()

        XCTAssertTrue(app.staticTexts["pear"].waitForExistence(timeout: 5))
        flipCard()
        app.buttons[AccessibilityID.Study.unknownButton].tap()

        assertSummary(known: 1, unknown: 1)
        app.buttons[AccessibilityID.Study.doneButton].tap()
        XCTAssertTrue(app.buttons[AccessibilityID.DeckDetail.studyButton].waitForExistence(timeout: 5))
    }

    @MainActor
    func testStudyButtonIsDisabledWithoutCards() {
        let studyButton = app.buttons[AccessibilityID.DeckDetail.studyButton]
        XCTAssertTrue(studyButton.waitForExistence(timeout: 5))
        XCTAssertFalse(studyButton.isEnabled)
    }

    @MainActor
    func testGradingIsDisabledUntilFlipped() {
        app.addCards([("apple", "A")])
        startStudy()

        let known = app.buttons[AccessibilityID.Study.knownButton]
        XCTAssertTrue(known.waitForExistence(timeout: 5))
        XCTAssertFalse(known.isEnabled)
        XCTAssertFalse(app.buttons[AccessibilityID.Study.unknownButton].isEnabled)

        flipCard()
        XCTAssertTrue(known.isEnabled)
    }

    @MainActor
    func testAllowingGradingBeforeFlipFromMenu() {
        app.addCards([("apple", "A")])
        startStudy()

        app.buttons[AccessibilityID.Study.menuButton].tap()
        let toggle = app.element(AccessibilityID.Study.gradeBeforeFlipToggle)
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        toggle.tap()

        let known = app.buttons[AccessibilityID.Study.knownButton]
        XCTAssertTrue(known.waitForExistence(timeout: 5))
        XCTAssertTrue(known.isEnabled)
        known.tap()
        assertSummary(known: 1, unknown: 0)
    }

    @MainActor
    func testRetryingOnlyUnknownCards() {
        app.addCards([("apple", "A"), ("pear", "B")])
        startStudy()
        flipCard()
        app.buttons[AccessibilityID.Study.knownButton].tap()
        XCTAssertTrue(app.staticTexts["pear"].waitForExistence(timeout: 5))
        flipCard()
        app.buttons[AccessibilityID.Study.unknownButton].tap()

        app.buttons[AccessibilityID.Study.retryUnknownButton].tap()

        XCTAssertTrue(app.staticTexts["pear"].waitForExistence(timeout: 5))
        XCTAssertEqual(label(of: AccessibilityID.Study.progress), "1 / 1")
    }

    @MainActor
    func testClosingMidSessionReturnsToDeck() {
        app.addCards([("apple", "A"), ("pear", "B")])
        startStudy()

        app.buttons[AccessibilityID.Study.closeButton].tap()

        XCTAssertTrue(app.buttons[AccessibilityID.DeckDetail.studyButton].waitForExistence(timeout: 5))
        XCTAssertFalse(app.element(AccessibilityID.Study.card).exists)
    }

    @MainActor
    func testGradingBySwipe() {
        app.addCards([("apple", "A"), ("pear", "B")])
        startStudy()

        flipCard()
        app.element(AccessibilityID.Study.card).swipeRight()
        XCTAssertTrue(app.staticTexts["pear"].waitForExistence(timeout: 5))
        flipCard()
        app.element(AccessibilityID.Study.card).swipeLeft()

        assertSummary(known: 1, unknown: 1)
    }

    // MARK: - 도우미

    /// Deck 상세에서 순서대로 암기를 시작한다.
    @MainActor
    private func startStudy() {
        app.buttons[AccessibilityID.DeckDetail.studyButton].tap()
        let inOrder = app.buttons[AccessibilityID.DeckDetail.studyInOrderButton].firstMatch
        XCTAssertTrue(inOrder.waitForExistence(timeout: 5))
        inOrder.tap()
        XCTAssertTrue(app.element(AccessibilityID.Study.card).waitForExistence(timeout: 5))
    }

    @MainActor
    private func flipCard() {
        let answer = app.element(AccessibilityID.Study.answer)
        app.element(AccessibilityID.Study.card).tap()
        XCTAssertTrue(answer.waitForExistence(timeout: 5))
    }

    @MainActor
    private func label(of identifier: String) -> String {
        let element = app.element(identifier)
        XCTAssertTrue(element.waitForExistence(timeout: 5))
        return element.label
    }

    @MainActor
    private func assertSummary(known: Int, unknown: Int, file: StaticString = #filePath, line: UInt = #line) {
        let knownCount = app.element(AccessibilityID.Study.knownCount)
        XCTAssertTrue(knownCount.waitForExistence(timeout: 5), file: file, line: line)
        XCTAssertTrue(knownCount.label.contains("\(known)"), knownCount.label, file: file, line: line)
        XCTAssertTrue(app.element(AccessibilityID.Study.unknownCount).label.contains("\(unknown)"), file: file, line: line)
    }
}
