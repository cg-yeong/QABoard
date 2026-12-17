/// 암기 세션에서 카드를 놓는 순서
public enum StudyOrder: Equatable, Sendable {
    /// Deck에 놓인 순서(`sortIndex` 오름차순)
    case original
    /// 무작위로 섞은 순서
    case shuffled

    public func arrange(_ cards: [Card], using generator: inout some RandomNumberGenerator) -> [Card] {
        switch self {
        case .original: cards.sorted { $0.sortIndex < $1.sortIndex }
        case .shuffled: cards.shuffled(using: &generator)
        }
    }
}
