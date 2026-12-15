import Domain

/// 암기 세션 화면의 상태
public struct StudyUiState: Equatable {
    /// 세션이 끝났을 때 보여줄 결과
    public struct Summary: Equatable {
        public let knownCount: Int
        public let unknownCount: Int
    }

    public enum Phase: Equatable {
        case loading
        /// 이 카드를 보여주는 중
        case studying(Card)
        case finished(Summary)
    }

    /// 사용자에게 알릴 실패. 화면이 알맞은 문구로 바꿔 보여준다.
    public enum Failure: Equatable {
        case load
        case save
    }

    public let title: String
    public var phase: Phase = .loading
    /// 지금 카드가 정답 쪽(뒷면)을 보이고 있는지
    public var isFlipped = false
    /// 지금 카드가 몇 번째인지(1부터)
    public var position = 0
    public var total = 0
    /// 지금 채점(버튼·스와이프)할 수 있는지
    public var canGrade = false
    /// 뒤집기 전(앞면)에도 채점할 수 있는지. 모든 Deck에 같이 적용되는 설정
    public var allowsGradingBeforeFlip: Bool
    /// 화면을 닫으라는 신호(일회성)
    public var isClosed = false
    /// 알림창으로 보여줄 실패. 확인하면 비운다.
    public var failure: Failure?

    /// 결과 화면에서 "몰랐던 카드만 다시"를 할 수 있는지
    public var canRetryUnknown: Bool {
        guard case .finished(let summary) = phase else { return false }
        return summary.unknownCount > 0
    }
}
