import Domain
import Foundation
import SwiftData

/// SwiftData에 Deck을 저장하는 저장소
@ModelActor
public actor SwiftDataDeckRepository: DeckRepository {
    public func fetchDecks() async throws -> [Deck] {
        let newestFirst = FetchDescriptor<DeckEntity>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return try modelContext.fetch(newestFirst).map { $0.toDomain() }
    }

    public func createDeck(title: String) async throws -> Deck {
        let title = try validTitle(title)
        let entity = DeckEntity(title: title, discriminator: try discriminator(forNewTitle: title))
        modelContext.insert(entity)
        try modelContext.save()
        return entity.toDomain()
    }

    public func renameDeck(id: UUID, title: String) async throws -> Deck {
        let title = try validTitle(title)
        let entity = try deckEntity(id: id)
        guard entity.title != title else { return entity.toDomain() }
        entity.discriminator = try discriminator(forNewTitle: title)
        entity.title = title
        try modelContext.save()
        return entity.toDomain()
    }

    public func deleteDeck(id: UUID) async throws {
        modelContext.delete(try deckEntity(id: id))
        try modelContext.save()
    }

    /// 공백을 잘라낸 제목. 비어 있으면 `invalidTitle`
    private func validTitle(_ title: String) throws -> String {
        guard DeckNaming.isValidTitle(title) else { throw DeckRepositoryError.invalidTitle }
        return DeckNaming.normalizedTitle(title)
    }

    private func deckEntity(id: UUID) throws -> DeckEntity {
        let byID = FetchDescriptor<DeckEntity>(predicate: #Predicate { $0.id == id })
        guard let entity = try modelContext.fetch(byID).first else { throw DeckRepositoryError.notFound }
        return entity
    }

    /// 이 제목으로 새로 들어올 Deck이 받을 구분 번호
    private func discriminator(forNewTitle title: String) throws -> Int {
        let sameTitle = FetchDescriptor<DeckEntity>(predicate: #Predicate { $0.title == title })
        let decks = try modelContext.fetch(sameTitle).map { $0.toDomain() }
        return DeckNaming.nextDiscriminator(forTitle: title, existing: decks)
    }
}
