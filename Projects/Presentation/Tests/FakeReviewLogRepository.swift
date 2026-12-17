import Foundation
import Domain

/// 채점 기록을 메모리에 쌓는 가짜 저장소. 다음 한 번의 호출 실패를 흉내 낼 수 있다.
actor FakeReviewLogRepository: ReviewLogRepository {
    private(set) var logs: [ReviewLog] = []
    private var failure: (any Error)?

    func failNextCall(with error: any Error) {
        failure = error
    }

    func record(cardID: UUID, result: ReviewResult, source: ReviewSource, reviewedAt: Date) async throws -> ReviewLog {
        if let failure {
            self.failure = nil
            throw failure
        }
        let log = ReviewLog(id: UUID(), cardID: cardID, reviewedAt: reviewedAt, result: result, source: source)
        logs.append(log)
        return log
    }

    func fetchReviewLogs(cardID: UUID) async throws -> [ReviewLog] {
        logs.filter { $0.cardID == cardID }
    }
}
