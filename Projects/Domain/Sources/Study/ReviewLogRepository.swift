import Foundation

/// 채점 기록(ReviewLog)을 쌓고 읽는 저장소
public protocol ReviewLogRepository: Sendable {
    /// 카드 한 장의 채점 결과를 기록한다.
    func record(cardID: UUID, result: ReviewResult, source: ReviewSource, reviewedAt: Date) async throws -> ReviewLog
    /// 카드의 채점 기록(`reviewedAt` 오름차순)
    func fetchReviewLogs(cardID: UUID) async throws -> [ReviewLog]
}

public enum ReviewLogRepositoryError: Error, Equatable {
    /// 기록할 카드가 없음
    case notFound
}
