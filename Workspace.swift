import ProjectDescription
import ProjectDescriptionHelpers

let app = Module.qaBoard

let workspace = Workspace(
    name: QABoardEnv.appName,
    projects: Module.allCases.map(\.path),
    schemes: [
        .scheme(
            name: app.name,
            buildAction: .buildAction(targets: [.project(path: app.path, target: app.name)]),
            testAction: .targets(
                Module.withUnitTests.map { .testableTarget(target: .project(path: $0.path, target: $0.unitTestsName)) }
                    + [.testableTarget(target: .project(path: app.path, target: QABoardEnv.uiTestsName))]
            ),
            runAction: .runAction(executable: .project(path: app.path, target: app.name))
        ),
    ]
)
