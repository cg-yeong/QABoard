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
    let reviewLogRepository: any ReviewLogRepository
    let studySettings: any StudySettingsRepository

    init(storage: ModelContainerFactory.Storage) throws {
        modelContainer = try ModelContainerFactory.make(storage)
        deckRepository = SwiftDataDeckRepository(modelContainer: modelContainer)
        cardRepository = SwiftDataCardRepository(modelContainer: modelContainer)
        reviewLogRepository = SwiftDataReviewLogRepository(modelContainer: modelContainer)
        studySettings = UserDefaultsStudySettingsRepository()
    }

    /// UI 테스트로 실행되거나 단위 테스트를 위해 앱이 띄워지면 실제 저장소 대신 메모리 전용 저장소를 쓴다.
    static func storage(
        for arguments: [String],
        environment: [String: String] = [:]
    ) -> ModelContainerFactory.Storage {
        let isUITesting = arguments.contains(LaunchArgument.uiTesting)
        let isHostingUnitTests = environment["XCTestConfigurationFilePath"] != nil
        return isUITesting || isHostingUnitTests ? .inMemory : .sharedAppGroup
    }

    func makeDeckListViewModel() -> DeckListViewModel {
        DeckListViewModel(repository: deckRepository)
    }

    func makeDeckDetailViewModel(deckID: UUID, title: String) -> DeckDetailViewModel {
        DeckDetailViewModel(
            deckID: deckID,
            title: title,
            repository: cardRepository,
            reviewLogRepository: reviewLogRepository,
            studySettings: studySettings
        )
    }
}
