/// 암기 세션 한 번의 진행 상태. 카드를 한 장씩 보여주고 셀프 채점 결과를 모은다.
/// 채점 기록 저장은 하지 않는다.
public struct StudySession: Equatable, Sendable {
    private let cards: [Card]
    private var results: [ReviewResult] = []
    /// 현재 카드가 정답 쪽(뒷면)을 보이고 있는지
    public private(set) var isFlipped = false

    public init(cards: [Card]) {
        self.cards = cards
    }

    public var total: Int { cards.count }
    public var isFinished: Bool { results.count >= cards.count }
    /// 지금 보고 있는 카드. 끝났으면 `nil`
    public var currentCard: Card? { isFinished ? nil : cards[results.count] }
    /// 지금 보고 있는 카드가 몇 번째인지(1부터)
    public var position: Int { min(results.count + 1, total) }

    public var knownCount: Int { count(of: .known) }
    public var unknownCount: Int { count(of: .unknown) }

    /// 몰랐다고 채점한 카드(세션 순서)
    public var unknownCards: [Card] {
        zip(cards, results).filter { $0.1 == .unknown }.map(\.0)
    }

    public mutating func flip() {
        isFlipped.toggle()
    }

    public func canGrade(allowingBeforeFlip: Bool) -> Bool {
        !isFinished && (isFlipped || allowingBeforeFlip)
    }

    /// 현재 카드를 채점하고 다음 카드를 앞면으로 보여준다.
    public mutating func grade(_ result: ReviewResult) {
        guard !isFinished else { return }
        results.append(result)
        isFlipped = false
    }

    private func count(of result: ReviewResult) -> Int {
        results.filter { $0 == result }.count
    }
}
