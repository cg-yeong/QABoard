import Foundation

/// Deck에 속한 Card를 저장하고 불러오는 저장소. 데이터 레이어가 구현한다.
public protocol CardRepository: Sendable {
    /// `sortIndex` 오름차순
    func fetchCards(deckID: UUID) async throws -> [Card]
    func addCard(deckID: UUID, question: String, answer: String) async throws -> Card
    func updateCard(id: UUID, question: String, answer: String) async throws -> Card
    /// 카드와 그 ReviewLog를 영구 삭제한다.
    func deleteCard(id: UUID) async throws
    /// `orderedIDs` 순서대로 카드의 `sortIndex`를 0부터 다시 매긴다.
    func reorderCards(deckID: UUID, orderedIDs: [UUID]) async throws
}

public enum CardRepositoryError: Error, Equatable {
    /// 공백을 잘라낸 질문이나 정답이 비어 있음
    case invalidContent
    /// 해당 id의 Deck이나 Card가 없음
    case notFound
}
