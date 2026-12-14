import SwiftData

/// 스키마 버전 간 마이그레이션 순서. 새 스키마를 추가하면 `schemas`와 `stages`를 함께 늘린다.
enum QABoardMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
