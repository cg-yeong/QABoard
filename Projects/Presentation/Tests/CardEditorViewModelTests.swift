import Foundation
import Testing
import Domain
@testable import Presentation

@Suite("카드 입력 ViewModel")
@MainActor
struct CardEditorViewModelTests {
    let deckID = UUID()

    @Test("추가 모드는 빈 칸으로 시작하고, 질문과 정답이 모두 있어야 저장할 수 있다")
    func addModeRequiresBothFields() {
        let viewModel = CardEditorViewModel(mode: .add(deckID: deckID), repository: FakeCardRepository())
        #expect(viewModel.uiState.question == "")
        #expect(viewModel.uiState.answer == "")
        #expect(viewModel.uiState.canSave == false)

        viewModel.updateQuestion("apple")
        viewModel.updateAnswer("  ")
        #expect(viewModel.uiState.canSave == false)

        viewModel.updateAnswer("사과")
        #expect(viewModel.uiState.canSave == true)
    }

    @Test("추가 모드에서 저장하면 카드를 추가하고 칸을 비운 채 계속 입력한다")
    func addingKeepsEditorOpen() async {
        let repository = FakeCardRepository()
        let viewModel = CardEditorViewModel(mode: .add(deckID: deckID), repository: repository)

        viewModel.updateQuestion("apple")
        viewModel.updateAnswer("사과")
        await viewModel.save()

        #expect(await repository.cards.map(\.question) == ["apple"])
        #expect(viewModel.uiState.question == "")
        #expect(viewModel.uiState.answer == "")
        #expect(viewModel.uiState.addedCount == 1)
        #expect(viewModel.uiState.isFinished == false)
    }

    @Test("수정 모드는 기존 내용으로 시작하고, 저장하면 수정한 뒤 닫는다")
    func editingUpdatesAndFinishes() async {
        let card = Card.stub("apple", "사과")
        let repository = FakeCardRepository(cards: [card])
        let viewModel = CardEditorViewModel(mode: .edit(card), repository: repository)
        #expect(viewModel.uiState.question == "apple")
        #expect(viewModel.uiState.answer == "사과")

        viewModel.updateAnswer("사과(과일)")
        await viewModel.save()

        #expect(await repository.cards.map(\.answer) == ["사과(과일)"])
        #expect(viewModel.uiState.isFinished)
    }

    @Test("닫으면 저장하지 않고 끝낸다")
    func closingDoesNotSave() async {
        let repository = FakeCardRepository()
        let viewModel = CardEditorViewModel(mode: .add(deckID: deckID), repository: repository)
        viewModel.updateQuestion("apple")
        viewModel.updateAnswer("사과")

        viewModel.close()

        #expect(viewModel.uiState.isFinished)
        #expect(await repository.cards.isEmpty)
    }

    @Test("저장에 실패하면 알리고 입력한 내용을 그대로 둔다")
    func reportsSaveFailure() async {
        let repository = FakeCardRepository()
        await repository.failNextCall(with: StubError())
        let viewModel = CardEditorViewModel(mode: .add(deckID: deckID), repository: repository)
        viewModel.updateQuestion("apple")
        viewModel.updateAnswer("사과")

        await viewModel.save()

        #expect(viewModel.uiState.failure == .save)
        #expect(viewModel.uiState.question == "apple")
        #expect(viewModel.uiState.addedCount == 0)

        viewModel.dismissFailure()
        #expect(viewModel.uiState.failure == nil)
    }

    @Test("질문이나 정답이 비어 있으면 저장하지 않는다")
    func savingInvalidContentDoesNothing() async {
        let repository = FakeCardRepository()
        let viewModel = CardEditorViewModel(mode: .add(deckID: deckID), repository: repository)
        viewModel.updateQuestion("apple")

        await viewModel.save()

        #expect(await repository.cards.isEmpty)
        #expect(viewModel.uiState.addedCount == 0)
    }
}
