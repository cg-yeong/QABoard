import Domain
import Synchronization

/// 암기 설정을 메모리에 두는 가짜 저장소
final class FakeStudySettingsRepository: StudySettingsRepository {
    private let allows: Mutex<Bool>

    init(allowsGradingBeforeFlip: Bool = false) {
        allows = Mutex(allowsGradingBeforeFlip)
    }

    var allowsGradingBeforeFlip: Bool {
        allows.withLock { $0 }
    }

    func setAllowsGradingBeforeFlip(_ allows: Bool) {
        self.allows.withLock { $0 = allows }
    }
}
