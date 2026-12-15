import XCTest

/// 앱이 실행되어 첫 화면(Deck 목록)을 보여주는지 확인하는 스모크 테스트
final class LaunchSmokeTests: XCTestCase {
    @MainActor
    func testLaunchShowsDeckList() {
        let app = XCUIApplication()
        app.launchArguments = [LaunchArgument.uiTesting]

        app.launch()

        XCTAssertTrue(app.buttons[AccessibilityID.DeckList.addButton].waitForExistence(timeout: 5))
    }
}
