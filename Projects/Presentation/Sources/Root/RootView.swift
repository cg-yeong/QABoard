import SwiftUI

/// 앱의 첫 화면. #8에서 Deck 목록으로 바뀐다.
public struct RootView: View {
    public init() {}

    public var body: some View {
        Text("QABoard", bundle: .module)
            .font(.largeTitle)
            .accessibilityIdentifier(AccessibilityID.Root.title)
    }
}
