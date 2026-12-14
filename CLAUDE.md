# CLAUDE.md

이 파일은 이 저장소에서 작업하는 Claude Code(claude.ai/code)를 위한 안내서입니다.

## 언어

- **기본 언어는 한국어입니다.** 사용자와의 대화, 문서(`docs/`, `GLOSSARY.md`, ADR), 커밋 메시지, PR 본문, 이슈, 코드 주석은 한국어로 작성합니다.
- 코드 식별자(타입·함수·변수 이름), `accessibilityIdentifier` 값, 파일 이름은 영어로 작성합니다.

## 프로젝트 개요

QABoard는 자투리 시간에 Q&A 암기 카드를 외우는 iOS 앱입니다. 사용자는 Deck(문제모음)에 Card를 만들고, 뒤집어 보며 외우고, 스스로 채점합니다. 채점 기록(ReviewLog)이 통계와 간격 반복의 바탕이 됩니다.

- 확정된 요구사항과 MVP 순서: `docs/roadmap.md`
- 나중에 할 기능: `docs/backlog.md`
- 용어: `GLOSSARY.md`, 주요 결정: `docs/adr/`

최소 지원 버전은 **iOS 18.0**, Swift 6 언어 모드(엄격한 동시성)입니다.

## 명령어

도구 버전은 `.mise.toml`로 고정합니다(Tuist 4).

```bash
brew install mise && mise install   # 처음 한 번
make project                        # tuist clean → install → generate
make test                           # 단위 테스트 전체(CI와 같은 명령)
```

- Xcode 프로젝트는 Tuist 매니페스트(`Project.swift`, `Workspace.swift`, `Tuist/ProjectDescriptionHelpers/`)에서 생성됩니다. `.xcodeproj`, `.xcworkspace`는 절대 직접 수정하지 않습니다. 매니페스트를 바꾸거나 소스 파일을 추가·삭제하면 `mise exec -- tuist generate --no-open`을 다시 실행합니다.
- 통합 스킴은 `Workspace.swift`에 정의된 `QABoard`이고, 모든 단위 테스트와 UI 테스트를 포함합니다.
- 특정 시뮬레이터에서 직접 돌릴 때: `xcodebuild test -workspace QABoard.xcworkspace -scheme QABoard -destination 'platform=iOS Simulator,name=<기기>'`. UI 테스트만: `-only-testing:QABoardUITests`.
- `tuist test`는 기본으로 바뀌지 않은 테스트를 건너뜁니다(선택적 테스트). TDD에서는 항상 `--no-selective-testing`을 붙이거나 `make test`를 씁니다.

## 아키텍처

Android App Architecture를 따릅니다. `Projects/` 아래 다섯 개의 Tuist 모듈이 있습니다.

```
QABoard (app)    — AppContainer(의존성 조립), 앱 진입점
├── Presentation — UI 레이어: SwiftUI 화면, ViewModel, AccessibilityID. Domain·DesignSystem에 의존
├── Data         — 데이터 레이어: SwiftData 스키마, Repository 구현. Domain에 의존
├── Domain       — 도메인 레이어: Sendable 모델, Repository 프로토콜, (로직이 있을 때만) UseCase. 의존성 없음
└── DesignSystem — 재사용 UI 컴포넌트. 의존성 없음
```

- **의존성 규칙**: 바깥 레이어는 안쪽 레이어를 import할 수 있지만, 반대는 안 됩니다. Presentation은 Data를 모르며, 두 레이어는 App의 `AppContainer`에서만 만납니다.
- **SwiftData**: `@Model` 엔티티는 Data 모듈 밖으로 나가지 않습니다. Repository는 `@ModelActor`로 구현하고, 엔티티를 Domain의 `Sendable` struct로 바꿔(`toDomain()`) 내보냅니다.
  - 스키마는 `VersionedSchema`(`SchemaV1`)로 관리하고, 현재 버전 모델은 `DeckEntity` 같은 타입 별칭으로 가리킵니다. 필드를 바꾸면 새 스키마 버전과 `QABoardMigrationPlan` 단계를 추가합니다.
  - CloudKit 호환 제약: 모든 속성에 기본값, `.unique` 금지, 관계는 옵셔널 + inverse. enum은 `...Raw` 문자열로 저장합니다.
  - 저장소는 `ModelContainerFactory.Storage`로 고릅니다. 실제 앱은 `.sharedAppGroup`(앱·위젯 공유), 테스트·미리보기·UI 테스트는 `.inMemory`입니다.
- **ViewModel**: `@MainActor @Observable`, `private(set) var uiState`(불변 `Equatable` struct) + 사용자 동작 메서드. 일회성 이벤트는 uiState의 옵셔널 필드로 표현하고 처리 후 비웁니다.
- **DI**: 외부 라이브러리 없이 `AppContainer`가 Repository와 ViewModel 팩토리를 조립합니다. 실행 인자 `-uiTesting`(`LaunchArgument.uiTesting`)이면 메모리 전용 저장소를 씁니다.

### 모듈 추가·테스트 타깃

