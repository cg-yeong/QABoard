# QABoard 로드맵과 요구사항

> 2026-12-14 인터뷰에서 확정한 내용입니다. 장기 비전(MemoMind 소개문: 음성 입력, 기기 간 동기화, AI 카드 생성, 주석 도구 등)은 MVP 범위 밖이며, 나중에 할 기능은 [backlog.md](backlog.md)에 있습니다.

## 1. 제품 목표

자투리 시간에 암기 카드를 한 장씩 넘겨 보며 외우는 iOS 앱입니다. 핵심 흐름은 **카드 만들기 → 뒤집어 보며 외우기 → 스스로 채점 → 기록을 바탕으로 복습**입니다. 앱을 열지 않아도 외울 수 있게 **인터랙티브 위젯**을 자투리 시간용 주력 채널로 씁니다.

- 서드파티 앱은 iOS 잠금화면을 가로막을 수 없습니다. 그래서 "문제를 풀어야 폰을 쓸 수 있는" 기능은 Screen Time API(Shield) 실험으로 맨 뒤에 둡니다(ADR 0003).
- 작업 코드명은 QABoard이고, 앱 이름은 App Store 출시 직전에 정합니다.

## 2. 기술 결정

| 항목 | 결정 |
|---|---|
| 최소 지원 버전 | iOS 18.0 (iOS 17.0 SwiftData의 연쇄 삭제 버그로 상향, ADR 0001) |
| UI | SwiftUI, 1차는 탭바 없이 `NavigationStack` 하나 |
| 동시성 | Swift 6 언어 모드(엄격한 동시성), Swift Concurrency (`async`/`await`, `AsyncStream`) |
| 저장소 | SwiftData, App Group 컨테이너(`group.com.root0.QABoard`), `VersionedSchema` V1부터 시작, CloudKit 호환 제약 준수(모든 속성 기본값/옵셔널, `.unique` 금지, 관계 옵셔널) |
| 아키텍처 | Android App Architecture: UI 레이어(Presentation) / 데이터 레이어(Data) / 도메인 레이어(Domain, 로직이 있을 때만 UseCase) |
| 모듈 | Tuist 유지: App / Domain / Data / Presentation / DesignSystem (+ 2번째 MVP에서 위젯 익스텐션) |
| Repository | `@ModelActor` 구현. `@Model`은 Data 모듈 밖으로 나가지 않고, Domain의 `Sendable` struct로 변환해서 내보냄 |
| ViewModel | `@MainActor @Observable`, `private(set) var uiState`(불변 `Equatable` struct) + 사용자 동작 메서드. 일회성 이벤트는 uiState의 옵셔널 필드 |
| DI | 외부 라이브러리 없음. App 모듈의 `AppContainer`에서 조립, 위젯도 자기 컨테이너를 가짐 |
| 테스트 | TDD(Kent Beck, Tidy First). 단위 테스트는 Swift Testing(Domain 로직, ViewModel, 메모리 전용 SwiftData Repository). View는 TDD 대상이 아니고, 핵심 흐름만 XCUITest 스모크 테스트 |
| 접근성 ID | 뷰를 작성할 때 바로 `accessibilityIdentifier` 지정. `<screen>.<element>` 형식, 공유 `AccessibilityID` 상수 |
| 로컬라이징 | String Catalog(`Localizable.xcstrings`), 한국어 기본. 영어는 백로그 |
| 디자인 | 시스템 색상 + 강조색 하나, 다크모드 자동, Dynamic Type 지원 |
| 제거 대상 | Realm xcframework, CocoaPods, Alamofire, Moya, SnapKit, Then, Kingfisher, SwiftyJSON, Combine 기반 코드, 기존 Presentation 코드(삭제 전 `legacy-realm` 태그) |
| CI | GitHub Actions: PR마다 `tuist generate` → `xcodebuild test`(단위 테스트만) |

## 3. 도메인 모델과 규칙

