import Testing
import SwiftData
@testable import Data

@Suite("저장소 팩토리")
struct ModelContainerFactoryTests {
    @Test("App Group 저장소는 해당 그룹 컨테이너에 디스크로 저장한다")
    func appGroupConfiguration() {
        let configuration = ModelContainerFactory.configuration(for: .appGroup(id: "group.test"))

        // GroupContainer는 Equatable이 아니므로 같은 값으로 만든 것과 표현을 비교한다.
        let expected = ModelConfiguration.GroupContainer.identifier("group.test")
        #expect(String(describing: configuration.groupContainer) == String(describing: expected))
        #expect(configuration.isStoredInMemoryOnly == false)
    }

    @Test("메모리 전용 저장소는 디스크에 저장하지 않는다")
    func inMemoryConfiguration() {
        let configuration = ModelContainerFactory.configuration(for: .inMemory)

        #expect(configuration.isStoredInMemoryOnly)
    }

    @Test("컨테이너는 앱의 마이그레이션 계획을 사용한다")
    func usesMigrationPlan() throws {
        let container = try ModelContainerFactory.make(.inMemory)
        let plan = try #require(container.migrationPlan)

        #expect(ObjectIdentifier(plan) == ObjectIdentifier(QABoardMigrationPlan.self))
    }
}
