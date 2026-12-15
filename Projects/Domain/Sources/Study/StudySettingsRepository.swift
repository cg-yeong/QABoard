/// 암기 세션 설정을 읽고 쓰는 저장소. 모든 Deck에 같이 적용된다.
public protocol StudySettingsRepository: Sendable {
    /// 카드를 뒤집기 전(앞면)에도 채점할 수 있는지. 기본은 `false`
    var allowsGradingBeforeFlip: Bool { get }
    func setAllowsGradingBeforeFlip(_ allows: Bool)
}
