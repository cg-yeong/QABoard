import Foundation

/// 질문 하나와 정답 하나로 이루어진 암기 카드
public struct Card: Equatable, Identifiable, Sendable {
    public let id: UUID
    public var question: String
    public var answer: String
    /// Deck 안에서의 표시 순서(오름차순)
    public var sortIndex: Int
    public let createdAt: Date
    public var updatedAt: Date

    public init(id: UUID, question: String, answer: String, sortIndex: Int, createdAt: Date, updatedAt: Date) {
        self.id = id
        self.question = question
        self.answer = answer
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