### Deck (문제모음)
- `id: UUID`, `title: String`, `discriminator: Int`, `createdAt: Date`, `cards`
- **구분 번호(discriminator)**: Deck을 만들거나 이름을 바꿀 때, 같은 제목(공백 제거, 대소문자 구분)의 Deck 중 아직 쓰지 않은 가장 작은 번호를 받습니다. 한 번 받은 번호는 바뀌지 않습니다. 같은 제목의 Deck이 둘 이상일 때만 `제목#2`처럼 표시하며, Deck 목록·위젯 Deck 선택·검색 결과에서 똑같이 보입니다.
- 공백을 잘라낸 제목이 비어 있으면 저장할 수 없습니다.
- 삭제할 때는 확인 대화상자를 띄우고, 카드와 ReviewLog를 함께 영구 삭제합니다.

### Card (카드)
- `id: UUID`, `question: String`, `answer: String`, `sortIndex: Int`, `createdAt`, `updatedAt`
- 1카드 = 1질문 1정답입니다(기존 소문항 구조는 폐기).
- 공백을 잘라낸 질문이나 정답이 비어 있으면 저장할 수 없습니다.
- 스와이프로 바로 삭제하고, ReviewLog도 함께 지웁니다.
- 나중에 추가되는 필드: `images`(5번째 MVP), `distractors: [String]`(9번째 MVP)

### ReviewLog (채점 기록)
- `cardID`, `reviewedAt: Date`, `result: known | unknown`, `source: app | widget`
- 1차 MVP부터 채점할 때마다 쌓습니다. 카드의 현재 상태, 통계, 간격 반복은 모두 이 로그에서 계산합니다.

## 4. MVP 로드맵

각 MVP는 테스트부터 화면까지 한 번에 동작하는 단위입니다. 이슈는 해당 MVP를 시작할 때 만들고, 끝나면 `develop-r0` → `main`으로 병합하고 `v0.<MVP번호>` 태그를 답니다.

### MVP 1: Deck/Card CRUD + 암기 + ReviewLog
- **#A Chore: 기반 정리**: Realm·Pods·안 쓰는 의존성 제거, iOS 18·Swift 6 전환, Swift Testing 타깃 정리, App Group SwiftData 컨테이너 + VersionedSchema V1, `AccessibilityID` 네임스페이스, String Catalog, `legacy-realm` 태그 후 기존 코드 삭제, GitHub Actions 단위 테스트 CI, CLAUDE.md 갱신, GLOSSARY.md 작성, ADR 0001~0003 작성
- **#B Feat: Deck 생성·목록·이름 변경·삭제**(구분 번호 포함)
- **#C Feat: Card 추가·수정·삭제·순서 변경**
- **#D Feat: 암기 세션**
  - 시작할 때 순서 선택(그대로/섞기)
  - 한 장씩 탭하면 3D로 뒤집기
  - 오른쪽 스와이프 = 알았다, 왼쪽 = 몰랐다, 같은 기능의 버튼도 제공
  - 채점할 때마다 ReviewLog 저장
  - 끝나면 결과 요약(알았다 n / 몰랐다 m) + "몰랐던 카드만 다시"
  - 중간에 나가면 세션이 끝난 것으로 보고, 이어 하기는 없음
- **완료 기준**: 단위 테스트와 CI 통과, Deck 만들기 → 카드 추가 → 암기 → 결과 확인 흐름의 XCUITest 스모크 테스트 통과

### MVP 2: 인터랙티브 위젯
- 위젯마다 Deck 하나를 고름(AppIntentConfiguration, "전체 섞기" 선택지 포함)
- **홈 small**: 질문만 표시, 탭하면 앱에서 해당 카드 열기
- **홈 medium/large**: 질문 → "정답 보기" → 정답 + "알았다/몰랐다"(App Intents) → ReviewLog(source=widget) 기록 → 다음 카드
- **잠금화면 rectangular**: 질문 표시, 탭하면 앱으로 이동
- 다음 카드 고르는 순서: 마지막 결과가 "몰랐다"인 카드 → 오래 안 본 카드. 8번째 MVP 이후에는 복습 예정 카드
- "정답 보기" 상태는 App Group UserDefaults에 저장
- **끝나면 TestFlight 내부 테스트 시작**

