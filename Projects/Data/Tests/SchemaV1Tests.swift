import Foundation
import Testing
import SwiftData
@testable import Data

@Suite("SwiftData 스키마 V1")
struct SchemaV1Tests {
    let context: ModelContext

    init() throws {
        context = ModelContext(try ModelContainerFactory.make(.inMemory))
    }

    @Test("Deck을 저장하고 다시 읽을 수 있다")
    func persistsDeck() throws {
        let deck = DeckEntity(title: "영단어", discriminator: 1)
        context.insert(deck)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<DeckEntity>())

        #expect(fetched.map(\.title) == ["영단어"])
        #expect(fetched.first?.id == deck.id)
        #expect(fetched.first?.discriminator == 1)
    }

    @Test("Deck에 Card를, Card에 ReviewLog를 연결해 저장할 수 있다")
    func persistsRelationships() throws {
        let deck = DeckEntity(title: "영단어", discriminator: 1)
        let card = CardEntity(question: "apple", answer: "사과", sortIndex: 0)
        let log = ReviewLogEntity(resultRaw: "known", sourceRaw: "app")
        context.insert(deck)
        card.deck = deck
        log.card = card
        try context.save()

        let fetchedDeck = try #require(try context.fetch(FetchDescriptor<DeckEntity>()).first)
        let fetchedCard = try #require(fetchedDeck.cards?.first)

        #expect(fetchedCard.question == "apple")
        #expect(fetchedCard.answer == "사과")
        #expect(fetchedCard.reviewLogs?.map(\.resultRaw) == ["known"])
        #expect(fetchedCard.reviewLogs?.map(\.sourceRaw) == ["app"])
    }

    @Test("Deck을 삭제하면 그 Deck의 Card와 ReviewLog도 함께 지워진다")
    func deletingDeckCascades() throws {
        let deck = try insertDeck(cardCount: 2)

        context.delete(deck)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<DeckEntity>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<CardEntity>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<ReviewLogEntity>()) == 0)
    }

    @Test("Card를 삭제하면 그 Card의 ReviewLog만 지워지고 Deck과 다른 Card는 남는다")
    func deletingCardCascadesOnlyItsLogs() throws {
        let deck = try insertDeck(cardCount: 2)
        let removed = try #require(deck.cards?.first { $0.sortIndex == 0 })

        context.delete(removed)
        try context.save()

        let remainingCards = try context.fetch(FetchDescriptor<CardEntity>())
        #expect(try context.fetchCount(FetchDescriptor<DeckEntity>()) == 1)
        #expect(remainingCards.map(\.sortIndex) == [1])
        #expect(try context.fetchCount(FetchDescriptor<ReviewLogEntity>()) == 1)
    }

    /// 카드마다 ReviewLog를 하나씩 가진 Deck을 저장한다.
    private func insertDeck(cardCount: Int) throws -> DeckEntity {
        let deck = DeckEntity(title: "영단어", discriminator: 1)
        context.insert(deck)
        for index in 0..<cardCount {
            let card = CardEntity(question: "Q\(index)", answer: "A\(index)", sortIndex: index)
            card.deck = deck
            ReviewLogEntity(resultRaw: "known", sourceRaw: "app").card = card
        }
        try context.save()
        return deck
    }
}
