import ProjectDescription

/// 모든 모듈이 공유하는 프로젝트 환경 값
public enum QABoardEnv {
    public static let appName = "QABoard"
    public static let uiTestsName = "QABoardUITests"
    public static let bundleIDPrefix = "com.root0"
    public static let appGroupID = "group.com.root0.QABoard"
    public static let developmentRegion = "ko"
    public static let destinations: Destinations = [.iPhone]
    public static let deploymentTargets: DeploymentTargets = .iOS("18.0")

    public static let baseSettings: SettingsDictionary = SettingsDictionary()
        .marketingVersion("0.1.0")
        .currentProjectVersion("1")
        .swiftVersion("6.0")
}
