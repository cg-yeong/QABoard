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
        studySettings = Self.makeStudySettings(for: storage)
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

    /// 메모리 전용 저장소일 때 암기 설정을 담는 UserDefaults suite. 컨테이너를 만들 때마다 비운다.
    private static let inMemoryStudySettingsSuite = "QABoard.inMemory.studySettings"

    /// 실제 저장소면 `UserDefaults.standard`, 메모리 전용 저장소면 매번 비운 별도 suite에 설정을 둔다.
    private static func makeStudySettings(for storage: ModelContainerFactory.Storage) -> any StudySettingsRepository {
        guard storage == .inMemory else { return UserDefaultsStudySettingsRepository() }
        UserDefaults().removePersistentDomain(forName: inMemoryStudySettingsSuite)
        return UserDefaultsStudySettingsRepository(suiteName: inMemoryStudySettingsSuite)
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
