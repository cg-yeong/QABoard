import Data
import Domain
import Presentation
import SwiftData

/// 앱의 의존성 조립 지점
@MainActor
final class AppContainer {
    let modelContainer: ModelContainer
    let deckRepository: any DeckRepository

    init(storage: ModelContainerFactory.Storage) throws {
        modelContainer = try ModelContainerFactory.make(storage)
        deckRepository = SwiftDataDeckRepository(modelContainer: modelContainer)
    }

    static func storage(for arguments: [String]) -> ModelContainerFactory.Storage {
        arguments.contains(LaunchArgument.uiTesting) ? .inMemory : .sharedAppGroup
    }

    func makeDeckListViewModel() -> DeckListViewModel {
        DeckListViewModel(repository: deckRepository)
    }
}
