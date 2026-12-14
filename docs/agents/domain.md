# 도메인 문서

엔지니어링 스킬이 코드베이스를 탐색할 때 이 저장소의 도메인 문서를 어떻게 활용하는지 정리합니다.

## 탐색하기 전에 읽을 것

- 저장소 루트의 **`GLOSSARY.md`**, 또는
- 저장소 루트에 **`GLOSSARY-MAP.md`**가 있으면 그 파일. 컨텍스트마다 `GLOSSARY.md`가 하나씩 있다고 알려 주므로, 주제와 관련된 것을 모두 읽습니다.
- **`docs/adr/`**: 작업할 영역과 관련된 ADR을 읽습니다. 다중 컨텍스트 저장소라면 컨텍스트별 결정이 담긴 `src/<context>/docs/adr/`도 확인합니다.

이 파일들이 없으면 **조용히 넘어갑니다**. 없다고 지적하지 않고, 미리 만들자고 제안하지도 않습니다. 용어나 결정이 실제로 정해질 때 `/domain-modeling` 스킬(`/grill-with-docs`, `/improve-codebase-architecture`에서 호출)이 필요한 시점에 만듭니다.

## 파일 구조

단일 컨텍스트 저장소(대부분의 저장소):

```
/
├── GLOSSARY.md
├── docs/adr/
│   ├── 0001-event-sourced-orders.md
│   └── 0002-postgres-for-write-model.md
└── src/
```

다중 컨텍스트 저장소(루트에 `GLOSSARY-MAP.md`가 있는 경우):

```
/
├── GLOSSARY-MAP.md
├── docs/adr/                          ← system-wide decisions
└── src/
    ├── ordering/
    │   ├── GLOSSARY.md
    │   └── docs/adr/                  ← context-specific decisions
    └── billing/
        ├── GLOSSARY.md
        └── docs/adr/
```

## 용어집의 용어를 쓸 것

결과물에서 도메인 개념을 말할 때(이슈 제목, 리팩터링 제안, 가설, 테스트 이름 등)는 `GLOSSARY.md`에 정의된 용어를 씁니다. 용어집이 피하라고 한 동의어로 바꿔 쓰지 않습니다.

필요한 개념이 아직 용어집에 없다면 신호로 받아들입니다. 프로젝트에서 쓰지 않는 말을 새로 만들고 있는 것(다시 생각합니다)이거나, 실제로 빠진 용어(`/domain-modeling`에서 다루도록 기록합니다)입니다.

## ADR과 충돌하면 드러낼 것

결과물이 기존 ADR과 어긋나면 조용히 덮어쓰지 말고 분명하게 밝힙니다.

> _ADR-0007(이벤트 소싱 주문)과 어긋나지만, 다음 이유로 다시 검토할 만합니다…_
