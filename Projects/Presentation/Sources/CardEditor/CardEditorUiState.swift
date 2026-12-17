import Domain

/// 카드 입력 시트의 상태
public struct CardEditorUiState: Equatable {
    /// 사용자에게 알릴 실패. 화면이 알맞은 문구로 바꿔 보여준다.
    public enum Failure: Equatable {
        case save
    }

    public var question = ""
    public var answer = ""
    /// 이번에 연달아 추가한 카드 수
    public var addedCount = 0
    /// 시트를 닫으라는 신호
    public var isFinished = false
    /// 알림창으로 보여줄 실패. 확인하면 비운다.
    public var failure: Failure?

    public var canSave: Bool {
        CardContent.isValid(question: question, answer: answer)
    }
}
