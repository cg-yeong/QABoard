import Foundation
import Testing
import Domain
@testable import Data

@Suite("엔티티 → 도메인 모델 변환")
struct EntityMappingTests {
    @Test("CardEntity의 모든 필드가 Card로 옮겨진다")
    func mapsCard() {
        let createdAt = Date(timeIntervalSince1970: 100)
        let entity = CardEntity(question: "apple", answer: "사과", sortIndex: 3, createdAt: createdAt)

        let card = entity.toDomain()

        #expect(card == Card(
            id: entity.id,
            question: "apple",
            answer: "사과",
            sortIndex: 3,
            createdAt: createdAt,
            updatedAt: createdAt
        ))
    }

    @Test("DeckEntity를 Deck으로 바꾸면 Card가 sortIndex 오름차순으로 정렬된다")
    func mapsDeckWithSortedCards() {
        let entity = DeckEntity(title: "영단어", discriminator: 2)
        entity.cards = [2, 0, 1].map { CardEntity(question: "Q\($0)", answer: "A\($0)", sortIndex: $0) }

        let deck = entity.toDomain()

        #expect(deck.id == entity.id)
        #expect(deck.title == "영단어")
        #expect(deck.discriminator == 2)
        #expect(deck.createdAt == entity.createdAt)
        #expect(deck.cards.map(\.sortIndex) == [0, 1, 2])
    }

    @Test("ReviewLogEntity의 문자열 결과·출처가 도메인 enum으로 바뀐다", arguments: [
        ("known", "app", ReviewResult.known, ReviewSource.app),
        ("unknown", "widget", ReviewResult.unknown, ReviewSource.widget),
    ])
    func mapsReviewLog(resultRaw: String, sourceRaw: String, result: ReviewResult, source: ReviewSource) throws {
        let card = CardEntity(question: "Q", answer: "A", sortIndex: 0)
        let entity = ReviewLogEntity(reviewedAt: Date(timeIntervalSince1970: 200), resultRaw: resultRaw, sourceRaw: sourceRaw)
        entity.card = card

        let log = try #require(entity.toDomain())

        #expect(log == ReviewLog(
            id: entity.id,
            cardID: card.id,
            reviewedAt: Date(timeIntervalSince1970: 200),
            result: result,
            source: source
        ))
    }

    @Test("해석할 수 없는 문자열이 저장된 ReviewLogEntity는 변환하지 않는다", arguments: [
        ("skipped", "app"),
        ("known", "watch"),
    ])
    func rejectsUnknownRawValues(resultRaw: String, sourceRaw: String) {
        let entity = ReviewLogEntity(resultRaw: resultRaw, sourceRaw: sourceRaw)
        entity.card = CardEntity(question: "Q", answer: "A", sortIndex: 0)

        #expect(entity.toDomain() == nil)
    }

    @Test("Card에 연결되지 않은 ReviewLogEntity는 변환하지 않는다")
    func rejectsLogWithoutCard() {
        let entity = ReviewLogEntity(resultRaw: "known", sourceRaw: "app")

        #expect(entity.toDomain() == nil)
    }
}
