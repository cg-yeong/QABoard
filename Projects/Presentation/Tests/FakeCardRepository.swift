import Foundation
import Domain

/// 메모리에 카드를 두는 가짜 저장소. 호출 기록을 남기고, 다음 한 번의 호출 실패를 흉내 낼 수 있다.
actor FakeCardRepository: CardRepository {
    private(set) var cards: [Card]
    private(set) var deletedIDs: [UUID] = []
    private(set) var reorderedIDs: [UUID]?
    private(set) var fetchCount = 0
    private var failure: (any Error)?

    init(cards: [Card] = []) {
        self.cards = cards
    }

    func failNextCall(with error: any Error) {
        failure = error
    }

    func fetchCards(deckID: UUID) async throws -> [Card] {
        try throwIfFailing()
        fetchCount += 1
        return cards
    }

    func addCard(deckID: UUID, question: String, answer: String) async throws -> Card {
        try throwIfFailing()
        let card = Card.stub(question, answer, sortIndex: cards.count)
        cards.append(card)
        return card
    }

    func updateCard(id: UUID, question: String, answer: String) async throws -> Card {
        try throwIfFailing()
        guard let index = cards.firstIndex(where: { $0.id == id }) else { throw CardRepositoryError.notFound }
        cards[index].question = question
        cards[index].answer = answer
        return cards[index]
    }

    func deleteCard(id: UUID) async throws {
        try throwIfFailing()
        deletedIDs.append(id)
        cards.removeAll { $0.id == id }
    }

    func reorderCards(deckID: UUID, orderedIDs: [UUID]) async throws {
        try throwIfFailing()
        reorderedIDs = orderedIDs
        cards = orderedIDs.compactMap { id in cards.first { $0.id == id } }
    }

    private func throwIfFailing() throws {
        if let failure {
            self.failure = nil
            throw failure
        }
    }
}

extension Card {
    static func stub(_ question: String, _ answer: String = "답", sortIndex: Int = 0) -> Card {
        Card(id: UUID(), question: question, answer: answer, sortIndex: sortIndex, createdAt: .now, updatedAt: .now)
    }
}

struct StubError: Error {}
