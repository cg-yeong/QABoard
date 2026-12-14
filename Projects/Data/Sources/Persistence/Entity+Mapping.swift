import Domain

extension CardEntity {
    func toDomain() -> Card {
        Card(id: id, question: question, answer: answer, sortIndex: sortIndex, createdAt: createdAt, updatedAt: updatedAt)
    }
}

extension DeckEntity {
    func toDomain() -> Deck {
        Deck(
            id: id,
            title: title,
            discriminator: discriminator,
            createdAt: createdAt,
            cards: (cards ?? []).map { $0.toDomain() }.sorted { $0.sortIndex < $1.sortIndex }
        )
    }
}

extension ReviewLogEntity {
    /// 카드가 연결되어 있지 않거나 저장된 문자열을 해석할 수 없으면 `nil`
    func toDomain() -> ReviewLog? {
        guard let cardID = card?.id,
              let result = ReviewResult(rawValue: resultRaw),
              let source = ReviewSource(rawValue: sourceRaw)
        else { return nil }
        return ReviewLog(id: id, cardID: cardID, reviewedAt: reviewedAt, result: result, source: source)
    }
}
