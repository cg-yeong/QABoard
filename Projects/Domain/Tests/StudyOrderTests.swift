import Foundation
import Testing
@testable import Domain

@Suite("암기 순서")
struct StudyOrderTests {
    private let cards = (0..<10).map { Card.stub(sortIndex: $0) }

    @Test("순서대로는 sortIndex 순서로 놓는다")
    func originalKeepsSortOrder() {
        var generator = SeededGenerator(seed: 1)

        let arranged = StudyOrder.original.arrange(cards.reversed(), using: &generator)

        #expect(arranged.map(\.sortIndex) == Array(0..<10))
    }

    @Test("섞어서는 주어진 난수 생성기로 섞는다")
    func shuffledUsesGenerator() {
        var generator = SeededGenerator(seed: 42)
        var expectedGenerator = SeededGenerator(seed: 42)

        let arranged = StudyOrder.shuffled.arrange(cards, using: &generator)

        #expect(arranged == cards.shuffled(using: &expectedGenerator))
        #expect(arranged != cards)
    }
}

extension Card {
    static func stub(sortIndex: Int, question: String? = nil) -> Card {
        Card(
            id: UUID(),
            question: question ?? "Q\(sortIndex)",
            answer: "A\(sortIndex)",
            sortIndex: sortIndex,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }
}
