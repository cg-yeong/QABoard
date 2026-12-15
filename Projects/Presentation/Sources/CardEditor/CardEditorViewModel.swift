import Domain
import Foundation
import Observation

/// 카드 입력 시트의 상태와 사용자 동작
@MainActor
@Observable
public final class CardEditorViewModel {
    public enum Mode: Equatable {
        case add(deckID: UUID)
        case edit(Card)
    }

    public private(set) var uiState = CardEditorUiState()

    public let mode: Mode
    private let repository: any CardRepository

    public init(mode: Mode, repository: any CardRepository) {
        self.mode = mode
        self.repository = repository
        if case .edit(let card) = mode {
            uiState.question = card.question
            uiState.answer = card.answer
        }
    }

    public func updateQuestion(_ question: String) {
        uiState.question = question
    }

    public func updateAnswer(_ answer: String) {
        uiState.answer = answer
    }

    /// 추가 모드는 저장 후 칸을 비워 다음 카드를 받고, 수정 모드는 저장 후 닫는다.
    public func save() async {
        guard uiState.canSave else { return }
        do {
            try await persist()
        } catch {
            uiState.failure = .save
            return
        }
        switch mode {
        case .add:
            uiState.question = ""
            uiState.answer = ""
            uiState.addedCount += 1
        case .edit:
            uiState.isFinished = true
        }
    }

    /// 저장하지 않고 닫는다.
    public func close() {
        uiState.isFinished = true
    }

    public func dismissFailure() {
        uiState.failure = nil
    }

    private func persist() async throws {
        switch mode {
        case .add(let deckID):
            _ = try await repository.addCard(deckID: deckID, question: uiState.question, answer: uiState.answer)
        case .edit(let card):
            _ = try await repository.updateCard(id: card.id, question: uiState.question, answer: uiState.answer)
        }
    }
}
