import Foundation
import Testing
import Domain
@testable import Presentation

@Suite("암기 세션 ViewModel")
@MainActor
struct StudyViewModelTests {
    let deckID = UUID()
    let cards = [Card.stub("apple", "사과"), .stub("pear", "배", sortIndex: 1), .stub("plum", "자두", sortIndex: 2)]
    let reviewedAt = Date(timeIntervalSince1970: 1_000)
    let logs = FakeReviewLogRepository()

    @Test("시작하면 첫 카드를 앞면으로 보여주고 진행은 1/n이다")
    func startShowsFirstCardFaceUp() async {
        let viewModel = makeViewModel()

        await viewModel.start()

        #expect(viewModel.uiState.phase == .studying(cards[0]))
        #expect(viewModel.uiState.isFlipped == false)
        #expect(viewModel.uiState.position == 1)
        #expect(viewModel.uiState.total == 3)
    }

    @Test("섞어서 시작하면 주입한 난수 생성기대로 섞는다")
    func shuffledUsesInjectedGenerator() async {
        var expectedGenerator = SequenceGenerator()
        let expected = StudyOrder.shuffled.arrange(cards, using: &expectedGenerator)
        let viewModel = makeViewModel(order: .shuffled)

        await viewModel.start()

        #expect(viewModel.uiState.phase == .studying(expected[0]))
        #expect(expected[0] != cards[0])
    }

    @Test("기본 설정에서는 앞면일 때 채점해도 기록하지 않고 넘어가지 않는다")
    func gradingBeforeFlipIsIgnoredByDefault() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        #expect(viewModel.uiState.canGrade == false)

        await viewModel.grade(.known)

