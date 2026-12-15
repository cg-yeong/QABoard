import ProjectDescription

/// `Projects/` 아래의 Tuist 모듈
public enum Module: String, CaseIterable {
    case qaBoard = "QABoard"
    case domain = "Domain"
    case data = "Data"
    case presentation = "Presentation"
    case designSystem = "DesignSystem"

    public var name: String { rawValue }

    public var bundleID: String { "\(QABoardEnv.bundleIDPrefix).\(name)" }

    public var path: Path { .relativeToRoot("Projects/\(name)") }

    public var project: TargetDependency { .project(target: name, path: path) }

    public var unitTestsName: String { "\(name)Tests" }

    /// 단위 테스트 타깃(`Tests/**`)을 가진 모듈. 테스트 소스가 없는 번들은 실행에 실패하므로 첫 테스트를 추가할 때 등록한다.
    public static let withUnitTests: [Module] = [.domain, .data, .presentation, .qaBoard]

    public var hasUnitTests: Bool { Self.withUnitTests.contains(self) }

    /// 이 모듈의 단위 테스트 타깃. 테스트가 없으면 빈 배열
    public var unitTestTargets: [Target] { hasUnitTests ? [.unitTests(for: self)] : [] }
}
