# 0002. Android App Architecture 기반 레이어와 UiState 패턴

- 상태: 채택
- 날짜: 2026-12-14

## 배경

기존 화면은 MVI(Intent/Model/Container)와 Combine이 섞여 있었고 테스트가 없었다. 앞으로 기능을 TDD로 하나씩 쌓으려면, 레이어 경계가 분명하고 ViewModel을 가짜 Repository로 테스트할 수 있어야 한다.

## 결정

- Android App Architecture의 세 레이어를 Tuist 모듈에 대응시킨다.
  - UI 레이어 = Presentation
  - 데이터 레이어 = Data
  - 도메인 레이어 = Domain. UseCase는 로직이 있을 때만 만든다.
- Repository가 단일 진실 공급원이다. `@ModelActor`로 구현하고, SwiftData `@Model`은 Data 밖으로 내보내지 않으며 Domain의 `Sendable` struct로 바꿔 전달한다. View에서 `@Query`를 직접 쓰지 않는다.
- ViewModel은 `@MainActor @Observable`이고, 불변 `uiState`와 사용자 동작 메서드를 가진다(단방향 데이터 흐름). 일회성 이벤트는 uiState의 옵셔널 필드로 표현한다.
- 의존성 주입은 외부 라이브러리 없이 App 모듈의 `AppContainer`에서 한다. Presentation은 Data에 의존하지 않는다.
- Swift 6 언어 모드로 엄격한 동시성 검사를 켠다.

## 결과

- ViewModel은 가짜 Repository로, Repository는 메모리 전용 SwiftData로 단위 테스트할 수 있다.
- `@Query`의 자동 갱신을 쓰지 않으므로, 변경을 화면에 반영하는 흐름(`AsyncStream` 등)을 Repository에서 직접 제공해야 한다.
