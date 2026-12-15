/// Deck 제목과 구분 번호에 관한 규칙
public enum DeckNaming {
    /// 저장하기 전에 제목 앞뒤의 공백과 줄바꿈을 잘라낸다.
    public static func normalizedTitle(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 공백을 잘라낸 제목이 비어 있지 않아야 저장할 수 있다.
    public static func isValidTitle(_ title: String) -> Bool {
        !normalizedTitle(title).isEmpty
    }

    /// 새 Deck이나 이름을 바꾼 Deck이 받을 구분 번호.
    /// 같은 제목(대소문자 구분)의 Deck이 아직 쓰지 않은 가장 작은 번호(1부터)다.
    public static func nextDiscriminator(forTitle title: String, existing: [Deck]) -> Int {
        let used = Set(decks(titled: title, in: existing).map(\.discriminator))
        var candidate = 1
        while used.contains(candidate) {
            candidate += 1
        }
        return candidate
    }

    /// 화면에 보여줄 Deck 제목. 같은 제목의 Deck이 둘 이상일 때만 `제목#구분번호`로 구분한다.
    public static func displayTitle(of deck: Deck, among decks: [Deck]) -> String {
        let sameTitleCount = Self.decks(titled: deck.title, in: decks).count
        return sameTitleCount > 1 ? "\(deck.title)#\(deck.discriminator)" : deck.title
    }

    /// 제목이 정확히 같은(대소문자 구분) Deck들
    private static func decks(titled title: String, in decks: [Deck]) -> [Deck] {
        decks.filter { $0.title == title }
    }
}
