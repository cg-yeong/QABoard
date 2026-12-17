import Domain
import Foundation
import Observation

/// 암기 세션 화면의 상태와 사용자 동작
@MainActor
@Observable
public final class StudyViewModel {
    public private(set) var uiState: StudyUiState
    public let order: StudyOrder

    private let deckID: UUID
    private let cardRepository: any CardRepository
    private let reviewLogRepository: any ReviewLogRepository
    private let settings: any StudySettingsRepository
    private let now: () -> Date
    private var randomGenerator: AnyRandomNumberGenerator
    private var session = StudySession(cards: [])
    /// 채점 기록을 저장하는 중인지. 저장 중의 두 번째 채점(연타, 스와이프와 버튼 동시 입력)을 막는다.
    private var isSaving = false

    public init(
        deckID: UUID,
        title: String,
        order: StudyOrder,
        cardRepository: any CardRepository,
        reviewLogRepository: any ReviewLogRepository,
        settings: any StudySettingsRepository,
        now: @escaping () -> Date = { .now },
        randomGenerator: some RandomNumberGenerator = SystemRandomNumberGenerator()
    ) {
        self.deckID = deckID
        self.order = order
        self.cardRepository = cardRepository
        self.reviewLogRepository = reviewLogRepository
        self.settings = settings
        self.now = now
        self.randomGenerator = AnyRandomNumberGenerator(randomGenerator)
        uiState = StudyUiState(title: title, allowsGradingBeforeFlip: settings.allowsGradingBeforeFlip)
    }

    /// Deck의 카드를 불러와 고른 순서로 세션을 시작한다.
    public func start() async {
        do {
            begin(with: try await cardRepository.fetchCards(deckID: deckID))
        } catch {
            uiState.failure = .load
        }
    }

    public func flip() {
        session.flip()
        render()
    }

    /// 지금 카드를 채점한다. 기록을 저장한 뒤에만 다음 카드로 넘어간다.
    public func grade(_ result: ReviewResult) async {
        guard !isSaving, uiState.canGrade, let card = session.currentCard else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            _ = try await reviewLogRepository.record(cardID: card.id, result: result, source: .app, reviewedAt: now())
        } catch {
            uiState.failure = .save
            return
        }
        session.grade(result)
        render()
    }

    /// 몰랐던 카드만으로 처음 고른 순서 방식에 따라 새 세션을 시작한다.
    public func retryUnknown() {
        begin(with: session.unknownCards)
    }

    public func setAllowsGradingBeforeFlip(_ allows: Bool) {
        settings.setAllowsGradingBeforeFlip(allows)
        uiState.allowsGradingBeforeFlip = allows
        render()
    }

    /// 세션을 끝낸다. 이미 채점한 기록은 남고, 이어 하기는 없다.
    public func close() {
        uiState.isClosed = true
    }

    public func dismissFailure() {
        uiState.failure = nil
    }

    private func begin(with cards: [Card]) {
        session = StudySession(cards: order.arrange(cards, using: &randomGenerator))
        render()
    }

    /// 세션 상태를 화면 상태로 옮긴다.
    private func render() {
        if let card = session.currentCard {
            uiState.phase = .studying(card)
        } else {
            uiState.phase = .finished(.init(knownCount: session.knownCount, unknownCount: session.unknownCount))
        }
        uiState.isFlipped = session.isFlipped
        uiState.position = session.position
        uiState.total = session.total
        uiState.canGrade = session.canGrade(allowingBeforeFlip: uiState.allowsGradingBeforeFlip)
    }
}

/// 주입받은 난수 생성기를 저장 프로퍼티로 들고 있기 위한 타입 지우개
private struct AnyRandomNumberGenerator: RandomNumberGenerator {
    private var base: any RandomNumberGenerator

    init(_ base: some RandomNumberGenerator) {
        self.base = base
    }

    mutating func next() -> UInt64 {
        base.next()
    }
}
