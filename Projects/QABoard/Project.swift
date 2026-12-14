import ProjectDescription
import ProjectDescriptionHelpers

let app = Module.qaBoard

let project = Project(
    name: app.name,
    options: .options(
        automaticSchemesOptions: .disabled,
        developmentRegion: QABoardEnv.developmentRegion
    ),
    settings: .standard,
    targets: [
        .target(
            name: app.name,
            destinations: QABoardEnv.destinations,
            product: .app,
            bundleId: app.bundleID,
            deploymentTargets: QABoardEnv.deploymentTargets,
            infoPlist: .file(path: .relativeToRoot("Support/QABoard-Info.plist")),
            sources: ["Sources/**"],
            resources: ["PrivacyInfo.xcprivacy"],
            entitlements: .file(path: .relativeToRoot("Support/QABoard.entitlements")),
            dependencies: [Module.domain, .data, .presentation, .designSystem].map(\.project)
        ),
        .target(
            name: QABoardEnv.uiTestsName,
            destinations: QABoardEnv.destinations,
            product: .uiTests,
            bundleId: "\(app.bundleID)UITests",
            deploymentTargets: QABoardEnv.deploymentTargets,
            // 앱과 같은 실행 인자·접근성 ID 값을 쓰도록 해당 파일을 함께 컴파일한다.
            sources: [
                "UITests/**",
                "Sources/LaunchArgument.swift",
                "../Presentation/Sources/AccessibilityID.swift",
            ],
            dependencies: [.target(name: app.name)]
        ),
    ] + app.unitTestTargets
)
