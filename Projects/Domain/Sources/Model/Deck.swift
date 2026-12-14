import Foundation

/// 카드 묶음(문제모음)
public struct Deck: Equatable, Identifiable, Sendable {
    public let id: UUID
    public var title: String
    /// 같은 제목의 Deck을 구분하는 번호. 한 번 정해지면 바뀌지 않는다.
    public let discriminator: Int
    public let createdAt: Date
    /// `sortIndex` 오름차순
    public var cards: [Card]

    public init(id: UUID, title: String, discriminator: Int, createdAt: Date, cards: [Card]) {
        self.id = id
        self.title = title
        self.discriminator = discriminator
        self.createdAt = createdAt
        self.cards = cards
    }
}
