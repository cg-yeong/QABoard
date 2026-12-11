# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

QABoard is an iOS app for memorizing Q&A flashcard sets. Users create quizzes (sets of QnA cards), practice via an exam mode, and browse a library. Minimum deployment target is iOS 15.0.

## Project Generation

This project uses **Tuist** for Xcode project generation. Never edit `.xcodeproj` files directly — they are regenerated from `Project.swift` manifests.

```bash
make project   # tuist clean → tuist fetch → tuist generate → pod install
```

Run this whenever you change any `Project.swift`, `Workspace.swift`, `Tuist/Dependencies.swift`, or add/remove source files.

## Architecture

Five Tuist modules under `Projects/`, wired together in `Workspace.swift`:

```
QABoard (app)
├── Domain       (framework) — models, use-case protocols, repository protocols
├── Data         (framework) — Realm-backed repository implementations, DBHelper<T>
├── Presentation (framework) — SwiftUI views; depends on Domain
└── DesignSystem (framework) — reusable UI components; no module deps
```

**Dependency rule**: outer layers may import inner layers; inner layers must never import outer layers. Domain has zero external dependencies.

### Data flow

```
SwiftUI View → UseCase (Domain) → QuizRepositoryProtocol (Domain)
                                       ↓
                               QuizRepository (Data) → DBHelper<T> → Realm
```

Async wiring uses **Combine** (`AnyPublisher`, `Future`, `Deferred`).

### Realm storage

`DBHelper<T: Object>` is a generic struct in `Projects/Data/Sources/DataBase/DBHelper.swift`. It opens Realm from the App Group container (`group.com.root0.QABoard`) so the database is shared with any future extensions.

Entity ↔ model mapping lives as `toModel()` / `toEntity()` extensions alongside each entity:
- `Quiz_Entity` ↔ `Domain.Quiz`
- `QnA_Entity` ↔ `Domain.QnA`

### Domain models

- `Quiz`: `name`, `creationDate`, `qnas: [QnA]`
- `QnA`: `question`, `answers: [Int: String]`, `score: Int`

### Adding a new module

1. Create `Projects/<Name>/Project.swift` using `Project.framework(name:dependencies:)`.
2. Add a case to `Module` enum in `Tuist/ProjectDescriptionHelpers/ProjectName.swift`.
3. Re-run `make project`.

## Dependencies

Managed via SPM through Tuist (`Tuist/Dependencies.swift`). Current packages: Alamofire, Moya, SnapKit, Then, Kingfisher, SwiftyJSON, Realm/RealmSwift (xcframework, not SPM).

`TargetDependency` shorthands are defined at the bottom of `Tuist/ProjectDescriptionHelpers/Project+Templates.swift`.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues for cg-yeong/QABoard, via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Uses the five default triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
