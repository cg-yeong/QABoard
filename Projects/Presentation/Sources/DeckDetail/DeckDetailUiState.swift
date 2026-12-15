import Domain
import Foundation

/// Deck 상세(카드 목록) 화면의 상태
public struct DeckDetailUiState: Equatable {
    public struct Row: Equatable, Identifiable {
        public let id: UUID
        public let question: String
        public let answer: String
    }

    /// 카드 입력 시트를 여는 요청
    public enum EditorRequest: Equatable {
        case add
        case edit(UUID)
    }

    /// 사용자에게 알릴 실패. 화면이 알맞은 문구로 바꿔 보여준다.
    public enum Failure: Equatable {
        case load
        case delete
        case reorder
    }

    public let title: String
    /// 열려 있는 암기 세션의 순서. `nil`이면 닫힘
    public var study: StudyOrder?
    public var rows: [Row] = []
    /// 열려 있는 카드 입력 시트. `nil`이면 닫힘
    public var editor: EditorRequest?
    /// 알림창으로 보여줄 실패. 확인하면 비운다.
    public var failure: Failure?

    /// 카드가 있어야 암기를 시작할 수 있다.
    public var canStartStudy: Bool { !rows.isEmpty }
}
