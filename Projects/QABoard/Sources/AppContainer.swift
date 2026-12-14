import Data
import SwiftData

/// 앱의 의존성 조립 지점
@MainActor
final class AppContainer {
    let modelContainer: ModelContainer

    init(storage: ModelContainerFactory.Storage) throws {
        modelContainer = try ModelContainerFactory.make(storage)
    }

    static func storage(for arguments: [String]) -> ModelContainerFactory.Storage {
        arguments.contains(LaunchArgument.uiTesting) ? .inMemory : .sharedAppGroup
    }
}
