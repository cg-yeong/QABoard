import Domain
import Foundation

/// Deck 목록 화면의 상태
public struct DeckListUiState: Equatable {
    public struct Row: Equatable, Identifiable {
        public let id: UUID
        public let displayTitle: String
    }

    /// 제목 입력 시트의 상태
    public struct Editor: Equatable {
        public enum Mode: Equatable {
            case create
            case rename(UUID)
        }

        public let mode: Mode
        public var title: String

        public var canSave: Bool {
            DeckNaming.isValidTitle(title)
        }
    }

    /// 사용자에게 알릴 실패. 화면이 알맞은 문구로 바꿔 보여준다.
    public enum Failure: Equatable {
        case load
        case save
        case delete
    }

    public var rows: [Row] = []
    /// 열려 있는 제목 입력 시트. `nil`이면 닫힘
    public var editor: Editor?
    /// 삭제 확인을 기다리는 Deck. `nil`이면 확인창이 닫힘
    public var pendingDeletion: Row?
    /// 알림창으로 보여줄 실패. 확인하면 비운다.
    public var failure: Failure?
}
