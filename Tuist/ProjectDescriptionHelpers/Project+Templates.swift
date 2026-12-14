import ProjectDescription

public extension Project {
    /// 프레임워크 모듈과 (등록된 경우) 그 단위 테스트 타깃으로 이루어진 프로젝트
    static func module(
        _ module: Module,
        product: Product = .framework,
        dependencies: [TargetDependency] = [],
        resources: ResourceFileElements? = nil
    ) -> Project {
        Project(
            name: module.name,
            options: .standard,
            settings: .standard,
            targets: [
                .target(
                    name: module.name,
                    destinations: QABoardEnv.destinations,
                    product: product,
                    bundleId: module.bundleID,
                    deploymentTargets: QABoardEnv.deploymentTargets,
                    sources: ["Sources/**"],
                    resources: resources,
                    dependencies: dependencies
                ),
            ] + module.unitTestTargets
        )
    }
}

public extension Target {
    /// `<모듈>Tests` 단위 테스트 타깃. 앱 모듈이면 앱을 호스트로 사용한다.
    static func unitTests(for module: Module) -> Target {
        .target(
            name: module.unitTestsName,
            destinations: QABoardEnv.destinations,
            product: .unitTests,
            bundleId: "\(module.bundleID)Tests",
            deploymentTargets: QABoardEnv.deploymentTargets,
            sources: ["Tests/**"],
            dependencies: [.target(name: module.name)]
        )
    }
}

public extension Project.Options {
    static let standard: Project.Options = .options(developmentRegion: QABoardEnv.developmentRegion)
}

public extension Settings {
    static let standard: Settings = .settings(base: QABoardEnv.baseSettings, defaultSettings: .recommended)
}
