import Domain
import Foundation
import SwiftData

/// SwiftData에 채점 기록을 저장하는 저장소
@ModelActor
public actor SwiftDataReviewLogRepository: ReviewLogRepository {
    public func record(cardID: UUID, result: ReviewResult, source: ReviewSource, reviewedAt: Date) async throws -> ReviewLog {
        let card = try cardEntity(id: cardID)
        let log = ReviewLogEntity(reviewedAt: reviewedAt, resultRaw: result.rawValue, sourceRaw: source.rawValue)
        modelContext.insert(log)
        log.card = card
        try modelContext.save()
        return ReviewLog(id: log.id, cardID: cardID, reviewedAt: reviewedAt, result: result, source: source)
    }

    public func fetchReviewLogs(cardID: UUID) async throws -> [ReviewLog] {
        let descriptor = FetchDescriptor<ReviewLogEntity>(
            predicate: #Predicate { $0.card?.id == cardID },
            sortBy: [SortDescriptor(\.reviewedAt)]
        )
        return try modelContext.fetch(descriptor).compactMap { $0.toDomain() }
    }

    private func cardEntity(id: UUID) throws -> CardEntity {
        let byID = FetchDescriptor<CardEntity>(predicate: #Predicate { $0.id == id })
        guard let card = try modelContext.fetch(byID).first else { throw ReviewLogRepositoryError.notFound }
        return card
    }
}
