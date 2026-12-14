# CLAUDE.md

이 파일은 이 저장소에서 작업하는 Claude Code(claude.ai/code)를 위한 안내서입니다.

## 언어

- **기본 언어는 한국어입니다.** 사용자와의 대화, 문서(`docs/`, `GLOSSARY.md`, ADR), 커밋 메시지, PR 본문, 이슈, 코드 주석은 한국어로 작성합니다.
- 코드 식별자(타입·함수·변수 이름), `accessibilityIdentifier` 값, 파일 이름은 영어로 작성합니다.

## 프로젝트 개요

QABoard는 Q&A 암기 카드 세트를 외우기 위한 iOS 앱입니다. 사용자는 퀴즈(QnA 카드 묶음)를 만들고, 시험 모드로 연습하고, 라이브러리에서 둘러봅니다. 최소 지원 버전은 iOS 15.0입니다.

## 프로젝트 생성

이 프로젝트는 Xcode 프로젝트 생성에 **Tuist**를 사용합니다. `.xcodeproj` 파일은 `Project.swift` 매니페스트로부터 다시 생성되므로 절대 직접 수정하지 않습니다.

```bash
make project   # tuist clean → tuist fetch → tuist generate → pod install
```

`Project.swift`, `Workspace.swift`, `Tuist/Dependencies.swift`를 바꾸거나 소스 파일을 추가·삭제했다면 이 명령을 다시 실행합니다.

## 아키텍처

`Projects/` 아래 다섯 개의 Tuist 모듈이 있고, `Workspace.swift`에서 하나로 묶습니다.

```
QABoard (app)
├── Domain       (framework) — 모델, 유스케이스 프로토콜, 리포지토리 프로토콜
├── Data         (framework) — Realm 기반 리포지토리 구현, DBHelper<T>
├── Presentation (framework) — SwiftUI 화면, Domain에 의존
└── DesignSystem (framework) — 재사용 UI 컴포넌트, 다른 모듈에 의존하지 않음
```

**의존성 규칙**: 바깥 레이어는 안쪽 레이어를 import할 수 있지만, 안쪽 레이어는 바깥 레이어를 절대 import하지 않습니다. Domain은 외부 의존성이 없습니다.

### 데이터 흐름

```
SwiftUI View → UseCase (Domain) → QuizRepositoryProtocol (Domain)
                                       ↓
                               QuizRepository (Data) → DBHelper<T> → Realm
```

비동기 연결은 **Combine**(`AnyPublisher`, `Future`, `Deferred`)을 사용합니다.

### Realm 저장소

`DBHelper<T: Object>`는 `Projects/Data/Sources/DataBase/DBHelper.swift`에 있는 제네릭 구조체입니다. App Group 컨테이너(`group.com.root0.QABoard`)에서 Realm을 열기 때문에, 이후 추가될 익스텐션과 데이터베이스를 공유할 수 있습니다.

엔티티 ↔ 모델 변환은 각 엔티티 옆에 `toModel()` / `toEntity()` 확장으로 둡니다.
- `Quiz_Entity` ↔ `Domain.Quiz`
- `QnA_Entity` ↔ `Domain.QnA`

### 도메인 모델

- `Quiz`: `name`, `creationDate`, `qnas: [QnA]`
- `QnA`: `question`, `answers: [Int: String]`, `score: Int`

### 새 모듈 추가하기

1. `Project.framework(name:dependencies:)`를 사용해 `Projects/<Name>/Project.swift`를 만듭니다.
2. `Tuist/ProjectDescriptionHelpers/ProjectName.swift`의 `Module` enum에 case를 추가합니다.
3. `make project`를 다시 실행합니다.

## UI 규칙

- **상호작용하거나 테스트에서 확인할 SwiftUI 뷰에는 작성하는 시점에 바로 `accessibilityIdentifier`를 붙입니다.** 나중에 몰아서 붙이지 않습니다. 언제든 XCUITest 자동화를 붙일 수 있게 하기 위함입니다.
  - 대상: 버튼, 텍스트 필드, 토글, 리스트 행, 카드, 빈 상태 뷰, 테스트에서 값을 확인할 텍스트
  - 형식: lowerCamelCase로 `<screen>.<element>`. 예: `deckList.addButton`, `study.flipButton`. 행이나 항목에는 고정된 id를 붙입니다. 예: `deckList.row.<deckID>`
  - 뷰 안에 문자열을 직접 쓰지 않고, 공유 `AccessibilityID` 네임스페이스에 상수로 선언해서 UI 테스트와 같은 값을 씁니다.

## 커밋 규칙

- 형식: `<타입>: <한글 메시지>`
- 타입: `Feat:` `Fix:` `Test:` `Refactor:` `Chore:` `Docs:`
- TDD 순서대로 커밋을 나눕니다: 실패하는 테스트(`Test:`) → 통과시키는 구현(`Feat:`/`Fix:`) → 정리(`Refactor:`)
- 기능 하나 = GitHub 이슈 하나 = 브랜치 `feat/#<이슈번호>-<요약>` 하나이고, 통합 브랜치 `develop-r0`로 PR을 올립니다.
- MVP 하나가 끝나면 `develop-r0`를 `main`에 병합하고 `v0.<MVP번호>` 태그를 답니다.
- 확정된 요구사항과 MVP 순서는 `docs/roadmap.md`, 나중에 할 기능은 `docs/backlog.md`에 있습니다.

## 의존성

Tuist(`Tuist/Dependencies.swift`)를 통해 SPM으로 관리합니다. 현재 패키지: Alamofire, Moya, SnapKit, Then, Kingfisher, SwiftyJSON, Realm/RealmSwift(SPM이 아닌 xcframework).

`TargetDependency` 단축 표현은 `Tuist/ProjectDescriptionHelpers/Project+Templates.swift` 맨 아래에 정의되어 있습니다.

## 에이전트 스킬

### 이슈 트래커

이슈는 cg-yeong/QABoard의 GitHub Issues에서 `gh` CLI로 관리합니다. `docs/agents/issue-tracker.md`를 참고하세요.

### 트리아지 라벨

기본 트리아지 라벨 다섯 개(`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`)를 사용합니다. `docs/agents/triage-labels.md`를 참고하세요.

### 도메인 문서

단일 컨텍스트 구성입니다. 저장소 루트의 `GLOSSARY.md`와 `docs/adr/`를 사용합니다. `docs/agents/domain.md`를 참고하세요.
