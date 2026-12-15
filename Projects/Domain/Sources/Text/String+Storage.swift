import Foundation

extension String {
    /// 저장하기 전의 사용자 입력. 앞뒤의 공백과 줄바꿈을 잘라낸다.
    var trimmedForStorage: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
