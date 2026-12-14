/// UI 테스트가 화면 요소를 찾을 때 쓰는 `accessibilityIdentifier` 값
///
/// 형식은 `<screen>.<element>`이며, 화면마다 중첩 enum을 하나씩 둔다.
/// UI 테스트 타깃이 이 파일을 함께 컴파일하므로 다른 파일에 의존하지 않게 유지한다.
public enum AccessibilityID {
    public enum Root {
        public static let title = "root.title"
    }
}
