import Testing
import Data
import Presentation
@testable import QABoard

@Suite("AppContainer")
@MainActor
struct AppContainerTests {
    @Test("UI 테스트 실행 인자가 있으면 메모리 전용 저장소를 쓴다")
    func usesInMemoryStorageForUITesting() {
        #expect(AppContainer.storage(for: ["QABoard", LaunchArgument.uiTesting]) == .inMemory)
    }

    @Test("단위 테스트를 위해 앱이 실행되면 메모리 전용 저장소를 쓴다")
    func usesInMemoryStorageWhenHostingUnitTests() {
        let environment = ["XCTestConfigurationFilePath": "/tmp/QABoardTests.xctestconfiguration"]

        #expect(AppContainer.storage(for: ["QABoard"], environment: environment) == .inMemory)
    }

    @Test("실행 인자가 없으면 App Group 저장소를 쓴다")
    func usesSharedAppGroupByDefault() {
        #expect(AppContainer.storage(for: ["QABoard"]) == .sharedAppGroup)
        #expect(ModelContainerFactory.Storage.sharedAppGroup == .appGroup(id: "group.com.root0.QABoard"))
    }

    @Test("선택한 저장소로 SwiftData 컨테이너를 만든다")
    func buildsModelContainer() throws {
        let container = try AppContainer(storage: .inMemory)

        #expect(container.modelContainer.configurations.first?.isStoredInMemoryOnly == true)
    }

    @Test("Deck 목록 ViewModel은 컨테이너의 저장소를 쓴다")
    func deckListViewModelUsesContainerRepository() async throws {
        let container = try AppContainer(storage: .inMemory)
        _ = try await container.deckRepository.createDeck(title: "영단어")
        let viewModel = container.makeDeckListViewModel()

        await viewModel.load()

        #expect(viewModel.uiState.rows.map(\.displayTitle) == ["영단어"])
    }

    @Test("Deck 상세 ViewModel은 컨테이너의 카드 저장소를 쓴다")
    func deckDetailViewModelUsesContainerRepository() async throws {
        let container = try AppContainer(storage: .inMemory)
        let deck = try await container.deckRepository.createDeck(title: "영단어")
        _ = try await container.cardRepository.addCard(deckID: deck.id, question: "apple", answer: "사과")
        let viewModel = container.makeDeckDetailViewModel(deckID: deck.id, title: "영단어")

        await viewModel.load()

        #expect(viewModel.uiState.rows.map(\.question) == ["apple"])
    }
}
