import XCTest

/// 앱이 실행되어 첫 화면을 보여주는지 확인하는 스모크 테스트
final class LaunchSmokeTests: XCTestCase {
    @MainActor
    func testLaunchShowsRootTitle() {
        let app = XCUIApplication()
        app.launchArguments = [LaunchArgument.uiTesting]

        app.launch()

        XCTAssertTrue(app.staticTexts[AccessibilityID.Root.title].waitForExistence(timeout: 5))
    }
}
