import Foundation
import Domain

/// 메모리에 Deck을 두는 가짜 저장소. 호출 기록을 남기고, 실패를 흉내 낼 수 있다.
actor FakeDeckRepository: DeckRepository {
    private(set) var decks: [Deck]
    private(set) var deletedIDs: [UUID] = []
    private var failure: (any Error)?

    init(decks: [Deck] = []) {
        self.decks = decks
    }

    func failNextCalls(with error: any Error) {
        failure = error
    }

    func fetchDecks() async throws -> [Deck] {
        try throwIfFailing()
        return decks
    }

    func createDeck(title: String) async throws -> Deck {
        try throwIfFailing()
        let title = DeckNaming.normalizedTitle(title)
        let deck = Deck(
            id: UUID(),
            title: title,
            discriminator: DeckNaming.nextDiscriminator(forTitle: title, existing: decks),
            createdAt: .now,
            cards: []
        )
        decks.insert(deck, at: 0)
        return deck
    }

    func renameDeck(id: UUID, title: String) async throws -> Deck {
        try throwIfFailing()
        guard let index = decks.firstIndex(where: { $0.id == id }) else { throw DeckRepositoryError.notFound }
        let old = decks[index]
        let renamed = Deck(id: id, title: title, discriminator: old.discriminator, createdAt: old.createdAt, cards: old.cards)
        decks[index] = renamed
        return renamed
    }

    func deleteDeck(id: UUID) async throws {
        try throwIfFailing()
        deletedIDs.append(id)
        decks.removeAll { $0.id == id }
    }

    private func throwIfFailing() throws {
        if let failure { throw failure }
    }
}

extension Deck {
    static func stub(_ title: String, _ discriminator: Int = 1) -> Deck {
        Deck(id: UUID(), title: title, discriminator: discriminator, createdAt: .now, cards: [])
    }
}
