import Testing
@testable import Domain

@Suite("암기 세션 진행")
struct StudySessionTests {
    private let cards = (0..<3).map { Card.stub(sortIndex: $0) }

    @Test("첫 카드를 앞면으로 보여주며 시작한다")
    func startsWithFirstCardFaceUp() {
        let session = StudySession(cards: cards)

        #expect(session.currentCard == cards[0])
        #expect(session.isFlipped == false)
        #expect(session.position == 1)
        #expect(session.total == 3)
        #expect(session.isFinished == false)
    }

    @Test("뒤집을 때마다 앞뒤가 바뀐다")
    func flipTogglesSide() {
        var session = StudySession(cards: cards)

        session.flip()
        #expect(session.isFlipped)

        session.flip()
        #expect(session.isFlipped == false)
    }

    @Test("기본으로는 뒤집은 뒤에만 채점할 수 있다")
    func gradingRequiresFlipByDefault() {
        var session = StudySession(cards: cards)
        #expect(session.canGrade(allowingBeforeFlip: false) == false)

        session.flip()
        #expect(session.canGrade(allowingBeforeFlip: false))
    }

    @Test("뒤집기 전 채점을 허용하면 앞면에서도 채점할 수 있다")
    func gradingBeforeFlipWhenAllowed() {
        let session = StudySession(cards: cards)

        #expect(session.canGrade(allowingBeforeFlip: true))
    }

    @Test("채점하면 다음 카드로 넘어가고 앞면으로 돌아간다")
    func gradingAdvancesToNextCardFaceUp() {
        var session = StudySession(cards: cards)
        session.flip()

        session.grade(.known)

        #expect(session.currentCard == cards[1])
        #expect(session.isFlipped == false)
        #expect(session.position == 2)
    }

    @Test("마지막 카드를 채점하면 끝나고 결과를 센다")
    func finishesAfterLastCardAndCountsResults() {
        var session = StudySession(cards: cards)

        session.grade(.known)
        session.grade(.unknown)
        session.grade(.known)

        #expect(session.isFinished)
        #expect(session.currentCard == nil)
        #expect(session.knownCount == 2)
        #expect(session.unknownCount == 1)
        #expect(session.canGrade(allowingBeforeFlip: true) == false)
    }

    @Test("몰랐던 카드만 세션 순서대로 돌려준다")
    func unknownCardsKeepSessionOrder() {
        var session = StudySession(cards: [cards[2], cards[0], cards[1]])

        session.grade(.unknown)
        session.grade(.known)
        session.grade(.unknown)

        #expect(session.unknownCards == [cards[2], cards[1]])
    }

    @Test("카드가 없으면 바로 끝난 상태다")
    func emptySessionIsFinished() {
        let session = StudySession(cards: [])

        #expect(session.isFinished)
        #expect(session.currentCard == nil)
        #expect(session.total == 0)
    }

    @Test("끝난 뒤의 채점은 아무 일도 하지 않는다")
    func gradingAfterFinishIsIgnored() {
        var session = StudySession(cards: [cards[0]])
        session.grade(.known)

        session.grade(.unknown)

        #expect(session.knownCount == 1)
        #expect(session.unknownCount == 0)
    }
}
