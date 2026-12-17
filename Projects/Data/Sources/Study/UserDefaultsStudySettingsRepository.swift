import Domain
import Foundation

/// UserDefaults에 암기 설정을 저장하는 저장소.
/// `UserDefaults`는 `Sendable`이 아니므로 suite 이름만 들고 있다가 쓸 때마다 연다.
public struct UserDefaultsStudySettingsRepository: StudySettingsRepository {
    private let suiteName: String?

    /// - Parameter suiteName: `nil`이면 `UserDefaults.standard`
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    public var allowsGradingBeforeFlip: Bool {
        defaults.bool(forKey: Key.allowsGradingBeforeFlip)
    }

    public func setAllowsGradingBeforeFlip(_ allows: Bool) {
        defaults.set(allows, forKey: Key.allowsGradingBeforeFlip)
    }

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    private enum Key {
        static let allowsGradingBeforeFlip = "study.allowsGradingBeforeFlip"
    }
}
