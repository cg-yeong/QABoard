import Testing
import Data
@testable import QABoard

@Suite("AppContainer")
@MainActor
struct AppContainerTests {
    @Test("UI 테스트 실행 인자가 있으면 메모리 전용 저장소를 쓴다")
    func usesInMemoryStorageForUITesting() {
        #expect(AppContainer.storage(for: ["QABoard", LaunchArgument.uiTesting]) == .inMemory)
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
}
