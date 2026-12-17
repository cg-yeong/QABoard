import Foundation
import Testing
@testable import Data

@Suite("암기 설정 저장소")
final class UserDefaultsStudySettingsRepositoryTests {
    private let suiteName = "StudySettingsTests.\(UUID().uuidString)"

    @Test("뒤집기 전 채점은 처음에는 꺼져 있다")
    func gradingBeforeFlipIsOffByDefault() {
        let repository = UserDefaultsStudySettingsRepository(suiteName: suiteName)

        #expect(repository.allowsGradingBeforeFlip == false)
    }

    @Test("바꾼 값은 새 인스턴스에서도 유지된다")
    func persistsGradingBeforeFlip() {
        UserDefaultsStudySettingsRepository(suiteName: suiteName).setAllowsGradingBeforeFlip(true)

        let reopened = UserDefaultsStudySettingsRepository(suiteName: suiteName)

        #expect(reopened.allowsGradingBeforeFlip)
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }
}