- 새 모듈: `Tuist/ProjectDescriptionHelpers/ProjectName.swift`의 `Module`에 case를 추가하고 `Projects/<Name>/Project.swift`에서 `Project.module(.<name>, dependencies:)`를 호출합니다.
- 단위 테스트 타깃은 테스트 소스가 있는 모듈에만 만듭니다(빈 테스트 번들은 실행에 실패합니다). 모듈의 첫 테스트를 추가할 때 `Module.withUnitTests`에 등록하면 테스트 타깃과 `QABoard` 스킴에 함께 들어갑니다.

## TDD 규칙

Kent Beck의 TDD와 Tidy First를 따릅니다.

- 항상 TDD 주기(빨강 → 초록 → 리팩터링)를 엄격히 지킵니다.
  - 가장 간단한 실패 테스트를 먼저 작성하고, 실제로 실패하는지 확인합니다.
  - 테스트를 통과시키는 최소한의 코드만 작성하고, 그 이상을 넘지 않습니다.
  - 리팩터링은 테스트가 통과한 뒤에만 합니다.
- 구조적 변화(이름 변경, 파일 이동, 중복 제거, 설정 정리처럼 동작이 바뀌지 않는 변화)와 행동적 변화(기능 추가·수정)를 같은 커밋에 섞지 않습니다. 둘 다 필요하면 구조적 변화를 먼저 커밋합니다.
- 모든 테스트가 통과하고, 경고가 없고, 작업의 논리적 단위가 분명할 때만 커밋합니다.
- 코드의 중복을 철저히 없애고, 명확한 이름과 구조로 의도를 드러냅니다.
- 메서드는 작게 유지하고 하나의 책임만 맡깁니다.
- 테스트 도구는 Swift Testing(`@Test`, `#expect`)이고, UI 테스트만 XCTest(XCUITest)입니다.
  - 테스트 대상: Domain 로직, ViewModel(uiState 변화), Repository(`.inMemory` 저장소)
  - SwiftUI View 자체는 TDD 대상이 아니며, 핵심 흐름만 XCUITest 스모크 테스트로 확인합니다.
- 이미 구현에 포함된 분기를 테스트로 고정할 때는 구현을 일부러 깨 보고 테스트가 실패하는지 확인합니다.

## UI 규칙

- **상호작용하거나 테스트에서 확인할 SwiftUI 뷰에는 작성하는 시점에 바로 `accessibilityIdentifier`를 붙입니다.** 나중에 몰아서 붙이지 않습니다. 언제든 XCUITest 자동화를 붙일 수 있게 하기 위함입니다.
  - 대상: 버튼, 텍스트 필드, 토글, 리스트 행, 카드, 빈 상태 뷰, 테스트에서 값을 확인할 텍스트
  - 형식: lowerCamelCase로 `<screen>.<element>`. 예: `deckList.addButton`, `study.flipButton`. 행이나 항목에는 고정된 id를 붙입니다. 예: `deckList.row.<deckID>`
  - 뷰 안에 문자열을 직접 쓰지 않고, `Projects/Presentation/Sources/AccessibilityID.swift`의 `AccessibilityID`에 화면별 중첩 enum으로 상수를 선언합니다. UI 테스트 타깃이 이 파일을 함께 컴파일하므로 다른 파일에 의존하지 않게 유지합니다.
- UI 문자열은 `Projects/Presentation/Resources/Localizable.xcstrings`(원본 언어 ko)에 두고 `Text("...", bundle: .module)`처럼 모듈 번들에서 찾습니다.

## 커밋 규칙

- 형식: `<타입>: <한글 메시지>`
- 타입: `Feat:` `Fix:` `Refactor:` `Chore:` `Docs:` `Test:`
- **TDD로 만든 기능은 테스트가 통과하고 기능 구현이 끝났을 때 테스트와 구현을 함께 커밋 1개로 남깁니다**(`Feat:` 또는 `Fix:`). 실패하는 테스트만 따로 커밋하지 않습니다.
- 초록 이후의 구조적 리팩터링은 `Refactor:`, 설정·빌드·의존성 정리는 `Chore:`로 따로 커밋합니다.
- `Test:`는 동작 변경 없이 테스트만 추가·정리할 때 씁니다.
- 기능 하나 = GitHub 이슈 하나 = 브랜치 `feat/#<이슈번호>-<요약>` 하나이고, 통합 브랜치 `develop-r0`로 PR을 올립니다.
- MVP 하나가 끝나면 `develop-r0`를 `main`에 병합하고 `v0.<MVP번호>` 태그를 답니다.

## 에이전트 스킬

### 이슈 트래커

이슈는 cg-yeong/QABoard의 GitHub Issues에서 `gh` CLI로 관리합니다. `docs/agents/issue-tracker.md`를 참고하세요.

### 트리아지 라벨

기본 트리아지 라벨 다섯 개(`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`)를 사용합니다. `docs/agents/triage-labels.md`를 참고하세요.

### 도메인 문서

단일 컨텍스트 구성입니다. 저장소 루트의 `GLOSSARY.md`와 `docs/adr/`를 사용합니다. `docs/agents/domain.md`를 참고하세요.
