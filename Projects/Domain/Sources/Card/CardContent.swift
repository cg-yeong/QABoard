/// 카드 질문·정답에 관한 규칙
public enum CardContent {
    /// 저장하기 전에 앞뒤의 공백과 줄바꿈을 잘라낸다.
    public static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 공백을 잘라낸 질문과 정답이 모두 비어 있지 않아야 저장할 수 있다.
    public static func isValid(question: String, answer: String) -> Bool {
        !normalized(question).isEmpty && !normalized(answer).isEmpty
    }
}
