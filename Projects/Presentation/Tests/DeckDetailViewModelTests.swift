import Foundation
import Testing
import Domain
@testable import Presentation

@Suite("Deck 상세 ViewModel")
@MainActor
struct DeckDetailViewModelTests {
    let deckID = UUID()

    @Test("불러오면 Deck 제목과 카드 행이 순서대로 담긴다")
    func loadShowsCards() async {
        let cards = [Card.stub("apple", "사과"), .stub("banana", "바나나", sortIndex: 1)]
        let viewModel = DeckDetailViewModel(deckID: deckID, title: "영단어", repository: FakeCardRepository(cards: cards))

        await viewModel.load()

        #expect(viewModel.uiState.title == "영단어")
        #expect(viewModel.uiState.rows == [
            DeckDetailUiState.Row(id: cards[0].id, question: "apple", answer: "사과"),
            DeckDetailUiState.Row(id: cards[1].id, question: "banana", answer: "바나나"),
        ])
    }

    @Test("삭제하면 확인 없이 바로 지우고 목록에서 사라진다")
    func deletesImmediately() async {
        let target = Card.stub("apple")
        let kept = Card.stub("banana", sortIndex: 1)
        let repository = FakeCardRepository(cards: [target, kept])
        let viewModel = makeViewModel(repository)
        await viewModel.load()

        await viewModel.delete(id: target.id)

        #expect(await repository.deletedIDs == [target.id])
        #expect(viewModel.uiState.rows.map(\.id) == [kept.id])
    }

    @Test("옮기면 행 순서를 바꾸고 새 순서를 저장한다")
    func movesCard() async {
        let cards = [Card.stub("하나"), .stub("둘", sortIndex: 1), .stub("셋", sortIndex: 2)]
        let repository = FakeCardRepository(cards: cards)
        let viewModel = makeViewModel(repository)
        await viewModel.load()

        await viewModel.move(fromOffsets: IndexSet(integer: 2), toOffset: 0)

        let expected = [cards[2].id, cards[0].id, cards[1].id]
        #expect(viewModel.uiState.rows.map(\.id) == expected)
        #expect(await repository.reorderedIDs == expected)
    }

    @Test("추가·수정을 요청하면 입력 시트 요청이 생긴다")
    func requestsEditor() async {
        let card = Card.stub("apple")
        let viewModel = makeViewModel(FakeCardRepository(cards: [card]))
        await viewModel.load()

        viewModel.startAdding()
        #expect(viewModel.uiState.editor == .add)

        viewModel.startEditing(id: card.id)
        #expect(viewModel.uiState.editor == .edit(card.id))
    }

    @Test("열린 입력 요청에 맞는 카드 입력 ViewModel을 만든다")
    func makesEditorViewModelForRequest() async {
        let card = Card.stub("apple", "사과")
        let viewModel = makeViewModel(FakeCardRepository(cards: [card]))
        await viewModel.load()
        #expect(viewModel.makeCardEditorViewModel() == nil)

        viewModel.startAdding()
        #expect(viewModel.makeCardEditorViewModel()?.mode == .add(deckID: deckID))

        viewModel.startEditing(id: card.id)
        #expect(viewModel.makeCardEditorViewModel()?.mode == .edit(card))
    }

    @Test("입력 시트가 닫히면 요청을 비우고 카드를 다시 불러온다")
    func reloadsWhenEditorCloses() async {
        let repository = FakeCardRepository()
        let viewModel = makeViewModel(repository)
        await viewModel.load()
        viewModel.startAdding()
        _ = try? await repository.addCard(deckID: deckID, question: "apple", answer: "사과")

        await viewModel.editorDidClose()

        #expect(viewModel.uiState.editor == nil)
        #expect(viewModel.uiState.rows.map(\.question) == ["apple"])
    }

    @Test("불러오기에 실패하면 실패를 알리고, 닫으면 알림이 사라진다")
    func reportsLoadFailure() async {
        let repository = FakeCardRepository()
        await repository.failNextCall(with: StubError())
        let viewModel = makeViewModel(repository)

        await viewModel.load()
        #expect(viewModel.uiState.failure == .load)

        viewModel.dismissFailure()
        #expect(viewModel.uiState.failure == nil)
    }

    @Test("삭제에 실패하면 알리고 저장된 목록으로 되돌린다")
    func reportsDeleteFailure() async {
        let cards = [Card.stub("apple"), .stub("banana", sortIndex: 1)]
        let repository = FakeCardRepository(cards: cards)
        let viewModel = makeViewModel(repository)
        await viewModel.load()
        await repository.failNextCall(with: StubError())

        await viewModel.delete(id: cards[0].id)

        #expect(viewModel.uiState.failure == .delete)
        #expect(viewModel.uiState.rows.map(\.id) == cards.map(\.id))
    }

    @Test("순서 저장에 실패하면 알리고 저장된 순서로 되돌린다")
    func reportsReorderFailure() async {
        let cards = [Card.stub("하나"), .stub("둘", sortIndex: 1)]
        let repository = FakeCardRepository(cards: cards)
        let viewModel = makeViewModel(repository)
        await viewModel.load()
        await repository.failNextCall(with: StubError())

        await viewModel.move(fromOffsets: IndexSet(integer: 1), toOffset: 0)

        #expect(viewModel.uiState.failure == .reorder)
        #expect(viewModel.uiState.rows.map(\.id) == cards.map(\.id))
    }

    private func makeViewModel(_ repository: FakeCardRepository) -> DeckDetailViewModel {
        DeckDetailViewModel(deckID: deckID, title: "영단어", repository: repository)
    }
}
