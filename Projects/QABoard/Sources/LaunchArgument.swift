/// 앱 실행 인자. UI 테스트 타깃도 이 파일을 함께 컴파일해 같은 값을 쓴다.
enum LaunchArgument {
    /// 디스크 대신 메모리 전용 저장소로 실행한다.
    static let uiTesting = "-uiTesting"
}
