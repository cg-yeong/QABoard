import Domain
import Foundation
import Observation

/// Deck 목록 화면의 상태와 사용자 동작
@MainActor
@Observable
public final class DeckListViewModel {
    public private(set) var uiState = DeckListUiState()

    private let repository: any DeckRepository
    /// 마지막으로 불러온 Deck들. 이름 바꾸기에서 원래 제목을 찾을 때 쓴다.
    private var decks: [Deck] = []

    public init(repository: any DeckRepository) {
        self.repository = repository
    }

    public func load() async {
        guard await attempt(.load, { decks = try await repository.fetchDecks() }) else { return }
        uiState.rows = decks.map { deck in
            DeckListUiState.Row(id: deck.id, displayTitle: DeckNaming.displayTitle(of: deck, among: decks))
        }
    }

    public func startCreating() {
        uiState.editor = DeckListUiState.Editor(mode: .create, title: "")
    }

    public func startRenaming(id: UUID) {
        guard let deck = decks.first(where: { $0.id == id }) else { return }
        uiState.editor = DeckListUiState.Editor(mode: .rename(id), title: deck.title)
    }

    public func updateEditorTitle(_ title: String) {
        uiState.editor?.title = title
    }

    public func saveEditor() async {
        guard let editor = uiState.editor, editor.canSave else { return }
        guard await attempt(.save, { try await persist(editor) }) else { return }
        uiState.editor = nil
        await load()
    }

    public func cancelEditor() {
        uiState.editor = nil
    }

    public func requestDelete(id: UUID) {
        uiState.pendingDeletion = uiState.rows.first { $0.id == id }
    }

    /// 확인창에서 고른 Deck을 지운다. 확인창이 먼저 닫혀 `pendingDeletion`이 비어 있어도 지운다.
    public func confirmDelete(id: UUID) async {
        uiState.pendingDeletion = nil
        guard await attempt(.delete, { try await repository.deleteDeck(id: id) }) else { return }
        await load()
    }

    public func cancelDelete() {
        uiState.pendingDeletion = nil
    }

    public func dismissFailure() {
        uiState.failure = nil
    }

    private func persist(_ editor: DeckListUiState.Editor) async throws {
        switch editor.mode {
        case .create:
            _ = try await repository.createDeck(title: editor.title)
        case .rename(let id):
            _ = try await repository.renameDeck(id: id, title: editor.title)
        }
    }

    /// 작업을 실행한다. 실패하면 `failure`를 알리고 `false`를 돌려준다.
    private func attempt(_ failure: DeckListUiState.Failure, _ work: () async throws -> Void) async -> Bool {
        do {
            try await work()
            return true
        } catch {
            uiState.failure = failure
            return false
        }
    }
}
