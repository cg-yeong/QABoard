import Foundation
import SwiftData
import Testing
import Domain
@testable import Data

@Suite("SwiftData 채점 기록 저장소")
struct SwiftDataReviewLogRepositoryTests {
    let repository: SwiftDataReviewLogRepository
    let card: Card
    let otherCard: Card

    init() async throws {
        let container = try ModelContainerFactory.make(.inMemory)
        repository = SwiftDataReviewLogRepository(modelContainer: container)
        let deck = try await SwiftDataDeckRepository(modelContainer: container).createDeck(title: "영단어")
        let cards = SwiftDataCardRepository(modelContainer: container)
        card = try await cards.addCard(deckID: deck.id, question: "apple", answer: "사과")
        otherCard = try await cards.addCard(deckID: deck.id, question: "pear", answer: "배")
    }

    @Test("기록한 결과·출처·시각을 다시 불러온다")
    func recordsAndFetchesLog() async throws {
        let reviewedAt = Date(timeIntervalSince1970: 1_000)

        let log = try await repository.record(cardID: card.id, result: .unknown, source: .app, reviewedAt: reviewedAt)

        #expect(log.cardID == card.id)
        #expect(log.result == .unknown)
        #expect(log.source == .app)
        #expect(log.reviewedAt == reviewedAt)
        #expect(try await repository.fetchReviewLogs(cardID: card.id) == [log])
    }

    @Test("여러 번 기록하면 시각 순으로 쌓인다")
    func accumulatesLogsInTimeOrder() async throws {
        let later = try await repository.record(
            cardID: card.id, result: .known, source: .app, reviewedAt: Date(timeIntervalSince1970: 2_000))
        let earlier = try await repository.record(
            cardID: card.id, result: .unknown, source: .widget, reviewedAt: Date(timeIntervalSince1970: 1_000))

        #expect(try await repository.fetchReviewLogs(cardID: card.id) == [earlier, later])
    }

    @Test("다른 카드의 기록은 섞이지 않는다")
    func keepsCardsSeparate() async throws {
        _ = try await repository.record(cardID: otherCard.id, result: .known, source: .app, reviewedAt: .now)

        #expect(try await repository.fetchReviewLogs(cardID: card.id).isEmpty)
    }

    @Test("없는 카드에 기록하면 notFound")
    func recordingForMissingCardFails() async {
        await #expect(throws: ReviewLogRepositoryError.notFound) {
            try await repository.record(cardID: UUID(), result: .known, source: .app, reviewedAt: .now)
        }
    }
}
