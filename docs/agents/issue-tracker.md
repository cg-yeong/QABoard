# 이슈 트래커: GitHub

이 저장소의 이슈와 스펙은 GitHub 이슈로 관리합니다. 모든 작업은 `gh` CLI로 합니다.

## 사용 규칙 (Conventions)

- **이슈 만들기 (Create an issue)**: `gh issue create --title "..." --body "..."`. 본문이 여러 줄이면 heredoc을 씁니다.
- **이슈 읽기 (Read an issue)**: `gh issue view <number> --json number,title,body,labels,comments`.
- **이슈 목록 (List issues)**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`에 필요한 `--label`, `--state` 필터를 붙입니다.
- **상위 이슈의 하위 이슈로 만들기 (Make an issue a sub-issue of a parent)**: `gh issue create --parent <parent> ...`로 만들거나, 만든 뒤 `gh issue edit <parent> --add-sub-issue <child>`를 실행합니다(`gh` 2.94 이상). 이전 버전 `gh`에서는 `gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`를 씁니다(아래 **Blocking**과 같은 database id). 하위 이슈 기능이 없으면 하위 이슈 본문 맨 위에 `Part of #<parent>`를 적습니다.
- **이슈에 댓글 달기 (Comment on an issue)**: `gh issue comment <number> --body "..."`
- **라벨 붙이기·떼기 (Apply / remove labels)**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **닫기 (Close)**: `gh issue close <number> --comment "..."`

저장소는 `git remote -v`로 알아냅니다. 클론 안에서 실행하면 `gh`가 자동으로 찾습니다.

## 트리아지 대상으로서의 PR (Pull requests as a triage surface)

**PRs as a request surface: no.** _(이 저장소가 외부 PR을 기능 요청으로 다룬다면 `yes`로 바꿉니다. `/triage`가 이 값을 읽습니다.)_

`yes`일 때는 PR도 이슈와 같은 라벨과 상태로 처리하며, 대응하는 `gh pr` 명령을 씁니다.

- **PR 읽기 (Read a PR)**: `gh pr view <number> --comments`, 변경 내용은 `gh pr diff <number>`.
- **트리아지할 외부 PR 목록 (List external PRs for triage)**: `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **댓글·라벨·닫기 (Comment / label / close)**: `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`.

GitHub은 이슈와 PR이 번호를 함께 쓰므로, `#42`만으로는 어느 쪽인지 알 수 없습니다. `gh pr view 42`로 먼저 확인하고, 없으면 `gh issue view 42`로 확인합니다.

## 스킬이 "publish to the issue tracker"라고 할 때

GitHub 이슈를 만듭니다.

## 스킬이 "fetch the relevant ticket"이라고 할 때

위의 **이슈 읽기 (Read an issue)** 방식으로 읽습니다.

## Wayfinding 작업 (Wayfinding operations)

`/wayfinder`가 사용합니다. **맵(map)**은 이슈 하나이고, 티켓은 그 **하위(child)** 이슈들입니다.

- **맵 (Map)**: `wayfinder:map` 라벨이 붙은 이슈 하나로, 본문에 Notes / Decisions-so-far / Fog 섹션을 둡니다. `gh issue create --label wayfinder:map`.
- **하위 티켓 (Child ticket)**: 맵에 GitHub 하위 이슈로 연결된 이슈입니다(**상위 이슈의 하위 이슈로 만들기** 참고). 하위 이슈 기능이 없으면 맵 본문의 작업 목록에 하위 티켓을 추가하고, 하위 티켓 본문 맨 위에 `Part of #<map>`을 적습니다. 라벨은 `wayfinder:<type>`(`research`/`prototype`/`grilling`/`task`)입니다. 티켓을 맡으면 작업하는 개발자에게 할당합니다.
- **선행 관계 (Blocking)**: GitHub의 **기본 이슈 의존성(native issue dependencies)** 기능을 씁니다. UI에 보이는 공식 표현입니다. `gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`로 관계를 추가합니다. 여기서 `<blocker-db-id>`는 막고 있는 이슈의 숫자 **database id**입니다(`gh api repos/<owner>/<repo>/issues/<n> --jq .id`로 구하며, `#number`나 `node_id`가 _아닙니다_). GitHub은 `issue_dependencies_summary.blocked_by`에 아직 열려 있는 선행 이슈 수를 보여주며, 이 값이 실제 진행 가능 여부를 정합니다. 의존성 기능이 없으면 하위 티켓 본문 맨 위에 `Blocked by: #<n>, #<n>` 줄을 적습니다. 선행 이슈가 모두 닫히면 그 티켓은 진행할 수 있습니다.
- **진행 가능한 티켓 찾기 (Frontier query)**: 맵의 열린 하위 티켓을 나열합니다(`gh issue list --state open`, 맵의 하위 이슈나 작업 목록 범위). 그중 열린 선행 이슈가 있는 것(`issue_dependencies_summary.blocked_by > 0`, 또는 `Blocked by` 줄에 열린 이슈가 있는 것)과 담당자가 있는 것을 뺍니다. 남은 것 중 맵 순서상 첫 번째를 고릅니다.
- **맡기 (Claim)**: `gh issue edit <n> --add-assignee @me`. 세션에서 가장 먼저 하는 쓰기 작업입니다.
- **해결 (Resolve)**: `gh issue comment <n> --body "<answer>"`, 이어서 `gh issue close <n>`을 실행하고, 맵의 Decisions-so-far에 요지와 링크를 덧붙입니다.
