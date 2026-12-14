import Foundation

/// 셀프 채점 결과
public enum ReviewResult: String, Sendable {
    case known
    case unknown
}

/// 채점이 일어난 곳
public enum ReviewSource: String, Sendable {
    case app
    case widget
}

/// 카드 한 장을 한 번 채점한 기록. 통계와 간격 반복은 이 기록에서 계산한다.
public struct ReviewLog: Equatable, Identifiable, Sendable {
    public let id: UUID
    public let cardID: UUID
    public let reviewedAt: Date
    public let result: ReviewResult
    public let source: ReviewSource

    public init(id: UUID, cardID: UUID, reviewedAt: Date, result: ReviewResult, source: ReviewSource) {
        self.id = id
        self.cardID = cardID
        self.reviewedAt = reviewedAt
        self.result = result
        self.source = source
    }
}
