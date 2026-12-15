import Foundation
import Testing
import Domain
@testable import Presentation

@Suite("Deck 목록 ViewModel")
@MainActor
struct DeckListViewModelTests {
    @Test("불러오면 각 Deck의 표시 제목이 목록에 담긴다")
    func loadShowsDisplayTitles() async {
        let repository = FakeDeckRepository(decks: [.stub("영단어", 2), .stub("수학"), .stub("영단어", 1)])
        let viewModel = DeckListViewModel(repository: repository)

        await viewModel.load()

        #expect(viewModel.uiState.rows.map(\.displayTitle) == ["영단어#2", "수학", "영단어#1"])
    }

    @Test("만들기를 시작하면 빈 입력창이 열리고, 공백만 있으면 저장할 수 없다")
    func creatingRequiresNonBlankTitle() {
        let viewModel = DeckListViewModel(repository: FakeDeckRepository())

        viewModel.startCreating()
        #expect(viewModel.uiState.editor == DeckListUiState.Editor(mode: .create, title: ""))
        #expect(viewModel.uiState.editor?.canSave == false)

        viewModel.updateEditorTitle("   ")
        #expect(viewModel.uiState.editor?.canSave == false)

        viewModel.updateEditorTitle("영단어")
        #expect(viewModel.uiState.editor?.canSave == true)
    }

    @Test("저장하면 Deck을 만들고 입력창을 닫은 뒤 목록을 다시 불러온다")
    func savingCreatesDeck() async {
        let repository = FakeDeckRepository(decks: [.stub("영단어")])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()

        viewModel.startCreating()
        viewModel.updateEditorTitle("영단어")
        await viewModel.saveEditor()

        #expect(viewModel.uiState.editor == nil)
        #expect(viewModel.uiState.rows.map(\.displayTitle) == ["영단어#2", "영단어#1"])
    }

    @Test("공백뿐인 제목은 저장하지 않고 입력창을 그대로 둔다")
    func savingBlankTitleDoesNothing() async {
        let repository = FakeDeckRepository()
        let viewModel = DeckListViewModel(repository: repository)

        viewModel.startCreating()
        viewModel.updateEditorTitle("  ")
        await viewModel.saveEditor()

        #expect(viewModel.uiState.editor != nil)
        #expect(await repository.decks.isEmpty)
    }

    @Test("이름 바꾸기를 시작하면 원래 제목이 채워지고, 저장하면 이름을 바꾼다")
    func renamingDeck() async {
        let target = Deck.stub("영단어", 2)
        let repository = FakeDeckRepository(decks: [target, .stub("영단어", 1)])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()

        viewModel.startRenaming(id: target.id)
        #expect(viewModel.uiState.editor == DeckListUiState.Editor(mode: .rename(target.id), title: "영단어"))

        viewModel.updateEditorTitle("수학")
        await viewModel.saveEditor()

        #expect(viewModel.uiState.editor == nil)
        #expect(viewModel.uiState.rows.map(\.displayTitle) == ["수학", "영단어"])
    }

    @Test("입력을 취소하면 아무것도 저장하지 않고 입력창을 닫는다")
    func cancelingEditor() async {
        let repository = FakeDeckRepository()
        let viewModel = DeckListViewModel(repository: repository)

        viewModel.startCreating()
        viewModel.updateEditorTitle("영단어")
        viewModel.cancelEditor()

        #expect(viewModel.uiState.editor == nil)
        #expect(await repository.decks.isEmpty)
    }

    @Test("삭제는 요청만으로 지우지 않고, 확인하면 지운 뒤 목록을 다시 불러온다")
    func deletingNeedsConfirmation() async {
        let target = Deck.stub("영단어")
        let repository = FakeDeckRepository(decks: [target, .stub("수학")])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()

        viewModel.requestDelete(id: target.id)
        #expect(viewModel.uiState.pendingDeletion == DeckListUiState.Row(id: target.id, displayTitle: "영단어"))
        #expect(await repository.deletedIDs.isEmpty)

        await viewModel.confirmDelete(id: target.id)

        #expect(viewModel.uiState.pendingDeletion == nil)
        #expect(await repository.deletedIDs == [target.id])
        #expect(viewModel.uiState.rows.map(\.displayTitle) == ["수학"])
    }

    @Test("확인창이 먼저 닫힌 뒤에 확인이 처리되어도 그 Deck을 지운다")
    func confirmingAfterDialogDismissedStillDeletes() async {
        let target = Deck.stub("영단어")
        let repository = FakeDeckRepository(decks: [target])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()
        viewModel.requestDelete(id: target.id)

        viewModel.cancelDelete()
        await viewModel.confirmDelete(id: target.id)

        #expect(await repository.deletedIDs == [target.id])
    }

    @Test("삭제를 취소하면 아무것도 지우지 않는다")
    func cancelingDeletion() async {
        let target = Deck.stub("영단어")
        let repository = FakeDeckRepository(decks: [target])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()

        viewModel.requestDelete(id: target.id)
        viewModel.cancelDelete()

        #expect(viewModel.uiState.pendingDeletion == nil)
        #expect(await repository.deletedIDs.isEmpty)
    }

    @Test("불러오기에 실패하면 실패를 알리고, 닫으면 알림이 사라진다")
    func reportsLoadFailure() async {
        let repository = FakeDeckRepository()
        await repository.failNextCalls(with: StubError())
        let viewModel = DeckListViewModel(repository: repository)

        await viewModel.load()
        #expect(viewModel.uiState.failure == .load)

        viewModel.dismissFailure()
        #expect(viewModel.uiState.failure == nil)
    }

    @Test("저장에 실패하면 실패를 알리고 입력한 제목을 그대로 둔다")
    func reportsSaveFailure() async {
        let repository = FakeDeckRepository()
        let viewModel = DeckListViewModel(repository: repository)
        viewModel.startCreating()
        viewModel.updateEditorTitle("영단어")
        await repository.failNextCalls(with: StubError())

        await viewModel.saveEditor()

        #expect(viewModel.uiState.failure == .save)
        #expect(viewModel.uiState.editor?.title == "영단어")
    }

    @Test("삭제에 실패하면 실패를 알린다")
    func reportsDeleteFailure() async {
        let target = Deck.stub("영단어")
        let repository = FakeDeckRepository(decks: [target])
        let viewModel = DeckListViewModel(repository: repository)
        await viewModel.load()
        viewModel.requestDelete(id: target.id)
        await repository.failNextCalls(with: StubError())

        await viewModel.confirmDelete(id: target.id)

        #expect(viewModel.uiState.failure == .delete)
    }
}

private struct StubError: Error {}