### MVP 3: 텍스트 붙여넣기 → 카드 자동 분리
- `숫자.` 또는 `숫자)`로 시작하는 줄 = 질문, 다음 번호 줄 전까지 = 정답
- 같은 줄에 `?`나 `:`가 있으면 그 뒤를 정답으로 처리
- 저장하기 전에 미리보기·수정 화면에서 확인

### MVP 4: 주관식 입력·정답 비교 + 가림 글자
- 정답 비교: 앞뒤 공백 제거, 연속 공백 합치기, 영문 대소문자와 문장부호 무시 후 완전 일치. 틀렸을 때는 입력과 정답을 나란히 보여주고 "맞은 걸로 처리" 제공
- 가림 글자: 정답을 어절 단위 블록으로 가리고, 탭할 때마다 한 어절씩 흩어지는 애니메이션으로 공개, 길게 누르면 전부 공개. 힌트 사용은 기록하지 않음(백로그)
- **끝나면 앱 이름을 정하고 App Store 출시**

### MVP 5: 이미지 첨부
- `@Attribute(.externalStorage)`, 긴 변 2048px로 축소, JPEG 품질 0.8
- 카드당 최대 5장, 질문 쪽에만 첨부, PhotosPicker + 카메라

### MVP 6: 통계 (Deck별, ReviewLog에서 계산)
- 총 카드 수 / 학습한 카드 수(한 번 이상 채점) / 틀린 카드 수(마지막 결과가 몰랐다) / 정답률(전체 로그 중 알았다 비율) / 최근 7일 학습량
- 두 번째 최상위 기능이므로 이때 탭바를 넣음(기존 QneiTab 디자인 참고)

### MVP 7: 검색
- 모든 Deck에서 질문·정답을 부분 일치로 검색(`localizedStandardContains`), 결과는 Deck별로 묶고 탭하면 카드 편집으로 이동

### MVP 8: 간격 반복 + 복습 알림
- Leitner 5단계 상자, 복습 간격 1/2/4/7/15일. 알았으면 다음 상자, 몰랐으면 1단계로
- 하루 한 번, 사용자가 정한 시각(기본 21:00)에 "오늘 복습할 카드 n장" 알림. 0장이면 보내지 않음
- 알림 권한은 알림 설정을 켤 때 요청

### MVP 9: 객관식
- Card에 `distractors: [String]`(직접 입력한 오답 0~3개) 추가(스키마 V2 마이그레이션)
- 오답이 3개 미만이면 모자란 만큼 같은 Deck의 다른 카드 정답에서 무작위로 채움(유사도 기준은 백로그)
- 오답 3개를 채울 수 없는 카드는 객관식에서 제외. Deck에 객관식으로 낼 수 있는 카드가 하나도 없으면 객관식 모드를 끔

### MVP 10: 폴더
- Deck을 묶는 상위 그룹

### MVP 11: Screen Time Shield (실험)
- 사용자가 고른 앱을 가려두고 문제를 풀면 풀어주는 기능. App Store 출시 뒤 FamilyControls entitlement를 신청하고 프로토타입으로 검증

## 5. 작업 방식

- 기능 하나 = GitHub 이슈 하나 = `feat/#<이슈번호>-<요약>` 브랜치 하나, `develop-r0`로 PR
- 커밋: `<타입>: <한글 메시지>`, 타입은 `Feat` `Fix` `Test` `Refactor` `Chore` `Docs`. TDD로 만든 기능은 테스트가 통과하고 구현이 끝났을 때 커밋 1개로 남기고, 구조적 변화(`Refactor:`/`Chore:`)와 행동적 변화(`Feat:`/`Fix:`)는 커밋을 나눈다
- 세부 규칙은 [CLAUDE.md](../CLAUDE.md)를 따름
