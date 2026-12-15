import Data
import Domain
import Foundation
import Presentation
import SwiftData

/// 앱의 의존성 조립 지점
@MainActor
final class AppContainer {
    let modelContainer: ModelContainer
    let deckRepository: any DeckRepository
    let cardRepository: any CardRepository

    init(storage: ModelContainerFactory.Storage) throws {
        modelContainer = try ModelContainerFactory.make(storage)
        deckRepository = SwiftDataDeckRepository(modelContainer: modelContainer)
        cardRepository = SwiftDataCardRepository(modelContainer: modelContainer)
    }

    static func storage(for arguments: [String]) -> ModelContainerFactory.Storage {
        arguments.contains(LaunchArgument.uiTesting) ? .inMemory : .sharedAppGroup
    }

    func makeDeckListViewModel() -> DeckListViewModel {
        DeckListViewModel(repository: deckRepository)
    }

    func makeDeckDetailViewModel(deckID: UUID, title: String) -> DeckDetailViewModel {
        DeckDetailViewModel(deckID: deckID, title: title, repository: cardRepository)
    }
}
