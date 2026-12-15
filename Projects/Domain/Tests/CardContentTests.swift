import Testing
@testable import Domain

@Suite("카드 내용 규칙")
struct CardContentTests {
    @Test("질문·정답 앞뒤의 공백과 줄바꿈을 잘라낸다")
    func normalizesText() {
        #expect(CardContent.normalized("\n  apple의 뜻은? ") == "apple의 뜻은?")
    }

    @Test("질문과 정답이 모두 공백을 잘라도 비어 있지 않아야 저장할 수 있다", arguments: [
        ("apple", "사과", true),
        (" apple ", "\n사과", true),
        ("", "사과", false),
        ("apple", "  ", false),
        (" \n", "\n ", false),
    ])
    func validatesContent(question: String, answer: String, isValid: Bool) {
        #expect(CardContent.isValid(question: question, answer: answer) == isValid)
    }
}
