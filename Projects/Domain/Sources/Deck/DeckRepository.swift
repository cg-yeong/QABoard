import Foundation

/// Deck을 저장하고 불러오는 저장소. 데이터 레이어가 구현한다.
public protocol DeckRepository: Sendable {
    func fetchDecks() async throws -> [Deck]
    func createDeck(title: String) async throws -> Deck
    func renameDeck(id: UUID, title: String) async throws -> Deck
    /// Deck과 그 Card·ReviewLog를 영구 삭제한다.
    func deleteDeck(id: UUID) async throws
}

public enum DeckRepositoryError: Error, Equatable {
    /// 공백을 잘라낸 제목이 비어 있음
    case invalidTitle
    /// 해당 id의 Deck이 없음
    case notFound
}
