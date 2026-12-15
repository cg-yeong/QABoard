import Domain
import Foundation
import Observation
import SwiftUI // MutableCollection.move(fromOffsets:toOffset:)

/// Deck 상세(카드 목록) 화면의 상태와 사용자 동작
@MainActor
@Observable
public final class DeckDetailViewModel {
    public private(set) var uiState: DeckDetailUiState

    private let deckID: UUID
    private let repository: any CardRepository
    private let reviewLogRepository: any ReviewLogRepository
    private let studySettings: any StudySettingsRepository
    /// 마지막으로 불러온 카드들. 수정할 카드의 내용을 찾을 때 쓴다.
    private var cards: [Card] = []

    public init(
        deckID: UUID,
        title: String,
        repository: any CardRepository,
        reviewLogRepository: any ReviewLogRepository,
        studySettings: any StudySettingsRepository
    ) {
        self.deckID = deckID
        self.repository = repository
        self.reviewLogRepository = reviewLogRepository
        self.studySettings = studySettings
        uiState = DeckDetailUiState(title: title)
    }

    public func load() async {
        do {
            cards = try await repository.fetchCards(deckID: deckID)
        } catch {
            uiState.failure = .load
            return
        }
        uiState.rows = cards.map { DeckDetailUiState.Row(id: $0.id, question: $0.question, answer: $0.answer) }
    }

    /// 확인 없이 바로 지운다. 스와이프한 행이 곧바로 사라지도록 화면에서 먼저 뺀다.
    public func delete(id: UUID) async {
        uiState.rows.removeAll { $0.id == id }
        await persist(orRestoreReporting: .delete) { try await repository.deleteCard(id: id) }
    }

    /// 편집 모드에서 끌어 옮긴 순서를 화면에 먼저 반영하고 저장한다.
    public func move(fromOffsets source: IndexSet, toOffset destination: Int) async {
        uiState.rows.move(fromOffsets: source, toOffset: destination)
        let orderedIDs = uiState.rows.map(\.id)
        await persist(orRestoreReporting: .reorder) {
            try await repository.reorderCards(deckID: deckID, orderedIDs: orderedIDs)
        }
    }

    public func startAdding() {
        uiState.editor = .add
    }

    public func startEditing(id: UUID) {
        uiState.editor = .edit(id)
    }

    /// 열린 입력 요청에 맞는 카드 입력 ViewModel. 요청이 없거나 카드를 찾을 수 없으면 `nil`
    public func makeCardEditorViewModel() -> CardEditorViewModel? {
        switch uiState.editor {
        case .add:
            return CardEditorViewModel(mode: .add(deckID: deckID), repository: repository)
        case .edit(let id):
            guard let card = cards.first(where: { $0.id == id }) else { return nil }
            return CardEditorViewModel(mode: .edit(card), repository: repository)
        case nil:
            return nil
        }
    }

    /// 입력 시트에서 바뀐 내용을 반영하도록 다시 불러온다.
    public func editorDidClose() async {
        uiState.editor = nil
        await load()
    }

    /// 고른 순서로 암기 세션을 연다. 카드가 없으면 무시한다.
    public func startStudy(order: StudyOrder) {
        guard uiState.canStartStudy else { return }
        uiState.study = order
    }

    /// 열린 암기 세션 요청에 맞는 ViewModel. 요청이 없으면 `nil`
    public func makeStudyViewModel() -> StudyViewModel? {
        guard let order = uiState.study else { return nil }
        return StudyViewModel(
            deckID: deckID,
            title: uiState.title,
            order: order,
            cardRepository: repository,
            reviewLogRepository: reviewLogRepository,
            settings: studySettings
        )
    }

    public func studyDidClose() async {
        uiState.study = nil
    }

    public func dismissFailure() {
        uiState.failure = nil
    }

    /// 화면에 먼저 반영한 변경을 저장한다. 실패하면 알리고 저장된 목록으로 되돌린다.
    private func persist(orRestoreReporting failure: DeckDetailUiState.Failure, _ work: () async throws -> Void) async {
        do {
            try await work()
        } catch {
            uiState.failure = failure
            await load()
        }
    }
}
