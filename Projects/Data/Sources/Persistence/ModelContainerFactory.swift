import SwiftData

/// 앱의 SwiftData 저장소를 만든다.
public enum ModelContainerFactory {
    public enum Storage: Equatable, Sendable {
        /// 앱과 위젯이 함께 쓰는 App Group 컨테이너
        case appGroup(id: String)
        /// 테스트·미리보기·UI 테스트용
        case inMemory

        /// 앱과 위젯이 공유하는 실제 저장소. 그룹 ID는 entitlements와 같아야 한다.
        public static let sharedAppGroup = Storage.appGroup(id: "group.com.root0.QABoard")
    }

    public static func make(_ storage: Storage) throws -> ModelContainer {
        try ModelContainer(
            for: Schema(versionedSchema: SchemaV1.self),
            migrationPlan: QABoardMigrationPlan.self,
            configurations: configuration(for: storage)
        )
    }

    static func configuration(for storage: Storage) -> ModelConfiguration {
        switch storage {
        case .appGroup(let id):
            ModelConfiguration(groupContainer: .identifier(id))
        case .inMemory:
            ModelConfiguration(isStoredInMemoryOnly: true, groupContainer: .none)
        }
    }
}
