import Domain
import Foundation
import SwiftData

/// SwiftData에 Card를 저장하는 저장소
@ModelActor
public actor SwiftDataCardRepository: CardRepository {
    public func fetchCards(deckID: UUID) async throws -> [Card] {
        try cardEntities(inDeck: deckID).map { $0.toDomain() }
    }

    public func addCard(deckID: UUID, question: String, answer: String) async throws -> Card {
        let content = try validContent(question: question, answer: answer)
        let deck = try deckEntity(id: deckID)
        let card = CardEntity(
            question: content.question,
            answer: content.answer,
            sortIndex: (try cardEntities(inDeck: deckID).last?.sortIndex ?? -1) + 1
        )
        modelContext.insert(card)
        card.deck = deck
        try modelContext.save()
        return card.toDomain()
    }

    public func updateCard(id: UUID, question: String, answer: String) async throws -> Card {
        let content = try validContent(question: question, answer: answer)
        let card = try cardEntity(id: id)
        card.question = content.question
        card.answer = content.answer
        card.updatedAt = .now
        try modelContext.save()
        return card.toDomain()
    }

    public func deleteCard(id: UUID) async throws {
        modelContext.delete(try cardEntity(id: id))
        try modelContext.save()
    }

    public func reorderCards(deckID: UUID, orderedIDs: [UUID]) async throws {
        _ = try deckEntity(id: deckID)
        let cards = try cardEntities(inDeck: deckID)
        for (position, id) in orderedIDs.enumerated() {
            cards.first { $0.id == id }?.sortIndex = position
        }
        try modelContext.save()
    }

    /// 공백을 잘라낸 질문과 정답. 하나라도 비어 있으면 `invalidContent`
    private func validContent(question: String, answer: String) throws -> (question: String, answer: String) {
        guard CardContent.isValid(question: question, answer: answer) else {
            throw CardRepositoryError.invalidContent
        }
        return (CardContent.normalized(question), CardContent.normalized(answer))
    }

    private func deckEntity(id: UUID) throws -> DeckEntity {
        let byID = FetchDescriptor<DeckEntity>(predicate: #Predicate { $0.id == id })
        guard let deck = try modelContext.fetch(byID).first else { throw CardRepositoryError.notFound }
        return deck
    }

    private func cardEntity(id: UUID) throws -> CardEntity {
        let byID = FetchDescriptor<CardEntity>(predicate: #Predicate { $0.id == id })
        guard let card = try modelContext.fetch(byID).first else { throw CardRepositoryError.notFound }
        return card
    }

    /// Deck의 카드 엔티티들, `sortIndex` 오름차순
    private func cardEntities(inDeck deckID: UUID) throws -> [CardEntity] {
        let inDeck = FetchDescriptor<CardEntity>(
            predicate: #Predicate { $0.deck?.id == deckID },
            sortBy: [SortDescriptor(\.sortIndex)]
        )
        return try modelContext.fetch(inDeck)
    }
}
