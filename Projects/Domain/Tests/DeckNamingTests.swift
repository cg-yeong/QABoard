import Foundation
import Testing
@testable import Domain

@Suite("Deck 제목 규칙")
struct DeckNamingTests {
    @Test("제목 앞뒤의 공백과 줄바꿈을 잘라낸다")
    func normalizesTitle() {
        #expect(DeckNaming.normalizedTitle("  영단어 \n") == "영단어")
    }

    @Test("공백을 잘라낸 제목이 비어 있으면 유효하지 않다", arguments: [
        ("영단어", true),
        ("  a ", true),
        ("", false),
        ("   \n ", false),
    ])
    func validatesTitle(title: String, isValid: Bool) {
        #expect(DeckNaming.isValidTitle(title) == isValid)
    }

    @Test("같은 제목의 Deck이 없으면 구분 번호 1을 받는다")
    func firstDiscriminatorIsOne() {
        let existing = [deck("수학", 1)]

        #expect(DeckNaming.nextDiscriminator(forTitle: "영단어", existing: existing) == 1)
    }

    @Test("같은 제목의 Deck이 쓰지 않은 가장 작은 구분 번호를 받는다", arguments: [
        ([1, 2], 3),
        ([2, 3], 1),
        ([1, 3], 2),
    ])
    func takesSmallestUnusedDiscriminator(used: [Int], expected: Int) {
        let existing = used.map { deck("영단어", $0) } + [deck("수학", expected)]

        #expect(DeckNaming.nextDiscriminator(forTitle: "영단어", existing: existing) == expected)
    }

    @Test("대소문자가 다르면 다른 제목으로 본다")
    func discriminatorIsCaseSensitive() {
        let existing = [deck("Apple", 1)]

        #expect(DeckNaming.nextDiscriminator(forTitle: "apple", existing: existing) == 1)
    }

    @Test("같은 제목의 Deck이 하나뿐이면 구분 번호 없이 제목만 보여준다")
    func displaysPlainTitleWhenUnique() {
        let target = deck("영단어", 2)
        let decks = [target, deck("수학", 1)]

        #expect(DeckNaming.displayTitle(of: target, among: decks) == "영단어")
    }

    @Test("같은 제목의 Deck이 둘 이상이면 제목 뒤에 #구분 번호를 붙인다")
    func displaysDiscriminatorWhenDuplicated() {
        let target = deck("영단어", 2)
        let decks = [deck("영단어", 1), target]

        #expect(DeckNaming.displayTitle(of: target, among: decks) == "영단어#2")
    }

    private func deck(_ title: String, _ discriminator: Int) -> Deck {
        Deck(id: UUID(), title: title, discriminator: discriminator, createdAt: .now, cards: [])
    }
}
