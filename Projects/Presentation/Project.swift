import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .presentation,
    dependencies: [Module.domain.project, Module.designSystem.project],
    resources: ["Resources/**"]
)
