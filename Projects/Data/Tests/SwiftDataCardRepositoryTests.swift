import Foundation
import SwiftData
import Testing
import Domain
@testable import Data

@Suite("SwiftData Card 저장소")
struct SwiftDataCardRepositoryTests {
    let container: ModelContainer
    let repository: SwiftDataCardRepository
    let deck: Deck

    init() async throws {
        container = try ModelContainerFactory.make(.inMemory)
        repository = SwiftDataCardRepository(modelContainer: container)
        deck = try await SwiftDataDeckRepository(modelContainer: container).createDeck(title: "영단어")
    }

    @Test("추가한 카드를 다시 불러올 수 있고, 질문·정답은 공백을 잘라 저장한다")
    func addsAndFetchesCard() async throws {
        let card = try await repository.addCard(deckID: deck.id, question: " apple ", answer: "\n사과")

        let cards = try await repository.fetchCards(deckID: deck.id)

        #expect(card.question == "apple")
        #expect(card.answer == "사과")
        #expect(cards == [card])
    }

    @Test("새 카드는 맨 뒤에 붙는다")
    func appendsNewCardsAtEnd() async throws {
        for question in ["하나", "둘", "셋"] {
            _ = try await repository.addCard(deckID: deck.id, question: question, answer: "답")
        }

        let cards = try await repository.fetchCards(deckID: deck.id)

        #expect(cards.map(\.question) == ["하나", "둘", "셋"])
        #expect(cards.map(\.sortIndex) == [0, 1, 2])
    }

    @Test("다른 Deck의 카드는 섞이지 않고, 순서도 Deck마다 따로 매긴다")
    func keepsDecksSeparate() async throws {
        let other = try await SwiftDataDeckRepository(modelContainer: container).createDeck(title: "수학")
        _ = try await repository.addCard(deckID: other.id, question: "1+1", answer: "2")

        let card = try await repository.addCard(deckID: deck.id, question: "apple", answer: "사과")

        #expect(card.sortIndex == 0)
        #expect(try await repository.fetchCards(deckID: deck.id) == [card])
    }

    @Test("질문이나 정답이 공백뿐이면 추가할 수 없다")
    func rejectsBlankContentOnAdd() async throws {
        await #expect(throws: CardRepositoryError.invalidContent) {
            try await repository.addCard(deckID: deck.id, question: "apple", answer: " ")
        }
        #expect(try await repository.fetchCards(deckID: deck.id).isEmpty)
    }

    @Test("없는 Deck에는 카드를 추가할 수 없다")
    func rejectsUnknownDeckOnAdd() async throws {
        await #expect(throws: CardRepositoryError.notFound) {
            try await repository.addCard(deckID: UUID(), question: "apple", answer: "사과")
        }
    }

    @Test("수정하면 질문·정답과 수정 시각이 바뀌고 순서는 그대로다")
    func updatesCard() async throws {
        let first = try await repository.addCard(deckID: deck.id, question: "apple", answer: "사과")
        let second = try await repository.addCard(deckID: deck.id, question: "banana", answer: "바나나")

        let updated = try await repository.updateCard(id: first.id, question: " apple? ", answer: "사과 ")

        #expect(updated.question == "apple?")
        #expect(updated.answer == "사과")
        #expect(updated.sortIndex == first.sortIndex)
        #expect(updated.createdAt == first.createdAt)
        #expect(updated.updatedAt > first.updatedAt)
        #expect(try await repository.fetchCards(deckID: deck.id) == [updated, second])
    }

    @Test("질문이나 정답이 공백뿐이면 수정할 수 없다")
    func rejectsBlankContentOnUpdate() async throws {
        let card = try await repository.addCard(deckID: deck.id, question: "apple", answer: "사과")

        await #expect(throws: CardRepositoryError.invalidContent) {
            try await repository.updateCard(id: card.id, question: "\n", answer: "사과")
        }
        #expect(try await repository.fetchCards(deckID: deck.id) == [card])
    }

    @Test("없는 카드는 수정할 수 없다")
    func rejectsUnknownCardOnUpdate() async throws {
        await #expect(throws: CardRepositoryError.notFound) {
            try await repository.updateCard(id: UUID(), question: "apple", answer: "사과")
        }
    }

    @Test("카드를 삭제하면 그 ReviewLog도 지워지고 다른 카드는 남는다")
    func deletesCardWithLogs() async throws {
        let card = try await repository.addCard(deckID: deck.id, question: "apple", answer: "사과")
        let kept = try await repository.addCard(deckID: deck.id, question: "banana", answer: "바나나")
        try addLog(toCardID: card.id)
        try addLog(toCardID: kept.id)

        try await repository.deleteCard(id: card.id)

        #expect(try await repository.fetchCards(deckID: deck.id) == [kept])
        let logs = try ModelContext(container).fetch(FetchDescriptor<ReviewLogEntity>())
        #expect(logs.map { $0.card?.id } == [kept.id])
    }

    @Test("없는 카드는 삭제할 수 없다")
    func rejectsUnknownCardOnDelete() async throws {
        await #expect(throws: CardRepositoryError.notFound) {
            try await repository.deleteCard(id: UUID())
        }
    }

    @Test("순서를 바꾸면 그 순서대로 불러오고 sortIndex를 0부터 다시 매긴다")
    func reordersCards() async throws {
        var ids: [UUID] = []
        for question in ["하나", "둘", "셋"] {
            ids.append(try await repository.addCard(deckID: deck.id, question: question, answer: "답").id)
        }

        try await repository.reorderCards(deckID: deck.id, orderedIDs: [ids[2], ids[0], ids[1]])

        let cards = try await repository.fetchCards(deckID: deck.id)
        #expect(cards.map(\.question) == ["셋", "하나", "둘"])
        #expect(cards.map(\.sortIndex) == [0, 1, 2])
    }

    @Test("없는 Deck의 순서는 바꿀 수 없다")
    func rejectsUnknownDeckOnReorder() async throws {
        await #expect(throws: CardRepositoryError.notFound) {
            try await repository.reorderCards(deckID: UUID(), orderedIDs: [])
        }
    }

    /// 저장소 밖에서 카드에 채점 기록을 붙인다(ReviewLog 저장소는 #10에서 만든다).
    private func addLog(toCardID id: UUID) throws {
        let context = ModelContext(container)
        let card = try #require(try context.fetch(FetchDescriptor<CardEntity>(predicate: #Predicate { $0.id == id })).first)
        ReviewLogEntity(resultRaw: "known", sourceRaw: "app").card = card
        try context.save()
    }
}