        #expect(await logs.logs.isEmpty)
        #expect(viewModel.uiState.phase == .studying(cards[0]))
    }

    @Test("뒤집은 뒤 채점하면 앱 출처로 기록하고 다음 카드를 앞면으로 보여준다")
    func gradingRecordsLogAndAdvances() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        viewModel.flip()
        #expect(viewModel.uiState.isFlipped)
        #expect(viewModel.uiState.canGrade)
        await viewModel.grade(.unknown)

        let recorded = await logs.logs
        #expect(recorded.map(\.cardID) == [cards[0].id])
        #expect(recorded.map(\.result) == [.unknown])
        #expect(recorded.map(\.source) == [.app])
        #expect(recorded.map(\.reviewedAt) == [reviewedAt])
        #expect(viewModel.uiState.phase == .studying(cards[1]))
        #expect(viewModel.uiState.isFlipped == false)
        #expect(viewModel.uiState.position == 2)
    }

    @Test("뒤집기 전 채점을 켜면 앞면에서도 채점되고 설정이 저장된다")
    func allowingGradingBeforeFlip() async {
        let settings = FakeStudySettingsRepository()
        let viewModel = makeViewModel(settings: settings)
        await viewModel.start()

        viewModel.setAllowsGradingBeforeFlip(true)
        #expect(viewModel.uiState.allowsGradingBeforeFlip)
        #expect(viewModel.uiState.canGrade)
        #expect(settings.allowsGradingBeforeFlip)

        await viewModel.grade(.known)
        #expect(viewModel.uiState.phase == .studying(cards[1]))
    }

    @Test("저장된 설정으로 시작한다")
    func startsWithSavedSetting() async {
        let viewModel = makeViewModel(settings: FakeStudySettingsRepository(allowsGradingBeforeFlip: true))
        await viewModel.start()

        #expect(viewModel.uiState.allowsGradingBeforeFlip)
        #expect(viewModel.uiState.canGrade)
    }

    @Test("마지막 카드를 채점하면 결과를 보여준다")
    func finishingShowsSummary() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        await gradeAll(viewModel, [.known, .unknown, .known])

        #expect(viewModel.uiState.phase == .finished(.init(knownCount: 2, unknownCount: 1)))
        #expect(viewModel.uiState.canGrade == false)
        #expect(viewModel.uiState.canRetryUnknown)
    }

    @Test("몰랐던 카드가 없으면 다시 하기를 할 수 없다")
    func noRetryWhenAllKnown() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        await gradeAll(viewModel, [.known, .known, .known])

        #expect(viewModel.uiState.canRetryUnknown == false)
    }

    @Test("몰랐던 카드만 다시 하면 그 카드들로 새 세션을 시작한다")
    func retryUnknownStartsNewSession() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        await gradeAll(viewModel, [.unknown, .known, .unknown])

        viewModel.retryUnknown()

        #expect(viewModel.uiState.phase == .studying(cards[0]))
        #expect(viewModel.uiState.position == 1)
        #expect(viewModel.uiState.total == 2)
        await gradeAll(viewModel, [.known, .known])
        #expect(viewModel.uiState.phase == .finished(.init(knownCount: 2, unknownCount: 0)))
        #expect(await logs.logs.count == 5)
    }

    @Test("섞어서 시작했으면 다시 하기도 섞는다")
    func retryKeepsShuffledOrder() async {
        let viewModel = makeViewModel(order: .shuffled)
        await viewModel.start()
        var unknownCards: [Card] = []
        while case .studying(let card) = viewModel.uiState.phase {
            unknownCards.append(card)
            viewModel.flip()
            await viewModel.grade(.unknown)
        }
        var expectedGenerator = SequenceGenerator()
        _ = StudyOrder.shuffled.arrange(cards, using: &expectedGenerator) // 처음 섞을 때 쓴 만큼 진행
        let expected = StudyOrder.shuffled.arrange(unknownCards, using: &expectedGenerator)

        viewModel.retryUnknown()

        #expect(viewModel.uiState.phase == .studying(expected[0]))
        #expect(expected != unknownCards)
    }

    @Test("기록 저장에 실패하면 알리고 같은 카드에 머문다")
    func saveFailureKeepsCard() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.flip()
        await logs.failNextCall(with: StubError())

        await viewModel.grade(.known)

        #expect(viewModel.uiState.failure == .save)
        #expect(viewModel.uiState.phase == .studying(cards[0]))
        #expect(viewModel.uiState.isFlipped)

        viewModel.dismissFailure()
        #expect(viewModel.uiState.failure == nil)
    }

    @Test("채점을 저장하는 동안 다시 채점하면 무시한다")
    func ignoresGradingWhileSaving() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        viewModel.flip()

        async let first: Void = viewModel.grade(.known)
        async let second: Void = viewModel.grade(.known)
        _ = await (first, second)

        #expect(await logs.logs.count == 1)
        #expect(viewModel.uiState.position == 2)
    }

    @Test("카드를 불러오지 못하면 알린다")
    func loadFailure() async {
        let repository = FakeCardRepository(cards: cards)
        await repository.failNextCall(with: StubError())
        let viewModel = makeViewModel(cardRepository: repository)

        await viewModel.start()

        #expect(viewModel.uiState.failure == .load)
        #expect(viewModel.uiState.phase == .loading)
    }

    @Test("닫으면 저장하지 않고 화면을 닫으라고 알린다")
    func closeFinishes() async {
        let viewModel = makeViewModel()
        await viewModel.start()

        viewModel.close()

        #expect(viewModel.uiState.isClosed)
        #expect(await logs.logs.isEmpty)
    }

    private func makeViewModel(
        order: StudyOrder = .original,
        cardRepository: FakeCardRepository? = nil,
        settings: FakeStudySettingsRepository = FakeStudySettingsRepository()
    ) -> StudyViewModel {
        StudyViewModel(
            deckID: deckID,
            title: "영단어",
            order: order,
            cardRepository: cardRepository ?? FakeCardRepository(cards: cards),
            reviewLogRepository: logs,
            settings: settings,
            now: { [reviewedAt] in reviewedAt },
            randomGenerator: SequenceGenerator()
        )
    }

    private func gradeAll(_ viewModel: StudyViewModel, _ results: [ReviewResult]) async {
        for result in results {
            viewModel.flip()
            await viewModel.grade(result)
        }
    }
}

/// 정해진 수열(Weyl 수열)을 내는 난수 생성기. 섞은 결과를 예측할 수 있게 한다.
/// 늘 같은 값을 내면 표준 라이브러리의 범위 샘플링이 끝나지 않으므로 값을 바꿔 가며 낸다.
struct SequenceGenerator: RandomNumberGenerator {
    private var state: UInt64 = 0

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return state
    }
}
