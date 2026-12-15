import Foundation
import SwiftData
import Testing
import Domain
@testable import Data

@Suite("SwiftData Deck 저장소")
struct SwiftDataDeckRepositoryTests {
    let container: ModelContainer
    let repository: SwiftDataDeckRepository

    init() throws {
        container = try ModelContainerFactory.make(.inMemory)
        repository = SwiftDataDeckRepository(modelContainer: container)
    }

    @Test("만든 Deck을 다시 불러올 수 있고, 제목은 공백을 잘라 저장한다")
    func createsAndFetchesDeck() async throws {
        let created = try await repository.createDeck(title: "  영단어 ")

        let decks = try await repository.fetchDecks()

        #expect(created.title == "영단어")
        #expect(created.discriminator == 1)
        #expect(decks == [created])
    }

    @Test("목록은 최근에 만든 Deck부터 보여준다")
    func fetchesNewestFirst() async throws {
        for title in ["첫째", "둘째", "셋째"] {
            _ = try await repository.createDeck(title: title)
        }

        let titles = try await repository.fetchDecks().map(\.title)

        #expect(titles == ["셋째", "둘째", "첫째"])
    }

    @Test("같은 제목으로 만들면 다음 구분 번호를 받는다")
    func assignsNextDiscriminatorForSameTitle() async throws {
        _ = try await repository.createDeck(title: "영단어")

        let second = try await repository.createDeck(title: "영단어 ")

        #expect(second.discriminator == 2)
    }

    @Test("공백뿐인 제목으로는 만들 수 없다")
    func rejectsBlankTitle() async throws {
        await #expect(throws: DeckRepositoryError.invalidTitle) {
            try await repository.createDeck(title: "   ")
        }
        #expect(try await repository.fetchDecks().isEmpty)
    }

    @Test("이름을 바꾸면 새 제목 기준으로 구분 번호를 다시 받는다")
    func renameAssignsDiscriminatorForNewTitle() async throws {
        _ = try await repository.createDeck(title: "영단어")
        let math = try await repository.createDeck(title: "수학")

        let renamed = try await repository.renameDeck(id: math.id, title: " 영단어")

        #expect(renamed.id == math.id)
        #expect(renamed.title == "영단어")
        #expect(renamed.discriminator == 2)
        #expect(try await repository.fetchDecks().first { $0.id == math.id } == renamed)
    }

    @Test("같은 제목으로 이름을 바꾸면 구분 번호를 그대로 둔다")
    func renameToSameTitleKeepsDiscriminator() async throws {
        _ = try await repository.createDeck(title: "영단어")
        let second = try await repository.createDeck(title: "영단어")

        let renamed = try await repository.renameDeck(id: second.id, title: "영단어  ")

        #expect(renamed.discriminator == 2)
    }

    @Test("공백뿐인 제목으로는 이름을 바꿀 수 없다")
    func rejectsBlankRename() async throws {
        let deck = try await repository.createDeck(title: "영단어")

        await #expect(throws: DeckRepositoryError.invalidTitle) {
            try await repository.renameDeck(id: deck.id, title: " ")
        }
        #expect(try await repository.fetchDecks().map(\.title) == ["영단어"])
    }

    @Test("Deck을 삭제하면 목록에서 사라지고 그 Card와 ReviewLog도 함께 지워진다")
    func deletesDeckWithCardsAndLogs() async throws {
        let deck = try await repository.createDeck(title: "영단어")
        let kept = try await repository.createDeck(title: "수학")
        try addCardWithLog(toDeckID: deck.id)

        try await repository.deleteDeck(id: deck.id)

        let context = ModelContext(container)
        #expect(try await repository.fetchDecks() == [kept])
        #expect(try context.fetchCount(FetchDescriptor<CardEntity>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<ReviewLogEntity>()) == 0)
    }

    @Test("없는 Deck은 이름을 바꾸거나 삭제할 수 없다")
    func rejectsUnknownDeck() async throws {
        let unknownID = UUID()

        await #expect(throws: DeckRepositoryError.notFound) {
            try await repository.renameDeck(id: unknownID, title: "영단어")
        }
        await #expect(throws: DeckRepositoryError.notFound) {
            try await repository.deleteDeck(id: unknownID)
        }
    }

    /// 저장소 밖에서 Deck에 Card 한 장과 그 ReviewLog를 붙인다(Card 저장소는 #9에서 만든다).
    private func addCardWithLog(toDeckID id: UUID) throws {
        let context = ModelContext(container)
        let deck = try #require(try context.fetch(FetchDescriptor<DeckEntity>(predicate: #Predicate { $0.id == id })).first)
        let card = CardEntity(question: "Q", answer: "A", sortIndex: 0)
        card.deck = deck
        ReviewLogEntity(resultRaw: "known", sourceRaw: "app").card = card
        try context.save()
    }
}
