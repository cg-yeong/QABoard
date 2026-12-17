# 0001. Realm을 걷어내고 SwiftData를 쓰며, 최소 지원 버전은 iOS 18.0

- 상태: 채택
- 날짜: 2026-12-14

## 배경

초기 코드는 Realm(xcframework)과 CocoaPods, Combine 기반 저장소를 썼지만 출시 이력이 없어 옮길 사용자 데이터가 없었다. 앞으로 위젯(App Group 공유 저장소), 나중의 CloudKit 동기화, Swift Concurrency를 쓸 계획이다.

## 결정

- 저장소는 SwiftData를 쓴다. 엔티티는 `VersionedSchema`(`SchemaV1`)와 `QABoardMigrationPlan`으로 처음부터 버전을 관리한다.
- 모델은 처음부터 CloudKit 호환 제약을 지킨다(모든 속성 기본값, `.unique` 금지, 옵셔널 관계 + inverse, enum은 문자열로 저장).
- 저장소 파일은 App Group 컨테이너(`group.com.root0.QABoard`)에 둔다.
- 최소 지원 버전은 **iOS 18.0**이다. 처음에는 iOS 17.0을 목표로 했지만, iOS 17.0 시뮬레이터에서 연쇄 삭제(`deleteRule: .cascade`)가 동작하지 않고 `ModelContainer.migrationPlan`이 비어 있는 것을 테스트로 확인했다. 같은 테스트가 iOS 26.4에서는 통과했다.
- 레거시 코드는 삭제하고, 삭제 직전 커밋에 `legacy-realm` 태그를 남겨 디자인 참고용으로 보존한다.

## 결과

- SwiftData의 초기 버그를 피하고, iOS 18의 SwiftData·위젯 개선을 쓸 수 있다.
- iOS 17 사용자는 지원하지 않는다(2026-12 기준 비중은 미미하다).
- 로컬에는 iOS 18 시뮬레이터 런타임이 없어 iOS 26.4/27.2에서 테스트한다.
