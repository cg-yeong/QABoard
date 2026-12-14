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
    ] + app.unitTestTargets
)
