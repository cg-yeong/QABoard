import Foundation
import SwiftData

/// 저장소 스키마 1.0.0
///
/// CloudKit 동기화를 나중에 켤 수 있도록 모든 속성에 기본값을 두고 `.unique`를 쓰지 않는다.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [DeckEntity.self, CardEntity.self, ReviewLogEntity.self]
    }

    @Model
    final class DeckEntity {
        var id: UUID = UUID()
        var title: String = ""
        var discriminator: Int = 1
        var createdAt: Date = Date.now
        @Relationship(deleteRule: .cascade, inverse: \CardEntity.deck)
        var cards: [CardEntity]? = []

        init(id: UUID = UUID(), title: String, discriminator: Int, createdAt: Date = .now) {
            self.id = id
            self.title = title
            self.discriminator = discriminator
            self.createdAt = createdAt
        }
    }

    @Model
    final class CardEntity {
        var id: UUID = UUID()
        var question: String = ""
        var answer: String = ""
        var sortIndex: Int = 0
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        var deck: DeckEntity?
        @Relationship(deleteRule: .cascade, inverse: \ReviewLogEntity.card)
        var reviewLogs: [ReviewLogEntity]? = []

        init(id: UUID = UUID(), question: String, answer: String, sortIndex: Int, createdAt: Date = .now) {
            self.id = id
            self.question = question
            self.answer = answer
            self.sortIndex = sortIndex
            self.createdAt = createdAt
            self.updatedAt = createdAt
        }
    }

    /// 채점 기록. 결과와 출처는 CloudKit과 술어(predicate)에서 다루기 쉽도록 문자열로 저장한다.
    @Model
    final class ReviewLogEntity {
        var id: UUID = UUID()
        var reviewedAt: Date = Date.now
        var resultRaw: String = ""
        var sourceRaw: String = ""
        var card: CardEntity?

        init(id: UUID = UUID(), reviewedAt: Date = .now, resultRaw: String, sourceRaw: String) {
            self.id = id
            self.reviewedAt = reviewedAt
            self.resultRaw = resultRaw
            self.sourceRaw = sourceRaw
        }
    }
}

/// 현재 스키마 버전의 모델. 스키마가 바뀌면 이 별칭이 새 버전을 가리키게 한다.
typealias DeckEntity = SchemaV1.DeckEntity
typealias CardEntity = SchemaV1.CardEntity
typealias ReviewLogEntity = SchemaV1.ReviewLogEntity
