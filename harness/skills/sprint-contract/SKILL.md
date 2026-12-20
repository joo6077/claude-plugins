---
name: sprint-contract
description: >
  기능 구현 전 완료 조건을 정의하고 사용자 합의를 받는다.
  QA Evaluator가 평가할 기준이 되는 Sprint Contract를 생성한다.
  "기능 만들어줘", "화면 추가", "구현해줘", "개발해줘" 같은
  구현 요청에서 /develop보다 먼저 트리거된다.
  단순 수정(색상 변경, 오타 수정, 1파일 변경)에는 트리거하지 않는다.
argument-hint: "<feature or description>"
user-invocable: true
---

# Sprint Contract

구현 전에 "무엇이 완료인가"를 정의한다.
QA Evaluator가 이 계약을 기준으로 구현을 APPROVE/REJECT한다.

## 이 스킬 폴더의 파일

필요할 때 읽어라:

- `references/red-flags.md` — Red Flags + Rationalization Table (계약 품질 검증용)

## References

- `../../docs/guides/contract-design-guide.md` — 계약 작성 원칙 가이드
- `harness/references/contract-schema.md` — 계약 포맷 공유 정의. **경로·슬러그·frontmatter 규약의
  단일 정의처(SSOT)** 다. 이 스킬은 그 규약을 인용해 적용만 하고 여기서 재정의하지 않는다.
  서술이 어긋나면 `contract-schema.md` 가 이긴다
- `harness/references/feedback-schema.yaml` — 피드백 YAML 스키마

## Gotchas

- verify-feedback.sh가 PASS를 반환하지 않으면 절대 완료를 선언하지 마라. 이것은 선택이 아니다.
- 복잡도 판단에서 "단순"으로 과소평가하는 경향이 있다. **Process Step 1 의 4 축 표를 채우기 전에는 복잡도를 말하지 마라** — 파일 수는 판정 근거가 아니다 (E2 승급, `complexity-by-file-count` 재발)
- `project.yaml`의 값은 **리터럴 그대로** 쓴다. 카테고리를 하드코딩(UI/Logic/Error)하지 않는 것은 물론, `commands.analyze` 가 `fvm.bat flutter analyze` 면 계약에도 `fvm.bat flutter analyze` 라고 적어라. **Process Step 1.2 대조표를 출력하기 전에 DRAFT 를 제시하지 마라** (E2 승급, `config-command-mismatch` 재발)
- 조건을 "~가 잘 동작한다", "~를 적절히 처리한다"로 쓰면 QA Evaluator가 판정 불가능하다. 반드시 PASS/FAIL 이진 판정 가능한 문장으로 써라
- 안티패턴을 0개로 두면 안 된다. `project.yaml`에 정의된 패턴 중 해당 기능에서 위반 가능성이 높은 것을 최소 2개 선별해라
- 사용자가 "계약 필요없어"라고 해도 **생략할 수 없다**. 간소화된 계약(단순 복잡도, 최소 조건)을 제안해라
- 조건을 "구현 완료 후 1회 검증"만으로 작성하지 마라. 가능하면 **다단계 검증 시점**(코드 생성 중 → 커밋 전 → 최종 QA)을 조건에 반영해라. 단일 시점 검증은 중간 단계의 품질 저하를 놓친다
- 조건에 클래스명, 메서드명, DB 테이블명, API 경로 등 **구현 상세**를 쓰지 마라. 조건은 외부에서 관찰 가능한 행동만 기술한다. "UserService가 호출된다" ✗ → "사용자 등록이 완료된다" ✓. 이를 **구현 누수(implementation leakage)**라 하며, 구현이 바뀌면 조건도 깨진다
- 복잡도가 "중간" 이상이면 핵심 조건에 **Given-When-Then 구조를 필수** 적용해라. 반구조화된 조건이 자연어보다 해석 모호성을 줄인다
- 비기능 요구사항(성능, 보안, 접근성)을 무시하지 마라. 해당 기능에 관련된 NFR이 있으면 최소 1개 조건을 포함해라
- 조건 작성 시 **구체성 태그** 를 명시하라. 조건 끝에 `[exact]` (이름/값 일치), `[structural]` (섹션/필드 존재), `[goal]` (목표 달성, 수단 무관) 중 하나를 붙여라. 미명시 시 `[structural]` 로 간주되며, 구현이 목표를 달성했더라도 이름이 달라 REJECT 될 수 있다. **주의**: 숫자 레벨 (L-one, L-two, L-three) 은 QA 평가 깊이 전용 (skill-design-guide §5.5) 이므로 계약 태그에 재사용 금지 — 반드시 문자 태그만 사용
- 다수 대상 (파일/모듈/키워드) 조건 작성 시 **aggregation mode** 를 태그에 함께 명시하라. `[exact, enumerated]` 은 각 대상을 개별 이름으로 명시해야 PASS, `[structural, collective]` 은 포괄 경로/패턴 하나로도 PASS. 모드 미명시 시 기본값은 `collective`. (KZ-04 REJECT 패턴 방지)
- 특정 파일·타입에 조건이 적용되지 않는 경우 **예외 조항을 조건 내부에 인라인으로 명시하라**. `예외: (a) integration.html — Final 통합 페이지로 제외` 형태. 구두 합의나 별도 메모는 QA 시점에 반영되지 않는다
- 조건에 한국어 + 영어가 혼용되는 키워드 (예: "Layout shift" vs "레이아웃 shift") 가 있으면 **병기하거나 한쪽으로 통일 선언** 하라. 표현 변형은 키워드 매칭·의미 해석을 엇갈리게 만든다
- 경계값 조건 (`>= N`, `<= N`, `== N`) 작성 시 **측정 대상 + 측정 방법(명령어/도구)**을 인라인으로 명시하라. "1500줄 이상이다" 만으로는 wc -l / grep -c / 에디터 줄 수 중 무엇인지 불명확하여 근소한 차이에서 판정이 엇갈린다. 두 파일의 차이 줄 수는 `diff a b | grep -cE '^[<>]'` 로 센다 — `wc -l` 은 `1c1` · `---` 머리 줄까지 세어 두 배 가까이 나온다
- 포맷 일관성을 요구하는 조건은 **적용 수준(file-level / section-level / field-level)**을 명시하라. "일관된 포맷" 단독 사용 금지. 핵심 필드(컬럼명 등)까지 열거하면 가장 정확하다
- **범위어 (주요 / 모든 / 대부분 / 핵심) 가 등장하는 조건은 반드시 인라인 enumerate 하라.** "주요 interactive element" ✗ → "버튼·카드·입력 (badge/decoration 제외)" ✓. contract-design-guide §스코프 범위 인라인 명시 참조 (SK-02 재발 방지)
- **검증 수단이 없는 조건은 작성하지 마라.** 조건마다 "어떤 명령/도구/관찰로 PASS/FAIL 판정하는지" 를 인라인으로 적어라 (예: "측정: `wc -l`", "측정: MCP Figma read-back"). 외부 도구 의존 시 3 단계 fallback 을 명시 — 기본 / fallback / `[미검증]` 수용 임계 (1 건까지)
- **sibling 스킬 공통 원칙은 반드시 `[exact, enumerated]` 또는 `[structural, enumerated]` aggregation mode 로 작성하라.** 대상 스킬을 숫자로 명시 + 이름 전부 열거. "rust-api 에 적용" ✗ → "rust-init, rust-feature, rust-service, rust-api 4 스킬 모두에 적용" ✓ (rust-kit H-01/H-03 재발 방지)
- **조건의 FAIL 상태를 1 문장으로 기술 가능해야 한다.** FAIL 이미지가 떠오르지 않으면 그 조건은 모호하므로 재작성하라. 이는 Binary Decidability Pre-Check 사전 점검이다 (contract-design-guide §계약 작성자 의무 참조)
- **N/A 사유를 구현 계획으로 쓰지 마라 — 산출물이 바뀔 수 있으면 N/A 대신 조건부 검사로 써라.** 「기존 스크립트를 쓴다」 · 「코드 파일 없음」 처럼 계획을 사유로 적으면, 구현 중 방법이 바뀌는 순간 사유가 거짓이 된다. 예: `재사용-02` 를 「값 박기 스크립트를 그대로 쓴다」 로 N/A 처리했는데 그 스크립트가 프린터를 못 바꿔 새 .py 를 짰고, 「.py 없음」 으로 N/A 처리한 `진단-02` 도 함께 거짓이 됐다. 이런 자리는 「.py 가 있으면 `python3 -m pyflakes` 0 건」 같은 조건부 검사로 쓴다
- **N/A 사유는 QA 전에 산출물과 다시 맞춰라.** QA 를 띄우기 직전에 N/A 줄마다 사유를 실제 산출물(바뀐 파일 확장자 · 쓴 스크립트 · 실행 진입점)과 대조하고, 어긋나면 평가 전에 개정 파일에 적는다. N/A 줄에는 측정이 없어 봉인 뒤 평가자 말고는 아무도 다시 보지 않는다. 실측(2026-11-28 테이블 걸이 출력 설정 계약): 사유 2 개가 거짓이라 REJECT, 개정 뒤 재평가로 평가자 한 회(약 3 분)를 더 썼다
- **Pre-Edit Audit 은 Gotcha 가 아니라 Process Step 1.4 다.** `project.yaml` 만 읽고 "Pre-Edit 감사 결과" 를 제시하는 것은 감사가 아니다 — 대상 파일을 실제로 Read 하고 `파일:라인` 증거를 표에 남겨라. 증거 열이 빈 행은 감사되지 않은 것이다 (E2 승급, `skipped-pre-edit-audit` 재발)
- **측정 명령을 적은 뒤 그 명령이 조건 의도를 실제로 측정하는지 + 어떤 상태 전제에서 실행되는지 확인하라.** 측정 명령이 곧 test oracle 이므로, oracle 이 의도와 어긋나면 측정 방법을 명시하고도 false REJECT 가 난다. (a) **의미 일치**: `test ! -f` 는 물리적 부재를, gitignore 의도는 추적 여부를 측정 — 다르다. 추적 여부는 `git ls-files --error-unmatch` 로 측정하라. (b) **상태 전제**: `git diff main...HEAD` 는 커밋 전 변경을 못 본다 — 커밋 완료 같은 전제가 있으면 조건에 `Given:` 또는 "(... 완료 후)" 로 인라인 명시하라. contract-design-guide §검증 수단 명시 의무 > "측정 명령 타당성 · 상태 전제" 참조 (LG-07/AR-01 재발 방지)
- **변경 범위(scope) 조건에 `git diff` 를 자유 서술로 적지 마라 — 표준형 5 요소를 다 채워라.** (1) `Given:` 상태 전제 (2) 경로 한정 pathspec (3) 생성물 제외 pathspec (`':(exclude)*.g.dart'` 등) (4) "정확히 일치" 인지 "포함" 인지 (5) **상한 ref — `HEAD` 금지** — 상한 ref 는 커밋 구간을 재는 조건에만 요구한다 (커밋 전 두 상태 `git diff HEAD` · `--cached` 에는 상한이 없다). 그리고 **계약 작성 시점에 그 명령을 1 회 실행해 baseline 을 서술 섹션에 남겨라.** 미커밋 codegen 산출물이 diff 에 섞여 scope 조건이 깨진 것이 AR-01 재발 3 회의 직접 원인이다 (E3 승급). contract-design-guide §Diff-Scope Oracle 표준형 참조
- **diff 구간 상한에 `HEAD` 를 쓰지 마라.** `HEAD` 는 평가 시점마다 움직여서, 봉인 이후 브랜치에 들어온 **무관한 작업**이 화이트리스트 위반으로 잡힌다 — 스프린트가 자기가 만들지 않은 변경 때문에 FAIL 한다. 상한은 이 스프린트가 소유한 ref (머지 커밋 또는 브랜치 tip) 로 하고, 해시를 박는 대신 **해석 명령을 계약에 적어라** (`sprint_head` 스니펫은 contract-schema.md §커밋 구간 상한 이 SSOT). 해석 실패(`UNRESOLVED`) 시 조용히 `HEAD` 로 떨어지지 마라. 실측 재발 2 회: `mcp-dynamic-pull-collision` 의 SC-02 가 `1752e9a..HEAD` 로 재는 바람에 봉인 뒤 병합된 0.14.1 이 화이트리스트 밖 파일을 건드려 FAIL 했고, 머지 커밋까지로 좁히자 4 경로 전부가 원 화이트리스트 안이었다 — 조건도 구현도 옳았고 상한만 틀렸다
- **재보지 않은 수치를 오라클로 잠그지 마라.** 값을 고정하는 조건(`== 0` · `>= 1500` · `정확히 N 행`)과 열거 집합은 **봉인 전에 1 회 실측**한다. 못 쟀으면 `[미실측]` 을 붙이고 Step 6.6 으로 가지 마라 — Step 6.5 (5) 가 막는다. 구현이 **만들어 낼** 값(신규 필드명 · 새 파일 경로)은 면제이며, 기준은 "구현 전에도 관측 가능한가" 다. 실측 재발: RS-01 이 «`totalTools` 가 `0`» 을 잠갔으나 결함이 내는 값은 `37` 이었고, PASS 집합이 공집합이라 개정이 유일한 출구가 됐다. 그 개정은 집합 비교상 필연적으로 `relaxing` 이라 사용자 승인을 강제한다 — 잘못 쓴 한 줄이 사용자 시간을 쓴다. contract-schema.md §미실측 오라클 봉인 금지 참조
- **계약 서두의 설계 의도와 조건이 어긋나면 구현자는 조용히 한쪽만 따른다.** DRAFT 제시 전에 서술↔조건 방향을 대조하고, 조건이 기존 식별자(함수·클래스·파일명)를 literal 로 열거한다면 **그 이름이 지금 코드에 존재하는지 grep 으로 확인**하라. 의미(단방향/양방향 등)까지 설계 의도와 맞는지 본다 (RE-02 재발 방지)
- **`[exact]` 조건에 테스트·문서 같은 부산출물을 적으면 그것도 이번 스프린트 제출 대상이다.** 낼 생각이 없으면 `[goal]` 로 낮추거나 산출물 문구를 빼라. 그대로 두면 REJECT 가 예정된 것이다 (UI-07 재발 방지)
- **승인 기록·합의 로그처럼 사람이 남겨야 생기는 증거에 의존하는 조건은 그 기록물의 경로를 조건에 적어라.** 경로를 적을 수 없으면 그 조건을 만들지 마라 — 평가 시점에 읽을 대상이 없으면 판정 불가다 (UI-06 재발 방지)
- **계약·직렬화·공유 모델을 바꾸는 스프린트에서 producer 조건만 쓰면 절반짜리 계약이다.** consumer 면(클라이언트·호출자·생성 코드) 파일을 grep 으로 찾아 **별도 조건**으로 `[exact, enumerated]` 열거하라. 이 원칙은 qa-evaluator 쪽에 대응 규칙이 없어서 **계약에 안 넣으면 아무도 안 잡는다** (insights Friction #4 — "당연히 그러면 클라까지 바꿔야지"). Process Step 2.5 참조
- **계약을 고정 파일명에 바로 쓰지 마라 — 슬러그 경로를 선점한 뒤에 써라.** 같은 프로젝트에서 세션을 병렬로 돌리면 나중 세션이 앞 세션의 계약을 통째로 덮어쓰고, 앞 세션의 qa-evaluator 가 남의 계약을 평가한다 (2026-07-27 카이젠에서 실제 발생). Process Step 0.5 의 선점 절차를 통과하기 전에는 계약 본문을 어떤 파일에도 쓰지 않는다
- **파일을 글로빙으로 열거하지 마라 — `find` 를 써라. 계약 파일만이 아니라 이 스킬이 실행하는 모든 셸 스니펫에 적용된다.** 사용자 셸이 zsh 면 기본 `nomatch` 라 **매치가 0 건인 glob 이 명령을 통째로 죽인다.** 두 형태가 모두 죽는다 — (a) 루프: `for f in "$D"/sprint-contract-*.md` 는 파일이 없을 때 루프에 진입조차 못 하며 `[ -f "$f" ] || continue` 가드는 무력하다, (b) **명령 인자**: `grep -n '^description:' <plugin>/agents/*.md 2>/dev/null` 은 `agents/` 가 없거나 비어 있는 킷(reflect-kit · bambu-kit · onboarding-kit)에서 출력이 0 건이 된다. **글로빙 확장은 명령 실행 전에 일어나므로 `2>/dev/null` 로는 못 막는다.** 실측: zsh `no matches found` + 명령 미실행, bash 는 정상 통과 — **bash 에서만 테스트하면 안 잡힌다.** 선례: `harness/skills/harness-kaizen/scripts/trigger-check.sh`, Step 1.5. 나머지 zsh 함정(목록을 따옴표 없이 넘기기 · 배열 첨자 · `$변수` 바로 뒤 `[` · `path` 변수 이름)은 `harness/references/contract-schema.md` §셸 이식성 규약에 있다
- **frontmatter 식별자 필드는 따옴표 없이 쓰고, 읽을 때는 따옴표를 벗겨라.** writer 가 `owner_session: "abc"` 로 쓰는데 reader 가 안 벗기면 `$CLAUDE_CODE_SESSION_ID` 와 **절대 일치하지 않아** 소유 세션 판정(계약 선택 ladder 2 단계)이 영구 불성립한다. `slug` · `status` · `owner_session` 은 따옴표 없이 쓰고, 공백·콜론이 들어가는 `feature` 만 따옴표를 유지한다. reader 는 레거시 호환을 위해 양쪽 다 벗긴다 (Step 0.5 (c) `read_fm`)
- **frontmatter 를 `sed -n '/^---$/,/^---$/p'` 로 잘라내지 마라 — 범위가 닫는 `---` 뒤에 재점화되어 본문까지 읽는다.** 계약 본문에 `---` 로 감싼 frontmatter 예시가 실리고 진짜 frontmatter 에 그 키가 없으면(레거시 계약, 또는 `CLAUDE_CODE_SESSION_ID` 가 비어 `owner_session` 을 생략한 계약) **본문 값이 frontmatter 값으로 읽힌다.** 본문 예시의 `owner_session` 이 현재 세션 ID 와 같으면 Step 0.5 (c) 가 "내 세션의 재작성" 으로 분기해 **남의 active 계약을 history 로 옮긴다.** reader 측 `fm_get`(`harness/agents/qa-evaluator.md` Step 1-b)은 닫는 `---` 에서 멈추므로 **writer 만 오판하는 비대칭 사고**가 된다. `read_fm` 은 `fm_get` 과 동일한 awk 구현을 쓴다 — 이 레포처럼 frontmatter 규약 자체를 다루는 메타 계약에서 실제로 터진다
- **슬러그를 정규식 통과만으로 자동 채택하지 마라.** 한국어 feature 명은 조사·기호가 전부 `-` 로 치환되어 `3.16.0 마이그레이션 if 분기 정리` → `3-16-0-if` 같은 ASCII 파편이 남는데, 이게 **정규식은 통과해서** "사용자에게 물어라" 가드가 발동하지 않는다. 그렇게 만든 새 슬러그는 기존 `sprint-feedback-<slug>.md` 짝을 고아로 만들어 접미형 정식화의 목적 자체를 무너뜨린다. Step 0.5 (a) 의 `LOST`/`WORDS` 게이트를 거치고, **기존 슬러그 재사용을 `find` 로 먼저 탐색**하라
- **`conditions:` 값을 손으로 세지 마라 — 명령으로 계산해서 채워라.** 사람이 세면 Anti-patterns / Reusability / Diagnostics 섹션을 빼먹는다. 실제로 한 세션에서 3 회 연속 틀렸다 (18→22, 19→27, 22→25). Step 6.2 의 `grep -cE` 출력을 그대로 전사하고 Step 6.5 게이트에서 재확인한다
- **계약 저장은 Step 6.5 게이트 통과 전까지 끝난 게 아니다.** 헤더 목록과 조건 배치를 grep/awk 로 실제 검사하고 출력을 인용하라. 허용되지 않은 `## Notes` 같은 헤더를 추가하면 평가자 파서가 오작동한다 (E3 승급, `parser-incompatible-contract-section` 재발)
- **계약은 write-once 다 — 봉인 이후 조건 줄을 고치지 마라.** Step 6.6 이 조건 체크박스 줄만 정규화 해시해 `conditions_digest` 에 기록한다. **자신이 만든 산출물을 사후에 허용하려고 조건 문구를 넓히는 것**이 실측된 위반 형태다 (2026-08-11 REJECT: "생성자가 … 계약 AR-04 조건 문구를 직접 편집(5→7 경로)"). 직전 사이클이 사이드카를 도입했는데도 재발했으므로 **E1 서술 → E3 결정론적 봉인으로 승급**했다. `SEAL_BROKEN` 을 만나면 조용히 재봉인하지 말고 `recorded`/`actual` 을 보고하라 — 재봉인은 위반을 지우는 행위다. 조건을 바꿔야 하면 `sprint-amendments-<slug>.md` 사이드카에 쓴다
- **사이드카 amendment 의 direction 을 자기신고하지 마라 — 집합형은 계산하라.** 경로 화이트리스트·파일 열거·대상 목록은 원 집합과 개정 집합을 `comm` 으로 비교해 direction 을 산출한다. 3 경로 → 5 경로는 계산상 `relaxing` 이라 "범위 조정" 이라 부를 여지가 없다. **앵커가 없다고 `unknown` 으로 적지 마라** — direction 과 consent 는 별개 축이고, `narrowing · unanchored` 는 정상적으로 PASS 근거다. 앵커 부재를 이유로 방향까지 무효화한 것이 사이드카를 무력화해 본문 직접 편집을 유발한 구조다 (contract-schema §Amendment 사이드카). **오라클(베이스라인 · 제외 pathspec · 측정 명령)을 바꾸는 amendment 는 측정 집합을 `amend_direction_oracle` 에 넣는다** — 측정 집합을 `amend_direction` 에 넣으면 극성이 뒤집혀 `relaxing` 이 `narrowing` 으로 적힌다 (실측 2026-09-08 howto-kit A-01). 정의는 스키마가 SSOT 다
- **테스트 통과를 요구하는 조건에는 `음성 대조:` 절을 넣어라.** 구현을 지워도 통과하는 측정문은 oracle 이 아니다 — 실측: "mutation test 로 확정, 동시성 가드를 완전히 삭제해도 이 테스트는 여전히 통과한다" (ER-02). 측정이 구현을 **직접** 호출하는지 확인하고, 어느 지점을 무력화하면 FAIL 하는지 조건에 적어라. `[structural]` 존재 확인 조건에는 적용하지 않는다 (자명하게 실패하므로 무의미)
- **2 개 이상 축의 곱이 조건 의미를 결정하면 인자 매트릭스를 써라 — `cases_total` 을 타이핑하지 마라.** 축·축 값·값의 출처(공유 상수/enum)를 조건에 열거하고 곱은 명령으로 산출한다 (실측: "3 visibility x 6 relation = 18 중 15 만 재현", "16 종 중 2 종만 검증"). 탐색형 스프린트는 같은 매트릭스를 variant 쪽에 써서 **동일 축 값 조합 2 개 이상이면 FAIL** 로 만든다 (실측 UI-04 — 계약이 4 축을 지정했는데도 두 variant 가 4 축 전부 동일값이었다)
- **스킬 본문 코드에 `$` + 숫자를 그대로 쓰지 마라 — 호출 인자로 치환된다.** 공식 규칙은 `$N` = `$ARGUMENTS[N]` 이며, 그 자리에 인자가 있으면 본문의 그 토큰이 인자 낱말로 바뀌고 없으면 그대로 남는다 ([Skills — Available string substitutions](https://code.claude.com/docs/en/skills)). 실측 2026-09-19~21: 이 스킬을 인자와 함께 부른 3 회 모두 `read_fm` 의 awk 와 6.5 게이트 스니펫이 깨져 로드됐고(`fm && 전역 ~ k`), 인자 없이 부른 회차는 멀쩡했다. **awk 필드는 `$(0)` · `$(2)`, bash 위치 인자·스크립트 이름은 `${1}` · `${0}`** 로 쓴다 — `$(0)` 을 순수 bash 에 쓰면 명령 치환이라 `0: command not found` 로 깨진다. SQL 자리표시자처럼 문법상 `$` + 숫자여야 하는 자리는 역슬래시로 이스케이프한다 (로드 시 역슬래시가 제거된다). 검증 도구의 `arg-substitution`(V9) 검사가 이 규칙을 킷 전체에서 막는다
- **"기존 검사가 전부 통과한다" 를 조건으로 잠그기 전에 그 검사를 지금 돌려라.** 봉인 전 실측 규칙은 값을 잠그는 조건만 보지만, 기존 테스트·회귀 검사 묶음도 같은 위험이 있다. 실측: `l3-miss` 회귀 검사는 2026-03-31 생성 이후 대상 파일 21 판 전부에서 0 건이었고(죽은 검사), 그것을 모른 채 "기존 3 개 포함 전부 통과" 를 잠근 조건이 구현과 무관하게 실패했다. 죽은 검사를 발견하면 사용자 승인을 받아 그 자리에서 고치고(양성·음성 대조 첨부) 개정 사이드카에 기록한다
- **값이 면제여도 재는 명령의 준비 단계는 봉인 전에 돌려라.** 구현이 만들 값은 미리 잴 수 없어 `[미실측]` 면제지만, 그 값을 재는 명령이 읽을 경로 · 부르는 도구(`command -v <도구>` 의 출력과 종료 코드) · `PATH` 를 바꿔 도구를 숨기는 전제 · 임시 사본을 만드는 절차는 지금 돌려 볼 수 있다. 실측(2026-09-22): `PATH=/usr/bin:/bin` 으로 `jq` 를 숨긴다는 전제가 이 기계에서 성립하지 않아(`/usr/bin/jq`) REJECT 났다. 2026-09-19 에는 한 번도 돌려 보지 않은 검증 명령 때문에 QA 한 회가 통째로 날아갔다. contract-schema.md §미실측 오라클 봉인 금지 참조
- **조건 수 가이드는 기능 조건만 센다 — 자동 포함 여섯 줄 · 금지 패턴 줄 · `N/A (사유)` 줄은 세지 않는다.** 전체 줄을 세면 이 레포에서 가장 작은 계약도 11 줄이라 단순 작업의 수를 지킬 수 없었다. 위 「안티패턴 최소 2개」 항목은 변경 파일에 걸릴 패턴이 있을 때의 규칙이다 — 하나도 없으면 Step 3 의 `금지-00: N/A (사유)` 한 줄로 쓴다. 실측(2026-09-19): 한 줄 훅 수정이 무거운 계약 · QA 절차에 묻혀 사용자가 「그래서 내가 뭘 하면 되냐」고 물었다
- **측정 명령을 짜기 전에 계약 형식 문서 `harness/references/contract-schema.md` §측정 관례 를 읽어라.** 지난 계약들이 헛 FAIL 을 낸 함정이 거기 모여 있다. 가장 잦은 것: 커밋 메시지 끝 줄을 `git log --format=%B | tail` 로 재면 끝 빈 줄 때문에 모든 커밋이 FAIL 한다 — 서명 줄은 `%(trailers:key=Co-Authored-By,valueonly)` 로 뽑는다. 린트 끄기 주석 세 모양 · 차이 전부 세기 · 기대 글자를 실제 출력에서 옮기기 · `LC_ALL=C sort` 도 같은 절에 있다
- **같은 시험 파일을 여러 조건이 재면 측정을 `harness/references/contract-schema.md` §측정 관례 > 시험 묶어 재기 꼴로 적어라.** 파일은 한 번 돌리고 이름 조건은 이름별 기록에서 판정한다 — 조건마다 이름으로 골라 따로 돌리라고 적으면 평가자가 그 수만큼 다시 컴파일한다
- **여러 주체가 같은 가지에 커밋하면 범위 조건을 구간 누적 차이로 재지 마라 — 서명 줄로 내 커밋을 가린다.** 누적 차이는 남의 커밋까지 이 계약이 떠안는다. `.harness/` 는 산출물 이름을 열거하지 말고 `verify_seal` 로, 구현 경로는 서명 줄 `mine` 과 반대 방향 확인 `unsigned_on` 으로 잰다 (contract-schema.md §`.harness/` 범위 조건 · §여러 주체가 한 가지에 커밋할 때). 실측(2026-08-13): 한 Phase 계약의 범위 조건이 세 번 깨졌고 그중 두 번이 남의 커밋 때문이었다
- **여러 파일을 한꺼번에 바꾸는 조건이면 봉인 전에 그 글자 · 파일을 읽는 기존 검사를 찾아 구현 뒤 모양의 사본에서 돌려라.** `scripts/` · `.github/` · 앞 묶음 측정 도우미에서 바뀌는 글자와 파일 이름을 `grep` 으로 찾고, `git clone --shared` 로 만든 사본에 구현 뒤 모양을 넣어 그 검사들을 실제로 돌린다. 「더하라」 조건(글을 더하거나 바꾸는 조건)과 「그대로」 조건(앞 묶음 측정 · 기존 검사가 계속 통과해야 하는 조건)이 겨누는 파일 겹침을 뽑아 서술 절에 적는다 — 겹치는 파일에서 두 조건이 부딪히면 봉인 뒤에는 조건을 느슨하게 하는 개정밖에 길이 없다. CI 파일에만 있는 단계와 범위 목록을 맞대는 점검은 `harness/docs/guides/contract-design-guide.md` §범위 목록과 CI 전용 단계 맞대기 에 있다
- **측정을 검사 목록 파일 하나로 묶을 수 있다 (선택) — `harness/references/contract-schema.md` §측정 관례 > 검사 목록으로 재기.** 조건 번호마다 명령과 기대값을 `.harness/.meta/<slug>/checks.json` 에 적고, 그 목록으로 재는 조건의 들여쓴 측정 줄에 경로와 지문을 적는다. 그러면 평가자가 `checks-run.sh` 한 번으로 조건 번호마다 통과 · 실패 줄을 받고, 입력이 그대로인 검사는 다시 돌지 않는다. 본문 측정은 그대로 적는다 — `tig` 가 없는 기계에서는 본문이 기준이다. `inputs` 는 결과가 그 파일들에만 달린 검사에만 적는다

## 설정 로드

`.harness/project.yaml`을 읽어 프로젝트 설정을 로드한다.
파일이 없으면 기본값(범용)으로 동작한다.

**`CONTRACT_ROOT` 를 먼저 확정한다.** 규칙은 여기서 재정의하지 않는다 — 정의는
`harness/references/contract-schema.md` §CONTRACT_ROOT 해석 (v5.2) 이 SSOT 다. 요지만 옮기면:
cwd 에서 위로 올라가며 **처음 만나는 `.harness/` 디렉토리**에서 멈춘다. 판정 기준은
`project.yaml` 이 아니라 **`.harness/` 디렉토리 자체**다. `project.yaml` 이 없으면 그 디렉토리를
그대로 쓰되 `contract_root_unconfigured: true` 를 함께 출력하고 `/harness init` 을 안내한다.

조상에도 `.harness/` 가 있는 중첩 배포본은 정상이므로, 후보가 여럿이라는 이유로 중단하지 마라 —
**가장 가까운 것을 채택한다.**

> **왜 `project.yaml` 기준이 아닌가** — v5.1 까지는 `project.yaml` 을 기준으로 삼아, 그것이 없는
> `.harness/` 를 지나쳐 상위로 올라갔다. 그 결과 **자기 계약을 가진 디렉토리를 건너뛰고 남의 계약을
> 채점·덮어쓰는** 사고가 났다 (실측: `apps/app_kiosk`). 읽기 측(qa-evaluator)만 고치고 이 쓰기 측을
> 두면 **엉뚱한 곳에 새 계약을 쓰는** 경로가 남는다.

계약 파일 · history · 피드백 경로는 전부 이 값 기준으로 해석한다. 세션 도중 cwd 가 바뀌어도
`CONTRACT_ROOT` 는 바뀌지 않는다. 루트 `.harness/` 와 하위 앱의 `app/.harness/` 를 혼용하면
계약이 엉뚱한 곳에 저장된다 (`cwd-contract-path-drift` 실제 발생).

설정에서 사용하는 항목:

- `contract_categories` — 계약 카테고리 (UI/Logic/Error/Architecture 등)
- `anti_patterns` — 안티패턴 Grep 패턴 목록
- `diagnostics` — 빌드/분석 명령, 콘솔 에러 패턴
- `trigger` — 트리거/비트리거 조건
- `reusability` — 공유 경로
- `commands` — analyze/test/lint 명령
- `codex_audit` — 계약을 누가 쓰는지 (아래 절)

## Codex 작성 모드 (`codex_audit.mode`)

`codex_audit.mode` 가 `codex` 면 계약의 조건은 Codex 가 쓰고 Claude 는 검토만 한다. 칸이 없으면 꺼짐(`mode: off`)이다 — 감독은 구독 사용량을 써서, 쓰는 프로젝트만 직접 켠다. 최근 사용량이 `usage_limit_percent`(비우면 70) 이상이면 감독은 BLOCKED(`한도-사용량`)로 끝난다.
쓰는 쪽과 검토하는 쪽을 나눠 자기 글을 후하게 보는 편향을 막는다.

- `mode: codex` — Claude 는 조건 줄과 그 아래 측정 줄을 직접 쓰거나 손으로 고치지 않는다. 서술 절(배경 · 범위 경계 등) 보강만 한다. 순서는 이렇다.
  1. Step 0 · 0.5 로 계약 경로를 빈 파일로 선점한다.
  2. 사용자와 합의한 결정 · 제약 · 실측을 요구사항 파일 `{CONTRACT_ROOT}/.harness/.meta/<slug>/requirements.md` 에 쓴다.
  3. `bash "$HS/codex-audit.sh" draft <요구사항 파일> <계약 경로>` — Codex 가 계약과 측정 묶음을 쓰고, 스크립트가 6.5 의 저장 검사(헤더 · 조건 위치 · 조건 수 · 미실측)를 돌린다. `$HS` 는 Step 0.5 의 스크립트 폴더 찾기로 구한다.
  4. Step 8 자리에서 qa-evaluator 를 계약 검토 호출로 띄운다. 평가자 REJECT 의 `## 고칠 것` 이나 저장 검사 위반은 지적 파일로 모아 `bash "$HS/codex-audit.sh" revise <계약 경로> <지적 파일>` 로 Codex 에 되돌린다. 평가자는 매번 새로 띄운다.
  5. 지적과 revise 의 반복이 `max_rounds`(기본 2)를 넘으면 멈추고 사용자에게 묻는다.
  6. qa-evaluator 계약 검토가 APPROVE 를 내면 사용자 승인(Step 5)을 받고 6.6 봉인 · 6.7 봉인 커밋으로 간다.
  - 측정 묶음에 판정 격리 안에서 못 도는 측정(프로세스 관측 · 실제 서비스 호출)이 있으면 `codex_audit.premeasure` 에 `bash .harness/.meta/<slug>/measure.sh {id}` 꼴 명령을 적는다. 구현 감독 때 판정 전에 격리 밖 사전 측정으로 돈다.
  - `draft` · `revise` 가 BLOCKED 면 감독 폴더 `report.md` 의 `갈래:` 를 보고 원인(로그인 · 설정 · 한도)을 고친 뒤 다시 부른다. 사용자가 건너뛰라고 할 때만 `mode: off` 절차로 넘어가고 그 사실과 시각을 `## 배경` 에 적는다.
- `mode: judge` — 계약은 `mode: off` 절차대로 Claude 가 쓰고, 구현 판정만 Codex 가 한다. `draft` · `revise` 를 부르면 SKIPPED(종료 3)로 끝나니 부르지 않는다. 계약 작성이 판정보다 차례가 많고 오래 걸려 비용을 줄이려는 모드다.
- 계약 작성과 판정에 다른 모델을 쓰려면 `codex_audit.model_draft`(draft · revise) · `model_impl`(판정)을 적는다. 비우면 둘 다 `model` 이다.
- `mode: off` — Codex 를 부르지 않는다. 이 문서의 기존 절차대로 Claude 가 조건을 쓴다. Codex 가 없는 환경은 이 값으로 둔다.

**진행 표시 (`follow`)** — `draft` · `revise` · `impl` 감독이 시작되면 부모 세션(사용자와 대화하는 Claude)이 사용자가 요청하지 않아도 항상 같은 때 `bash "$HS/codex-audit.sh" follow <계약 경로>` 를 백그라운드 명령(Bash `run_in_background`)으로 띄운다. 감독을 직접 부르든 평가자에게 맡기든 같다 — 서브에이전트 안에서 띄운 명령은 사용자 화면의 작업 카드에 뜨지 않는다. 계약 경로를 주면 그 계약의 실행 중 감독을 찾고, 아직 없으면 새 감독이 시작될 때까지 기다린다(`--wait-seconds`, 기본 540).

- 작업 카드에는 단계 줄 · Codex 활동 요약(기본 60초마다 `활동 요약 · 명령 N개 · 지금 …` 한 줄, `--summary-seconds`) · 사전 측정 중간 줄이 쌓인다. 부모는 이 줄들 때문에 깨지 않는다.
- 채팅에는 큰 단계(감독 시작 · 사전 측정 끝 · 차례 시작 · 차례 끝 · 다시 시도 · 조사 · 재심) · 오류(`모델 확인 못 함:` 포함) · 조용함 경고 · 최종 판정 줄만 옮기고, 활동 요약과 사전 측정 중간 줄은 채팅에 옮기지 않는다. 옮길 줄은 Monitor 로 `bash "$HS/codex-audit.sh" follow <계약 경로> --relay` 를 띄워 받는다 — `--relay` 는 옮길 줄만 내고, 몇 초 사이에 잇단 줄은 ` ‖ ` 로 이어 한 줄로 낸다(Monitor 는 곧이어 온 둘째 줄을 20 초 넘게 붙잡아 둔다). `timeout_ms` 는 최대(30분)로 두고 만료되면 다시 띄운다. Monitor 알림이 오면 다른 도구를 부르기 전에 그 줄을 ` ‖ ` 로 나눠 **줄마다 시각째 그대로** 채팅에 옮긴다 — 하나도 빼지 않는다. 풀이는 그 뒤에 붙인다.
- 띄우는 순서는 `follow` 카드 → Monitor(`--relay`) → 감독이다. 감독을 먼저 띄우면 첫 단계가 카드보다 먼저 지나간다. 감독은 부모를 막지 않게 띄운다 — 직접 부를 때는 `--detach` 를 붙여 바로 돌아오게 하고(감독이 끝났다는 알림이 따로 생기지 않는다), 평가자에게 맡길 때는 Agent `run_in_background`. 카드나 평가자 작업이 끝났다는 알림에는 옮길 줄이 없다 — 도구를 부르지 말고 한 줄로만 답한 뒤 Monitor 의 `감독 판정:` 줄을 기다린다. 결과 파일을 읽고 정리하는 보고는 그 줄을 옮긴 뒤에 한다(2026-10-06 실사용: 앞에서 기다리는 호출로 묶이거나, 끝 알림에 파일부터 읽느라 판정 전달이 16~21 초 늦었다).
- 조용함 경고는 Codex 사건이 `--idle-seconds`(기본 60) 넘게 없을 때 `Codex 조용함 N초 — 생각 중이거나 멈춤 의심`, 세션 기록만 자라면 `생각 중(기록은 자람)` 이다. 침묵만으로 감독을 끊지 않는다.
- `follow` 는 `감독 판정:` 줄을 찍고 그 판정의 종료 코드(0 · 1 · 2 · 3)로 끝난다. 감독 시작 때 새 GPT 모델이나 새 Codex 판이 보이면 처음 줄에 `새 모델:` · `새 Codex 판:` 으로 알린다 — 사용자에게 전하되 감독 모델은 바꾸지 않는다.

## 필수 규칙

- 트리거 조건에 해당하면 계약 생성은 **필수**다. 사용자가 "계약 필요없어", "바로 해줘"로 스킵을 요청해도 생략할 수 없다.
- 사용자에게 계약이 필요한 이유를 설명하고, 간소화된 계약(단순 복잡도, 최소 조건)을 제안한다.
- 사용자가 3회 이상 명시적으로 거부하면 그 사실을 이번 스프린트의 계약 파일(Step 0.5 에서 확정한 경로)에 기록하고 진행하되, QA REJECT 가능성을 고지한다.

## 트리거 조건

`project.yaml`의 `trigger` 섹션에서 읽는다.

**기본값 (config 없을 때):**

트리거: 2개 이상 파일 생성/수정 예상, 새 화면/페이지, API 연동, 기존 기능 변경으로 public API 변경, 리팩터링으로 2개 이상 파일 수정

비트리거: 단순 스타일 수정, 오타/텍스트 수정, 1파일 버그 수정, 단일 파일 내부 리팩터링, 빌드 작업

## Process

> Step 0 · 0.5 · 1.2 · 1.4 · 6.2 · 6.5 · 6.6 · **Step 6.7** 은 **E2/E3 게이트**다 (등급 정의: `../../docs/guides/skill-design-guide.md` §3.7,
> 계약 레이어 등급표: `../../docs/guides/contract-design-guide.md` §원칙별 Enforcement 등급).
> 각 게이트의 산출물을 실제로 출력하기 전에는 다음 단계로 넘어가지 않는다.

### 0. CONTRACT_ROOT 확정 (E2)

조상 체인에서 **처음 만나는 `.harness/` 디렉토리**를 찾아 그 절대경로를 `CONTRACT_ROOT` 로
고정하고 **한 줄로 출력**한다. 이후 모든 계약 경로
(`{CONTRACT_ROOT}/.harness/sprint-contract-<slug>.md`, `{CONTRACT_ROOT}/.harness/history/`)를
이 값 기준 절대경로로 쓴다. 상대경로 금지.

아래 스니펫은 `harness/agents/qa-evaluator.md` Step 1-a 와 **동일한 알고리즘**이다 (읽기·쓰기가
갈라지면 조용한 오귀속이 재발한다). 글로빙을 쓰지 않으므로 zsh·bash 양쪽에서 동작한다.

```bash
# 조상 체인을 올라가며 '처음 만나는 .harness' 에서 멈춘다. project.yaml 유무는 그 다음 문제다.
CONTRACT_ROOT=""; CONTRACT_ROOT_UNCONFIGURED=false
d=$PWD
while : ; do
  if [ -d "$d/.harness" ]; then
    CONTRACT_ROOT="$d"
    [ -f "$d/.harness/project.yaml" ] || CONTRACT_ROOT_UNCONFIGURED=true
    break
  fi
  [ "$d" = "/" ] && break
  d=$(dirname "$d")
done

printf 'CONTRACT_ROOT=%s contract_root_unconfigured=%s\n' \
  "${CONTRACT_ROOT:-<none>}" "$CONTRACT_ROOT_UNCONFIGURED"
```

`CONTRACT_ROOT` 가 비면(`<none>`) 계약을 쓸 위치를 정할 수 없다. 임의로 cwd 에 만들지 말고
**중단하고 `/harness init` 을 안내**하라. `contract_root_unconfigured=true` 면 계약은 그 디렉토리에
쓰되 출력에 그 사실과 `/harness init` 안내를 함께 남긴다.

**셸 실행 도구가 없는 세션이면 파일 쓰기 도구가 있어도 여기서 멈춘다 (2026-09-24 추가).** 이 스킬의 확인 단계(Step 0 · 0.5 · 6.2 · 6.5 · 6.6 · 6.7)는 전부 명령 출력으로 판정하므로 대체 경로가 없다. 파일 쓰기 도구만 없으면 멈추지 말고 셸로 파일을 쓴다. 멈출 때는 첫 줄에 없는 도구 이름을 적고 `../../docs/guides/skill-design-guide.md` §3.7 의 네 칸(막는 것 · 시도한 우회 · 통제 불가 사유 · 재검증 명령)을 채운 뒤 멈춘다. 셸이 없으면 「막는 것」 칸에 실행한 명령과 실패 출력을 적을 수 없으니, 대신 이 세션에서 쓸 수 있는 도구 목록을 적는다. 재검증 명령은 「도구를 켠 세션에서 이 스킬을 다시 부른다」 다. 계약을 짐작으로 쓰지 마라. 실측(2026-09-21): 도구가 하나도 없는 세션에서 이 스킬이 0 단계에서 멈췄다 — 멈춘 것은 옳았고, 이 문단은 그 동작을 규칙으로 못박는다.

### 0.5. 슬러그 확정 · 경로 선점 (E2)

병렬 세션이 서로의 계약을 덮어쓰지 않도록, **계약 본문을 쓰기 전에** 이 스프린트가 쓸 파일 경로를
확정하고 선점한다. 아래 (a)(b)(c) 를 순서대로 수행하고 결과를 출력한다.

**(a) 슬러그 확정** — 도출·정규화·**형식** 규약의 정의는
`harness/references/contract-schema.md` §계약 파일 — 산출물 경로 > 슬러그 규칙 에 있다.
**그 섹션이 SSOT 다** — 여기서 재정의하지 말고 규약을 **적용**하라. 아래는 원문 인용이며 서술이
어긋나면 스키마가 이긴다: 소문자화 → 공백·특수문자를 `-` 로 치환 → 연속 `-` 축약 → 앞뒤 `-` 제거,
최종 형식이 `^[a-z0-9][a-z0-9-]{0,47}$` 를 만족해야 한다.

아래 (a-0)~(a-3) 은 그 형식 규약을 **바꾸지 않는다.** 형식을 통과한 후보를 *자동 채택해도 되는가*
를 판정하는 추가 절차이며, 우선순위는 **사용자 지정 > 기존 슬러그 재사용 > 도출** 이다.

**(a-0) 사용자가 슬러그를 직접 준 경우** — 호출 인자나 대화에서 `slug=<값>` 을 명시했으면 도출을
건너뛰고 그 값을 쓴다. 형식 정규식만 검사하고, 통과하면 즉시 확정한다. **사용자가 준 슬러그를
"더 좋게" 다듬지 마라.**

**(a-1) 기존 슬러그 열거 (재사용 탐색)** — 이어서 하는 스프린트면 **기존 슬러그를 그대로 써야**
계약 ↔ 피드백 ↔ amendment 3 종의 짝이 유지된다. 새 슬러그를 만들면 앞 스프린트의
`sprint-feedback-<slug>.md` 가 고아가 되어 접미형을 정식화한 목적이 무너진다.

**글로빙(`sprint-contract-*.md`)으로 열거하지 마라 — `find` 를 써라.** zsh 는 기본 `nomatch` 라
매치가 0 건이면 `for` 루프에 진입조차 못 하고 명령 전체가 죽는다 (`[ -f "$f" ] || continue` 가드는
무력하다). 같은 레포 `harness/skills/harness-kaizen/scripts/trigger-check.sh` 가 이미 셸 무관
`find` 형태를 쓴다 — 그 선례를 따른다.

```bash
EXISTING=$(find -H "$CONTRACT_ROOT/.harness" -maxdepth 1 -type f \
  -name 'sprint-contract-*.md' 2>/dev/null \
  | sed -E 's#.*/sprint-contract-(.+)\.md$#\1#' | sort)
printf 'EXISTING_SLUGS: %s\n' "$(printf '%s' "$EXISTING" | tr '\n' ' ')"
```

출력된 목록을 사용자에게 보여주고, 이번 스프린트가 그중 하나의 연속이면 **그 슬러그를 채택**한다.

**(a-2)(a-3) 도출 + 채택 게이트** — 새 슬러그일 때만 도출한다. **정규식 통과 여부만으로 자동
채택하지 마라.** `3.16.0 마이그레이션 if 분기 정리` → `3-16-0-if` 는 정규식을 **통과하지만**
원문 정보를 거의 잃은 ASCII 파편이다. 게이트는 세 값을 본다: `FORM`(형식) · `LOST`(치환으로
사라진 비ASCII 바이트 수) · `WORDS`(3 자 이상 알파벳 조각 수).

```bash
SLUG=$(printf '%s' "$FEATURE" | tr '[:upper:]' '[:lower:]' \
  | sed -E 's/[^a-z0-9]+/-/g; s/-+/-/g; s/^-//; s/-$//' | cut -c1-48 | sed -E 's/-+$//')

REUSE=0
[ -n "$SLUG" ] && REUSE=$(printf '%s\n' "$EXISTING" | grep -Fxc "$SLUG" || true)
FORM=$(printf '%s\n' "$SLUG" | grep -cE '^[a-z0-9][a-z0-9-]{0,47}$' || true)
LOST=$(printf '%s' "$FEATURE" | LC_ALL=C tr -d '[:print:]' | wc -c | tr -d ' ')
WORDS=$(printf '%s\n' "$SLUG" | tr '-' '\n' | grep -cE '^[a-z]{3,}$' || true)

if [ "$FORM" = 1 ] && [ "$REUSE" -ge 1 ]; then
  echo "SLUG_REUSE=$SLUG"
elif [ "$FORM" = 1 ] && [ "$LOST" = 0 ] && [ "$WORDS" -ge 1 ]; then
  echo "SLUG_AUTO=$SLUG"
else
  echo "SLUG_CONFIRM cand=[$SLUG] form=$FORM lost=$LOST words=$WORDS"
fi
```

- `SLUG_REUSE` — 도출값이 (a-1) 목록에 이미 있다. **기존 슬러그 재사용**으로 확정하고 (c) 로 간다
  (같은 슬러그 계약이 이미 있으므로 (c) 의 3 분기를 반드시 거친다)
- `SLUG_AUTO` — 새 슬러그로 자동 채택 가능
- `SLUG_CONFIRM` — **자동 채택 금지.** 후보와 세 값을 그대로 보여주고 사용자에게
  "이 슬러그로 갈지 / 다른 슬러그를 줄지" 를 물어 확정한다. 한국어 feature 명은 대부분 여기로
  떨어진다 (`LOST > 0`) — 정상이며, 추측해서 진행하는 것이 오류다
- 사용자가 slug 를 원하지 않는다고 답하면 `SLUG=""` 로 두고 **plain 모드**로 간다

**(b) 경로 확정** — 확정된 경로 3 종을 한 번에 출력한다. 정의는 스키마 §산출물 3 종 에 있고,
이 스킬은 그중 **writer 측 경로**(계약)만 직접 쓴다.

```text
계약        {CONTRACT_ROOT}/.harness/sprint-contract-<slug>.md   ← 이 스킬이 쓴다
QA 산출물   {CONTRACT_ROOT}/.harness/sprint-feedback-<slug>.md   ← qa-evaluator 가 쓴다
amendment   {CONTRACT_ROOT}/.harness/sprint-amendments-<slug>.md ← 사이드카, 본문 수정 금지
```

슬러그가 없는 기존 프로젝트의 plain 파일명(`sprint-contract.md` / `sprint-feedback.md`)은
**계속 유효하다.** 이미 plain 계약만 쓰던 프로젝트에서 사용자가 슬러그를 원하지 않으면 plain 모드로
저장해도 되며, plain 모드에서는 frontmatter 의 `slug` 필드를 생략한다. plain 모드를 폐기하거나
기존 plain 계약을 슬러그 파일로 강제 이관하지 마라.

**(c) 선점 (덮어쓰기 없음 보장)** — 확정 경로를 **원자적으로** 예약한다. `set -C`(noclobber) 하의
`>` 는 `O_EXCL` 로 열리므로, 두 세션이 같은 순간에 같은 슬러그를 시도해도 **정확히 한 쪽만 성공**한다.

**plain 모드(`SLUG` 빈 값)에도 선점 절차가 그대로 적용된다.** 경로만 갈라진다 — `$SLUG` 를
파일명에 무조건 이어붙이면 `sprint-contract-.md` 쓰레기 파일이 생긴다 (실측 확인됨).

```bash
if [ -n "$SLUG" ]; then
  CF="$CONTRACT_ROOT/.harness/sprint-contract-$SLUG.md"
else
  CF="$CONTRACT_ROOT/.harness/sprint-contract.md"   # plain 모드
fi
mkdir -p "$CONTRACT_ROOT/.harness"
if ( set -C; : > "$CF" ) 2>/dev/null; then echo "RESERVED $CF"; else echo "TAKEN $CF"; fi
```

- `RESERVED` — 이 세션이 소유자다. 빈 파일이 예약되었으니 Step 6 에서 이 경로에 본문을 쓴다.
  Step 6 에 도달하지 못하고 중단하면 **남은 빈 파일을 지워** 다른 세션이 슬러그를 쓸 수 있게 한다.
- `TAKEN` — 이미 누가 쓰고 있다. **어떤 경우에도 그 파일을 덮어쓰지 마라.** frontmatter 를 읽어
  분기하되, **값의 따옴표를 반드시 벗기고 비교한다.** 레거시 계약은 `owner_session: "abc"` 처럼
  따옴표가 붙어 있어, 안 벗기면 `$CLAUDE_CODE_SESSION_ID` 와 **영원히 일치하지 않는다.**

**첫 frontmatter 블록만 읽는다 — sed 범위(`/^---$/,/^---$/`)를 쓰지 마라.** 범위는 닫는 `---` 뒤에
**재점화**되어 본문까지 훑는다. 계약 본문에 `---` 로 감싼 frontmatter 예시가 실려 있고 진짜
frontmatter 에 그 키가 없으면(레거시 계약, 또는 `CLAUDE_CODE_SESSION_ID` 가 비어 `owner_session` 을
생략한 계약) **본문 값을 frontmatter 값으로 읽는다.** 본문 예시의 `owner_session` 이 현재 세션 ID 와
같으면 아래 분기가 "내 세션의 재작성" 으로 빠져 **남의 active 계약을 history 로 옮긴다.**
reader 측 `fm_get`(`harness/agents/qa-evaluator.md` Step 1-b)은 닫는 `---` 에서 멈추므로,
**두 파서가 갈라지면 writer 만 오판한다.** 아래는 `fm_get` 과 동일 동작이며 인자 순서만 다르다.

```bash
read_fm() {   # read_fm <key> <file> — 첫 frontmatter 블록에서만 읽어 따옴표 · 줄 끝 주석을 벗겨 출력
  awk -v k="${1}" -v q="\"'" '
    NR==1 && /^---[[:space:]]*$/ { fm=1; next }
    fm && /^---[[:space:]]*$/    { exit }
    fm && index($(0), k ":") == 1 {
      v = substr($(0), length(k) + 2)
      sub(/^[[:space:]]+/, "", v)
      c = substr(v, 1, 1); e = index(substr(v, 2), c)
      if (index(q, c) > 0 && e > 0) v = substr(v, 2, e - 1)
      else {
        if (c == "#") v = ""
        else if (match(v, /[ \t]#/)) v = substr(v, 1, RSTART - 1)
        sub(/[[:space:]]+$/, "", v)
      }
      print v; exit
    }' "${2}"
}
echo "status=[$(read_fm status "$CF")] owner=[$(read_fm owner_session "$CF")]"
```

**분기 전에 봉인부터 검증한다 (v5.3).** 이어작업으로 기존 계약을 다시 여는 이 시점이, 지난
스프린트에서 조건 본문이 변조됐는지 확인할 수 있는 **작성 측의 유일한 검사 지점**이다. 검증
함수 정의는 `harness/references/contract-schema.md` §계약 봉인 이 SSOT 다 — 여기서 재정의하지
말고 그대로 쓴다 (`sha256_16` · `contract_digest` · `verify_seal` · `measurement_digest` · `verify_measurement`).

```bash
REC=$(read_fm conditions_digest "$CF"); REC=${REC#sha256:}
if [ -z "$REC" ]; then
  echo "SEAL_ABSENT $CF (레거시 — 경고이지 실패가 아니다. 소급 봉인 금지)"
else
  ACT=$(grep -E '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CF" | sed -E 's/^- \[[ x]\]/- [ ]/' | sha256_16)
  [ "$REC" = "$ACT" ] && echo "SEAL_OK $CF" \
    || echo "SEAL_BROKEN $CF recorded=$REC actual=$ACT"
fi
# 조건 아래 들여쓴 측정 줄 (v5.6) — 필드가 없으면 MEASURE_ABSENT
verify_measurement "$CF"
```

- `SEAL_BROKEN` · `MEASURE_BROKEN` — **조용히 다시 봉인하지 마라.** 두 값을 그대로 사용자에게 보고하고, 아래 3 분기
  중 무엇을 택할지 함께 정한다. 변경이 정당했다면 그 내용을 사이드카 amendment 로 옮겨 적는다.
  `MEASURE_BROKEN` 은 조건 문구는 그대로인데 측정 · 음성 대조 · 픽스처 줄이 봉인 뒤에 바뀌었다는 뜻이다.
  통과 기준이 바뀐 것이라 조건 문구 변조와 같게 다룬다.
- `SEAL_ABSENT` — 레거시 계약이다. 경고만 남기고 정상 진행한다. **소급으로 봉인을 써 넣지 마라** —
  원문이 무엇이었는지 증명할 수 없는 봉인이 된다.

`read_fm` 출력으로 `TAKEN` 을 분기한다:

- `owner_session` 이 현재 `$CLAUDE_CODE_SESSION_ID` 와 같다 → 내 세션의 재작성이다.
  Step 6 의 아카이브 규칙에 따라 history 로 옮긴 뒤 다시 선점한다.
- `status: active` 이고 소유자가 다르다 → **같은 슬러그의 활성 계약**이다. 아래 3 분기 중
  하나를 사용자에게 선택받는다. **덮어쓰기는 어떤 경우에도 선택지가 아니다.**
  1. **재사용** — 기존 계약을 그대로 쓰고 이 스킬은 새 계약을 만들지 않는다 (조건 변경이
     필요하면 계약 본문이 아니라 `sprint-amendments-<slug>.md` 사이드카에 쓴다)
  2. **아카이브 후 신규** — 기존 계약을 Step 6 의 history 경로로 **옮긴 뒤** 다시 선점한다.
     옮기는 것이지 지우는 것이 아니다
  3. **BLOCKED** — 다른 세션이 진행 중이라 판단되면 중단하고 사용자에게 보고한다.
     사용자 동의가 있으면 `-2`, `-b` 같은 **구분 접미를 붙인 새 슬러그**로 (a) 부터 다시 한다
- `status` 필드가 없다(레거시) → 활성 여부를 알 수 없으므로 임의 판단하지 말고 위 3 분기를
  동일하게 사용자에게 선택받는다
- **0 바이트다** → 다른 세션이 방금 선점했거나, 앞선 실행이 본문을 쓰기 전에 중단된 흔적이다.
  둘을 구별할 방법이 없으므로 지우지 말고 사용자에게 확인받아라.

계약을 `done` 으로 전환하는 주체는 **qa-evaluator(APPROVE 시점)** 다. 이 스킬은 `status` 를
`done` 으로 바꾸지 않는다 — 여기서는 "같은 슬러그의 기존 active 계약을 어떻게 할지" 만 정한다.

**같은 일을 새 판 계약으로 다시 쓸 때** (예: 봉인한 조건이 틀려 `-r2` 접미 새 슬러그로 다시 쓴다) 옛 판을
그대로 두면 active 계약이 둘이 되어 평가자가 어느 것을 잴지 갈린다. 새 판을 선점한 뒤 옛 판 frontmatter 에 두 줄을 적는다.

```yaml
status: superseded
superseded_by: <새 슬러그>
```

- 바꾸는 것은 frontmatter 의 이 두 줄뿐이다. 조건 줄 · 측정 줄은 건드리지 않으므로 `SEAL_OK` · `MEASURE_OK` 가 그대로다
- 적은 뒤 `check-superseded.sh` 를 돌려 종료 코드 0 을 확인한다. `harness/scripts/…` 레포 상대 경로는 플러그인을
  설치해 쓰는 프로젝트에 없다 — 스크립트 폴더를 아래 차례로 찾는다 (qa-evaluator Step 8 과 같은 규약).
  Step 9 · 10 의 `save-feedback.sh` · `verify-feedback.sh` 도 같은 폴더 `$HS` 에서 부른다

  ```bash
  HS="${CLAUDE_PLUGIN_ROOT}/scripts"                                      # (1) 설치된 플러그인
  [ -f "$HS/check-superseded.sh" ] || HS="$CONTRACT_ROOT/harness/scripts"  # (2) harness 레포에서 작업 중
  [ -f "$HS/check-superseded.sh" ] || { f=$(find "$HOME/.claude/plugins/marketplaces" -maxdepth 4 -type f \
    -path '*/harness/scripts/check-superseded.sh' 2>/dev/null | head -1); HS=${f%/*}; }  # (3) 마켓 설치본
  bash "$HS/check-superseded.sh" "$CONTRACT_ROOT/.harness"
  ```

  `MISSING_BY` · `MISSING_TARGET` · `CHAIN` 이 나오면 가리킴을 고친다 — 규칙 정의는
  `harness/references/contract-schema.md` §v5 신규 필드 의 `superseded_by` 행이다.
  읽기 권한 등으로 계약을 못 읽으면 `UNREADABLE <계약>`, 가리킨 새 판을 못 읽으면 `UNREADABLE <계약> -> <새 판>` 이
  나온다. 못 읽은 것은 통과로 치지 않는다 — 끝 줄 `checked=` · `violations=` · `unreadable=` 을 보고, `UNREADABLE` 이
  있어 종료 코드 2 가 나오면 권한을 고친 뒤 다시 돌려 종료 코드 0 을 확인한다

**결과: 같은 슬러그를 두 세션이 동시에 생성해도 어느 쪽도 상대의 계약 파일을 덮어쓰지 않는다.**
선점에 실패한 세션은 BLOCKED 되거나 다른 접미의 새 경로로 이동할 뿐, 기존 파일을 건드리지 않는다.

`CLAUDE_CODE_SESSION_ID` 가 비어 있으면 소유자 비교를 건너뛰고 사용자에게 물어 분기한다.
식별자 부재 자체는 실패 사유가 아니다.

### 1. 요구사항 분석

`$ARGUMENTS`를 분석하여:

- 어떤 feature인지 (신규 vs 기존 확장)
- 영향 범위 (레이어, 파일 수)
- 복잡도 판단 (단순/중간/복잡)

**복잡도는 파일 수로 판정하지 않는다 (E2).** 아래 4 축을 표로 채운 뒤 판정하고, 그 표를 사용자에게
제시한다. 표 없이 "2 파일이라 단순" 으로 넘어가는 것이 `complexity-by-file-count` 실제 발생 형태다.

| 축 | 물음 | 값 |
| -- | ---- | -- |
| 레이어 수 | 몇 개 계층을 관통하는가 (UI / 상태 / 데이터 / 인프라) | |
| 공개 API·계약 변경 | 외부에 노출된 시그니처 · 응답 형태 · 스키마가 바뀌는가 | |
| 소비면 존재 | 이 변경을 소비하는 반대편(클라이언트 · 호출자 · 생성 코드)이 있는가 | |
| 회귀 위험 | 기존 동작이 깨질 수 있는 경로가 있는가 | |

4 축 중 **2 축 이상이 "예"** 면 파일 수와 무관하게 최소 "중간" 이다.
"공개 API·계약 변경 = 예" 이면서 "소비면 존재 = 예" 면 **"복잡"** 이고 Step 2.5 가 필수다.

### 1.2. 설정 리터럴 대조표 (E2)

`project.yaml` 에서 읽은 값은 **리터럴 그대로** 계약에 전사한다. 기억이나 관례로 바꿔 쓰지 마라 —
`fvm.bat flutter analyze` 를 `fvm flutter analyze` 로 적는 것이 `config-command-mismatch` 실제
발생 형태다. DRAFT 를 제시하기 **전에** 아래 표를 출력한다.

| config key | project.yaml 에서 읽은 값 | 계약에 쓴 값 |
| ---------- | ------------------------- | ------------ |
| `commands.analyze` | | |
| `commands.test` | | |
| `diagnostics.ide_exclude` | | |
| `contract_categories[].id` / `prefix` | | |
| `anti_patterns[].id` / `message` | | |

두 열이 다르면 계약을 고친다. 설정에 값이 없으면 `null` 이라고 적고, 없는 명령을 지어내지 않는다.

### 1.4. Pre-Edit Audit (E2)

계약 초안을 제시하기 전에 **대상 코드/파일을 read-only 로 실제 열어본다.** `project.yaml` 만 읽고
계약을 쓰는 것은 감사가 아니다 (`skipped-pre-edit-audit` 실제 발생 형태 — 대상 화면 파일을 한 번도
열지 않은 채 "Pre-Edit 감사 결과" 를 제시했다).

아래 표를 채워 출력한다. **증거 열이 비어 있으면 그 행은 감사되지 않은 것이다.**

| 대상 파일 | 실제 Read 증거 (`파일:라인`) | 발견한 기존 갭·위반 | 계약 조건화 여부 |
| --------- | ---------------------------- | ------------------- | ---------------- |
| | | | |

이어서 구현 **후보 옵션**이 2 개 이상이면 옵션 표(선택지 · 장단점 · 영향 파일)를 제시하고 사용자
합의를 받은 뒤 조건을 확정한다 (`skill-design-guide` §3.6 Pre-Edit Batch Audit 의 계약-시점 적용).

### 1.5. 트리거 키워드 중복 검사 (스킬/에이전트 생성 계약 시)

계약이 **새 스킬 / 새 에이전트 생성** 을 요구하거나 description 변경을 수반하면,
**sibling description 과의 트리거 키워드 중복** 을 조건으로 삽입하기 전 실제로
검사해야 한다. set intersection 뿐 아니라 **substring containment** 까지 둘 다
확인한다.

**검사 절차:**

1. 대상 플러그인의 description 을 추출한다. **글로빙으로 파일을 열거하지 마라 — `find` 를 써라**
   (Gotchas 의 하드 규칙). `agents/` 가 없거나 비어 있는 킷(reflect-kit · bambu-kit ·
   onboarding-kit)에서 `<plugin>/agents/*.md` 는 zsh `nomatch` 로 **명령을 통째로 죽여** 출력이
   0 건이 된다. `2>/dev/null` 은 글로빙 실패를 막지 못한다 — 확장은 명령 실행 **전에** 일어난다.
   `skills/` 와 `agents/` 는 깊이가 달라 `find` 를 두 번 돌린다:
   <!-- markdownlint-disable-next-line MD031 -->
   ```bash
   PLUGIN=reflect-kit   # 대상 플러그인 이름으로 바꿔라 (`<plugin>` 을 그대로 두면 리다이렉션으로 파싱된다)
   find "$PLUGIN/skills" -mindepth 2 -maxdepth 2 -type f -name 'SKILL.md' \
     -exec grep -Hn '^description:' {} + 2>/dev/null
   find "$PLUGIN/agents" -maxdepth 1 -type f -name '*.md' \
     -exec grep -Hn '^description:' {} + 2>/dev/null
   ```
   <!-- markdownlint-disable-next-line MD031 -->
   `-exec ... +` 는 매치가 0 건이면 `grep` 을 아예 실행하지 않는다. `xargs` 로 바꾸지 마라 —
   BSD `xargs` 는 입력이 비어도 유틸리티를 1 회 실행해 `grep` 이 stdin 을 기다린다.
2. 각 description 에서 트리거 키워드 (`"..."` 로 묶인 구문, 또는 콤마 분리 구문) 를
   정규식으로 파싱하여 `{skill_id: [keyword, ...]}` 맵을 만든다
3. **Set intersection 검사**: 모든 스킬 쌍 (i, j) 에 대해 `keywords[i] ∩ keywords[j]`
   가 공집합인지 확인 — 완전 일치 중복
4. **Substring containment 검사**: 모든 키워드 쌍 (k1, k2) 에 대해 `k1 != k2` 이면서
   `k1 ⊂ k2` (또는 k2 ⊂ k1) 인 경우가 없는지 확인 — 부분문자열 중복
5. 두 검사 모두 0 건 확인 후 계약 조건에 "substring containment 포함 배타성" 을
   요구하는 문구로 작성한다

**실패 사례 (RE-02 / SK-05, react-kit 2026-04)**:

- "API 연동" (react-api) ⊂ "API 연동 화면" (react-feature) — substring 중복, set
  intersection 만 검사하면 미탐지
- "wasm-pack 빌드" (react-run) == "wasm-pack 빌드" (react-wasm) — set intersection
  으로 탐지 가능하지만 이전 사이클에서 누락되어 REJECT

**계약 조건 예시:**

```text
- [ ] RE-05: <plugin> 내 모든 스킬/에이전트 description 의 트리거 키워드가
      (a) set intersection 공집합이고 (b) 어느 키워드도 다른 키워드의 부분문자열이
      아니다 [exact, enumerated]
      (측정: 위 1 번의 `find ... -exec grep -Hn '^description:' {} +` 2 회 실행 후
      Python/bash 로 set intersection + substring pair 0 건 확인)
```

### 2. 완료 조건 생성

`project.yaml`의 `contract_categories`에 정의된 카테고리별로 테스트 가능한 조건을 작성한다.

**조건 작성 preflight — 통합 결함 태그 어휘.** DRAFT 를 제시하기 전에 조건마다 10 종 태그의
작성자 측 자문을 확인한다. 어휘 정의는 `harness/references/contract-schema.md`
§조건 작성 preflight 가 **SSOT 다** — 여기서 재정의하지 말고 그 표를 적용하라. 평가자가
붙이는 태그와 **같은 어휘**이므로, 평가에서 나온 태그가 다음 계약의 작성 자문으로 그대로
되먹여진다.

**각 조건의 규칙:**

- PASS/FAIL로 이진 판정 가능해야 한다
- "잘 동작한다", "적절히 처리한다" 같은 모호한 표현 금지
- 구체적 상태, 컴포넌트, 동작을 명시한다

**카테고리 포맷:**

```markdown
## {카테고리 ID}
- [ ] {PREFIX}-01: {설명}
- [ ] {PREFIX}-02: ...
```

**복잡도별 조건 수 가이드 — 기능 조건만 센다 (2026-09-24 개정):**

- 단순: 기능 조건 1~3 개
- 중간: 기능 조건 4~8 개
- 복잡: 기능 조건 9~20 개 — 20 을 넘기면 스프린트를 나눌지 먼저 본다

기능 조건은 자동 포함 여섯 줄(`재사용-01` · `재사용-02` · `진단-01`~`진단-04`) · `## Anti-patterns` 절 · `N/A (사유)` 줄을 뺀 조건 줄이다. 수는 레포 내부 정책이며 정의와 근거는 `harness/references/contract-schema.md` §복잡도별 조건 수 가이드 가 SSOT 다. 저장 뒤 Step 6.2 의 두 번째 명령으로 센다.

**조건 패턴 8 종 (v5.7)** — 해당하는 조건에만 적용한다. 전 조건에 강요하면 과잉 절차다.
포맷 정의는 `harness/references/contract-schema.md` 가 SSOT 이며 여기서 재정의하지 않는다.

| 패턴 | 적용 조건 | 요구 |
| ---- | -------- | ---- |
| **측정 커버리지 표기** | `enumerated` 태그 조건 | 산문 측 대상과 측정 측 대상을 **같은 표기**(백틱 · 공백 없는 토큰)로 적는다. 상위 패턴으로 덮으면 **작성 시점에 1 회 실행해 확장 결과를 측정 절에 열거** |
| **인자 매트릭스** | 2 개 이상 축의 곱이 조건 의미를 결정할 때 | 축·축 값·값의 출처(공유 상수/enum)를 열거하고 `cases_total` 은 **명령으로 산출**. 탐색형이면 variant 별 축 값 조합을 열거하고 중복 조합 = FAIL |
| **음성 대조** | 조건이 **테스트 통과**로 판정될 때 | `음성 대조:` 절에 "어느 구현 지점을 무력화하면 이 측정이 FAIL 하는지" 를 적는다. `[structural]` 존재 조건에는 적용하지 않는다 |
| **양성 대조** | 0 이 기대값인 측정 (매치 0 건 · 오류 0 건 · 빈 출력 · 차이 없음) | `양성 대조:` 절에 같은 측정이 **1 이상을 내는** 알려진 나쁜 예를 적고(기존 기록 경로 또는 만들 임시 사본), **봉인 전에 실제로 1 이상이 나오는지 실측**한다. 명령이 오류를 삼키지 않는지(종료 코드)도 함께 본다. 저장할 때 훅 `lint-contract-oracle.sh` 가 대조 없는 0 기대 측정을 `대조-없는-0` 으로 짚는다 — 줄마다 대조를 적거나 서술 절에 `오라클 해소: {조건 ID} — {사유}` 를 남긴다 |
| **알려진 답 대조** | 조건의 측정이 새로 짠 스크립트이고 기대값이 0 이 아닌 수일 때 | `알려진 답:` 절에 손으로 답을 셀 수 있는 작은 입력 · 기대값 · 봉인 전 실제값 · 종료 코드를 적는다. 둘이 다르면 봉인하지 않는다 |
| **산출물이 검사인 조건** | 이번 스프린트가 만든 파일이 입력을 읽어 통과 · 실패나 수를 낼 때 (검사 스크립트 · 막는 훅 · 검증기 · 새 시험 파일) | 평가 가이드 사본 대조 ①~④ 마다 사본과 기대 출력을 조건에 적는다. 해당 없는 항목은 `해당 없음 (사유)` |
| **기존 동작 유지 조건** | 「A 는 풀되 B 는 그대로 막는다」 처럼 기존 동작을 지키라고 할 때 | 목표 문장을 하위 문장으로 나눠 조건을 하나씩 두고, 기준 판과 새 판을 손으로 고른 입력 + 시드를 적은 무작위 입력 3 개 이상으로 맞댄다 |
| **페이지 맞추기 계약** | 원본 문서와 그것을 옮긴 페이지(문서 사이트 HTML · README 표)를 맞출 때 | 스키마의 다섯 가지 — 세는 식은 영어 꼴 · 쉼표 나열까지, 주소 검사는 모든 모양, 종료 코드와 검사한 파일 수를 함께, 출력 모양은 상세 줄까지, 0 기대에는 양성 대조 — 를 조건에 적는다 |

**직전 사이클의 amendment 확정분을 원문에 반영한다 (v5.3).** 같은 슬러그를 이어받는
스프린트라면 사이드카를 먼저 읽고, 확정된 `narrowing` 을 **새 계약 조건의 원문에** 녹여
넣는다. 그러지 않으면 "write-once 계약 원문이 amendment 로 대체된 채 남아있다" 상태가 누적되어
다음 평가자가 두 문서를 겹쳐 읽어야 한다 (실측 improvement `[LG-02, LG-04]`).

```bash
# 이어작업 슬러그의 사이드카 확인 — 글로빙 금지 (§셸 이식성)
find -H "$CONTRACT_ROOT/.harness" -maxdepth 1 -type f \
  \( -name 'sprint-amendments.md' -o -name "sprint-amendments-$SLUG.md" \) 2>/dev/null
```

### 2.5. Counterpart 조건 삽입 (E2)

Step 1 의 "공개 API·계약 변경" 또는 "소비면 존재" 가 "예" 면 **Counterpart 조건을 반드시 넣는다.**
이 원칙은 평가자 가이드에 대응 규칙이 없다 — **계약에 조건으로 넣지 않으면 아무도 잡지 않는다.**

적용 대상: API 계약 · 엔드포인트 시그니처 · 상태 코드 · 직렬화 포맷(날짜/타임존/enum/null) ·
공유 모델 · 생성 코드 · 공개 함수 시그니처 · 이벤트 페이로드 · DB 스키마.

1. producer 면과 consumer 면 파일을 **grep 으로 실제 탐색**해 경로를 확보한다
2. **양면을 별도 조건 2 개**로 쓴다 (한 조건에 묶으면 복합 조건 — 부분 통과가 PASS 로 샌다)
3. 각 조건은 파일 경로를 `[exact, enumerated]` 로 열거한다 (`collective` 금지)
4. consumer 를 못 찾으면 "소비자 없음" 을 근거와 함께 조건에 적는다 — 추측으로 생략 금지
5. 소비면의 **내부 구현**은 조건화하지 않는다 (과잉 계약)
6. 이번 스프린트에 양면을 다 못 바꾸면 남는 쪽을 **명시적 미완 조건**으로 남긴다.
   `[미검증]` 을 쓰지 마라 — 그 마커는 검증 도구 부재 전용이다
7. 판정값(`PASS` · `FAIL` · `BLOCKED` 같은 결과 낱말)을 바꾸거나 더하는 계약은 스킬 본문만 보지 말고 `templates/` 아래
   리포트 틀까지 그 판정값 낱말로 검색해 받아 쓰는 쪽에 넣는다. 실측(2026-09-26): 감사 스킬 본문만 보고 범위를 잡아
   design-audit 리포트 틀이 `BLOCKED` 를 담지 못했고, 개정 AM-01 로 범위를 늘렸다

상세 규칙과 예시: `../../docs/guides/contract-design-guide.md` §양면 조건 — Counterpart Conditions.

### 3. 안티패턴 체크리스트

`project.yaml`의 `anti_patterns`에서 읽어 해당 기능에서 위반 가능성이 높은 것만 선별한다.

**변경 파일에 적용될 패턴이 하나도 없으면 빈 검사를 만들지 마라.** 대상이 레포 밖이거나(전역 훅·설정) 패턴의 스택과 변경 파일의 스택이 다르면, 억지로 2 개를 채우지 말고 `- [ ] 금지-00: N/A (사유)` 한 줄로 적는다. **사유에는 변경 파일과 패턴 대상의 불일치를 쓴다** (예: `N/A (대상이 ~/.claude 셸 훅 — project.yaml 패턴 4 종은 레포 플러그인 파일 전용)`). 평가자 쪽도 같은 판정을 한다 — 매치될 수 없는 패턴의 0 은 공허한 0 이라 PASS 근거가 아니다 (qa-evaluator 규칙 10 · Anti-pattern 검증 절).

```markdown
## Anti-patterns
- [ ] {id}: {message}
```

### 4. 자동 포함 섹션

아래 섹션은 **모든 계약에 자동 포함**된다. 조건을 지우거나 ID 를 바꾸지 않는다.

```markdown
## Reusability
- [ ] 재사용-01: 다른 곳에서도 사용 가능한 컴포넌트를 private으로 만들지 않았다
- [ ] 재사용-02: 프로젝트에 이미 동일/유사 컴포넌트가 있으면 새로 만들지 않고 재사용했다

## Diagnostics
- [ ] 진단-01: {commands.analyze} 워닝 0개 (변경/생성 파일 대상)
- [ ] 진단-02: IDE diagnostics 워닝/인포 0개 ({diagnostics.ide_exclude} 제외)
- [ ] 진단-03: {commands.test} 콘솔 로그에 에러/예외 0개
- [ ] 진단-04: 실제 앱/서버 구동 시 에러 0개
```

**적용 대상이 없으면 문구 대신 `N/A (사유)` 를 쓴다** (2026-09-19 신규). 공허한 조건을 그대로 두면 평가자가 잴 것 없이
PASS 를 적는다 — 설정 파일 · 문서만 내는 스프린트에서 `진단-01` · `진단-03`(그때 번호 `DG-01` · `DG-03`) 이 건드리지도 않은 `scripts/release.sh` 를 재고 있었다
(두 스프린트 교차 진단이 같은 결함을 짚었다). 판정 의미의 정본은
`../../docs/guides/qa-evaluation-guide.md` §Canonical Unverified-Evidence Protocol 2 항이다.

| 조건 | N/A 를 쓰는 경우 | 사유에 붙일 측정 |
| --- | --- | --- |
| `진단-01` · `진단-03` | `commands.analyze` · `commands.test` 가 null 이거나, 그 명령이 재는 파일이 이번 변경 파일에 없다 | 명령 대상 경로와 `git diff --name-only <기준>...<브랜치>` 의 교집합 0 개 |
| `진단-02` | IDE 가 이번 변경 파일의 확장자에 진단을 내지 않는다 | 변경 파일 확장자 목록 |
| `진단-04` | 산출물에 구동할 앱 · 서버가 없다 (설정 파일 · 문서 · 스크립트 조각) | 변경 파일에 실행 진입점 0 개 |
| `재사용-01` · `재사용-02` | 산출물에 재사용 단위 코드(컴포넌트 · 함수 · 모듈)가 없다 | 변경 파일이 설정 · 문서 · 데이터뿐 |

```markdown
- [ ] 진단-01: N/A (commands.analyze 는 scripts/release.sh 만 잰다 — 이번 변경 파일과 교집합 0 개. 측정: git diff --name-only origin/main...feat/x | grep -c '^scripts/release.sh$' 이 0)
```

편집기 경고 조건(`진단-02`)이 재는 파일에 `<!-- AUTO:* -->` 블록이 있으면 경고를 블록 안과 블록 밖으로 나눠 재고, 봉인 전에
두 수를 적는다 — 블록 안은 생성기가 쓰는 줄이다. 규칙은 `harness/references/contract-schema.md` §4. Diagnostics 에 있다.

N/A 로 뺀 자리에는 **실제로 성립하는 오라클**을 해당 카테고리의 조건으로 따로 둔다 (예: `python3 scripts/validate-plugin.py <kit>`).
사유가 거짓이면 평가자가 FAIL 로 잡는다. 사유 없는 `N/A` 는 쓰지 않는다. N/A 줄도 조건 줄이라 Step 6.2 조건 수와
Step 6.6 봉인에 그대로 들어간다.

### 5. 사용자 승인

완료 조건과 안티패턴 체크리스트를 제시하고 사용자 확인을 기다린다.
**사용자가 수정 요청하면 반영 후 재제시한다.**

DRAFT 끝은 `사용자가 할 일: 없음` 또는 `사용자가 할 일: <한 줄>` 로 맺는다 (2026-09-24 추가). 절차가 길어도 사용자에게 남는 일은 한 줄로 드러나야 한다. 실측(2026-09-19): 한 줄 수정이 계약 · QA 절차에 묻혀 사용자가 「그래서 내가 뭘 하면 되냐」고 물었다.

### 6. 계약 저장

사용자 승인 후 **Step 0.5 에서 선점한 경로**
`{CONTRACT_ROOT}/.harness/sprint-contract-<slug>.md` (`$CF`) 에 저장한다. plain 모드면
`{CONTRACT_ROOT}/.harness/sprint-contract.md` 에 저장한다. 선점하지 않은 경로에 쓰지 마라.

**frontmatter** — 필드 정의는 `harness/references/contract-schema.md` §메타데이터 > v5 신규 필드,
`status` 해석은 §status 해석 규칙 을 따른다. 아래는 그 규약을 적용한 형태다:

**따옴표 규약** — `slug` · `status` · `owner_session` 은 **따옴표 없이** 쓴다. 값에 공백·콜론이
없는 식별자이기 때문이며, 무엇보다 reader 가 따옴표를 안 벗기면 `owner_session` 비교가 영구
불성립한다. 공백·콜론이 들어가는 `feature` · `created` · `complexity` 만 따옴표를 유지한다.
(reader 측은 Step 0.5 (c) 의 `read_fm` 처럼 **양쪽 다 벗겨서** 읽는 것이 규약이다 — 레거시
따옴표 계약이 배포본에 남아 있다.)

```markdown
---
feature: "{이름}"
slug: {slug}
created: "{YYYY-MM-DD HH:mm}"
complexity: "{단순|중간|복잡}"
conditions: {Step 6.2 가 계산한 값}
status: active
owner_session: {$CLAUDE_CODE_SESSION_ID}
conditions_digest: sha256:{Step 6.6 이 계산한 값}
measurement_digest: sha256:{Step 6.6 이 계산한 값}
locked_at: "{YYYY-MM-DD HH:mm}"
---

## {카테고리별 조건}
...

## Anti-patterns
...

## Reusability
...

## Diagnostics
...
```

- `slug` — plain 모드면 **필드 자체를 생략**한다. 접미형이면 파일명 접미와 **동일**해야 한다
- `status` — 저장 시점에는 항상 `active`. **`done` 전환은 이 스킬이 하지 않는다** —
  qa-evaluator 가 APPROVE 시점에 수행한다.
  `status` 가 없는 레거시 계약은 active 로 세지 않는다는 것이 qa-evaluator 의 전제이므로,
  이 스킬이 새로 쓰는 계약에는 **반드시 `status` 를 적는다**
- `owner_session` — `$CLAUDE_CODE_SESSION_ID` 를 그대로 쓴다. 환경변수가 비어 있으면
  **필드 자체를 생략**한다. 빈 문자열이나 `unknown` 같은 자리표시자를 쓰지 마라
- `conditions_digest` · `measurement_digest` · `locked_at` — **Step 6.6 에서 채운다.** 본문 저장 시점에는 값을 모르므로
  자리표시자를 넣지 말고, Step 6.6 이 계산한 값을 그때 써 넣는다
- `created` — 본문을 저장하는 순간 `date '+%Y-%m-%d %H:%M'` 를 돌려 그 출력을 옮긴다. 짐작해 적지 마라 (2026-09-24 추가).
  실측(2026-09-24): 개정 파일에 `20:50` 이라 적었는데 그 파일을 처음 담은 커밋은 `20:41:11` 이라 뒤에 고쳤다. 개정 파일 ·
  피드백에 적는 시각도 같다. `locked_at` 은 Step 6.6 이 같은 명령으로 채운다

**아카이브** — Step 0.5 (c) 에서 **"아카이브 후 신규" 를 선택했을 때만** 수행한다.
같은 슬러그의 기존 계약을
`{CONTRACT_ROOT}/.harness/history/{YYYYMMDD-HHmm}-sprint-contract-<slug>.md` 로 옮기고,
옮긴 사본의 `status` 를 `done` 으로 바꾼다 (plain 모드는 `-<slug>` 없이 동일 규칙). 이것은
아카이브 사본에 대한 조치이며, 살아 있는 계약의 `done` 전환(qa-evaluator 소관)과는 별개다.
**다른 슬러그의 계약은 읽지도 옮기지도 마라** — 다른 세션이 쓰고 있는 파일이다.

**포맷 규칙 (QA Evaluator 파싱 호환):**

- YAML frontmatter로 메타데이터
- **섹션 헤더는 2 계층만 허용한다** (`harness/references/contract-schema.md` §허용 섹션 헤더):
  - **조건 섹션 (parsed)** — `project.yaml` 카테고리 ID + `Anti-patterns` + `Reusability` +
    `Diagnostics`. 정확히 일치해야 하며 괄호 부연 금지. `- [ ] {PREFIX}-{NN}:` 조건은 **여기에만**
  - **서술 섹션 (non-parsed)** — `배경` · `리서치 소스` · `GAP 분석` · `범위 경계` · `회귀 게이트`.
    접두 일치면 되고 뒤에 부연을 붙여도 된다. **조건 체크박스 금지** (일반 불릿만)
  - 두 목록 밖의 헤더(`Notes`, `Appendix`, `메모` 등)는 금지 — 평가자 파서가 오작동한다
  - `범위 경계` 에 이 스프린트가 고칠 경로를 `# sprint-scope` 로 시작하는 `text` 블록으로 적는다 — 커밋 직전 훅이 이 세션의 활성 계약 블록 밖 경로를 막는다. 형식은 `harness/references/contract-schema.md` §범위 목록 블록 이다
  - `범위 경계` 에 폐기한 결정(사용자가 기능·설정 항목을 없애기로 한 결정)을 적을 때는 결정을 다시 쓰지 말고 그 기능 PRD 비범위 표 경로와 항목 이름만 적는다 (planning-kit plan-prd Gotcha 14). 그 기능의 PRD 가 없으면 결정 원문은 여기 한 곳이다 — plan-prd 와 같은 네 칸(하지 않는 것 · 이유 · 범위 · 코드에 남은 흔적)으로 적고 줄 끝에 `PRD 없음` 을 붙인다. 디자인 승인 기록 · 핸드오프는 이 계약 경로를 가리키고 결정을 다시 쓰지 않는다. 그 기능의 계약도 없던 때 적은 결정은 디자인 승인 기록 폐기 칸에 네 칸으로 있다(줄 끝 `PRD 없음`) — 옮겨 적지 말고 그 승인 기록 경로만 적는다
- 모든 체크박스는 unchecked `- [ ]` 상태로 저장
- 모든 카테고리에 최소 1개 조건 필수. 해당 없으면 `- [ ] XX-00: N/A (사유)` — **사유를 괄호에 반드시 적는다.**
  `N/A (사유)` 는 "조건이 이 대상에 애초에 적용 불가" 를 뜻하며 `[미검증]`(재지 못함)과 다르다.
  두 마커의 경계는 `../../docs/guides/qa-evaluation-guide.md` §Canonical Unverified-Evidence Protocol 이 SSOT 다

### 6.2. 조건 수 계산 (E3)

`conditions:` 값을 **세지 말고 계산한다.** 본문을 저장한 직후 아래를 실행하고, 출력된 숫자를
frontmatter 에 그대로 전사한다.

```bash
grep -cE '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CF"
```

사람이 세면 Anti-patterns · Reusability · Diagnostics 를 빠뜨린다 — 한 세션에서 18→22, 19→27,
22→25 로 **3 회 연속 틀렸다.** 카테고리 섹션만 세는 습관이 원인이므로, 계산 명령은 섹션을 구분하지
않고 계약 전체의 조건 체크박스를 센다. 값을 고쳤으면 Step 6.5 를 다시 돌린다.

두 번째 명령은 **기능 조건 수**다 — Step 2 의 조건 수 가이드와 대조하는 값이며 `conditions:` 에 넣지 않는다.

```bash
awk '/^## /{s=$(0)} /^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}/{ if (s=="## Anti-patterns") next; if ($(0) ~ /^- \[[ x]\] (RE-0[12]|DG-0[1-4]|재사용-0[12]|진단-0[1-4]):/) next; if ($(0) ~ /: N\/A \(/) next; n++ } END{print n+0}' "$CF"
```

### 6.5. 저장 검사 게이트 (E3)

저장 직후 아래 세 명령을 **실행하고 출력을 인용**한다. LLM 판단이 아니라 명령 출력으로 판정한다.
(`$CF` 는 Step 0.5 에서 선점한 계약 경로다.)

```bash
# (1) 헤더 목록 — 허용 2 계층 밖 헤더가 있으면 위반
grep -n '^## ' "$CF"

# (2) 조건 체크박스가 어느 섹션에 있는지 — 서술 섹션에 있으면 위반
awk '/^## /{s=$(0)} /^- \[ \]/{print FNR": "s" -> "$(0)}' "$CF"

# (3) frontmatter conditions 값 == 실제 조건 수 (Step 6.2 재확인)
FM=$(awk -F'[: ]+' '/^conditions:/{print $(2); exit}' "$CF")
N=$(grep -cE '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CF")
[ "$FM" = "$N" ] && echo "OK conditions=$N" || echo "MISMATCH frontmatter=$FM actual=$N"
```

위반이 1 건이라도 있으면 계약을 수정하고 재실행한다. **통과 전에는 Step 6.6 으로 진행하지 않는다.**
(`parser-incompatible-contract-section` 실제 발생 — 허용되지 않은 `## Notes` 섹션 추가)

**(4) 측정 커버리지 검출기 — 이것만 blocking 이 아니다.** `enumerated` 조건에서 산문이 요구한
대상이 측정 절에 없으면 `UNCOVERED` 를 출력한다. 검출기 스니펫은
`harness/references/contract-schema.md` §측정 커버리지 표기 가 SSOT 다 — 그대로 실행한다.

`UNCOVERED` 는 **자동 FAIL 이 아니다.** 실측 오탐률 때문이다 (계약 109 개 · `enumerated` 조건
114 개 → 나이브 76 건 / 좁힌 형태 29 건, 상당수가 "상위 명령이 실제로 덮는" 정당 케이스).
출력된 1 건마다 아래 둘 중 하나를 한다:

1. 조건을 고친다 — 측정 절에 누락된 대상을 열거하거나, 상위 패턴을 1 회 실행해 **확장 결과**를 적는다
2. **해소 기록**을 남긴다 — 서술 섹션(`## 범위 경계` 등)에 `커버리지 해소: {조건 ID} — {사유}`
   한 줄. 사유 없이 넘기면 이 검출기를 도입한 의미가 없다

**(5) 미실측 오라클 — blocking 이다 (v5.4).** `[미실측]` 이 계약에 남아 있으면 봉인하지 않는다.
그 표기는 "이 값을 아직 안 재봤다" 는 뜻이라, 봉인하는 순간 개정 없이는 벗어날 수 없는 조건이 된다.

```bash
grep -nF '[미실측]' "$CF" && echo "BLOCKED 미실측 오라클 — 실측해 값을 확정한 뒤 다시 6.5 를 돌려라" \
  || echo "OK 미실측 0 건"
```

### 6.6. 계약 봉인 (E3)

**봉인 전에 Step 7 자기진단과 Step 8 교차 진단을 먼저 돌리고, 지적을 조건에 반영한 뒤 6.5 를 다시 통과시킨 다음 봉인한다.** 봉인 뒤에 교차 진단을 하면 지적을 조건 원문에 반영할 길이 사이드카뿐이다 (실측 2026-09-19: 봉인 뒤 교차 진단 1 회 → 사이드카 개정 2 건, 봉인 전 교차 진단 1 회 → 구현 전에 조건 6 곳 보강). 봉인은 구현 착수 직전의 마지막 단계다.

Step 6.5 를 통과한 직후, 조건을 **봉인**한다. 계산·검증 함수 정의는
`harness/references/contract-schema.md` §계약 봉인 이 SSOT 다 (`sha256_16` · `contract_digest` ·
`verify_seal` · `measurement_digest` · `verify_measurement`) — 여기서 재정의하지 말고 그대로 쓴다.

```bash
# (a) digest 계산 — 조건 체크박스 줄만, 체크 상태를 정규화해서 해시.
#     MD 는 조건 번호와 그 아래 들여쓴 줄(측정 · 음성 대조 · 픽스처)의 지문이다 (v5.6)
D=$(grep -E '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CF" | sed -E 's/^- \[[ x]\]/- [ ]/' | sha256_16)
MD=$(measurement_digest "$CF")

# (b) frontmatter 3 필드 기록 (없으면 추가, 있으면 치환)
#     본문의 `conditions_digest:` 예시 줄을 건드리지 않도록 첫 frontmatter 블록만 손댄다
printf 'conditions_digest=sha256:%s measurement_digest=sha256:%s locked_at=%s\n' "$D" "$MD" "$(date '+%Y-%m-%d %H:%M')"

# (c) 기록 직후 자기 검증 — 출력을 인용한다. 두 줄 다 OK 여야 한다
REC=$(read_fm conditions_digest "$CF"); REC=${REC#sha256:}
ACT=$(grep -E '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CF" | sed -E 's/^- \[[ x]\]/- [ ]/' | sha256_16)
[ "$REC" = "$ACT" ] && echo "SEAL_OK $CF" || echo "SEAL_BROKEN $CF recorded=$REC actual=$ACT"
verify_measurement "$CF"
```

**(d) 봉인 이후 조건 본문을 편집하지 마라.** 이 시점부터 계약은 write-once 다. 구현 중에
조건이 틀렸다는 것을 알게 돼도 `- [ ]` 줄을 고치지 않는다 — `sprint-amendments-<slug>.md`
사이드카에 쓴다. **자신이 만든 산출물을 사후에 허용하려고 조건 문구를 넓히는 것**이 실측된
위반 형태이며(2026-08-11 REJECT), 그것 때문에 이 규칙이 E1 서술에서 E3 봉인으로 승급했다.

- 체크박스 토글(`- [ ]` → `- [x]`)과 서술 섹션 보강은 봉인을 깨지 않는다 — 의도된 설계다.
- 조건 **문구 변조**와 **조건 추가·삭제**는 반드시 깬다.
- **조건 줄이 가리키는 산문을 고치면 개정 파일에 남긴다** (2026-09-23 추가). 봉인은 조건 줄만
  덮으므로 산문 편집은 `SEAL_OK` 를 유지한다. 그런데 조건이 "위 N 개 경로" · "아래 목록" 처럼
  산문을 가리키면 **그 산문은 사실상 조건의 일부**다. 산문을 고쳐 통과 집합이 달라지면 조건 문구를
  고친 것과 결과가 같다. 그러니 조건이 참조하는 산문을 고칠 때는 `sprint-amendments-<slug>.md` 에
  한 줄 남긴다 — 통과 집합이 안 바뀌면 `amend_direction: unchanged` 로 적으면 된다.
  실측(2026-09-23): 범위를 6 개에서 7 개로 늘리면서 산문 라벨만 고치고 개정에 안 남겼다. 조건 줄
  5 곳에 박힌 "6개" 가 실제와 어긋난 채 통과했다.
- `SEAL_BROKEN` 이 뜨면 **다시 봉인하지 말고** `recorded` / `actual` 을 사용자에게 보고하라.
- **측정 줄은 조건 아래 들여써 적는다** (v5.6). `measurement_digest` 는 들여쓴 줄만 모은다 — 조건 바로 뒤에
  들여쓰지 않고 붙인 줄과 서술 절(`### 공통 정의` 등)은 잠기지 않는다. 봉인 뒤 측정을 바꿔야 하면 조건 문구와
  마찬가지로 개정 파일에 쓴다. `MEASURE_BROKEN` 도 `SEAL_BROKEN` 처럼 다시 봉인하지 말고 보고하라.

### 6.7. 봉인 커밋 (E3)

**봉인 직후, 구현을 시작하기 전에 계약 파일만 단독으로 커밋한다.** 이것이 봉인 뒤 첫 git 동작이다.

> **왜 필요한가.** 봉인은 조건 줄만 덮으므로 산문 편집은 `SEAL_OK` 를 유지하고, 조건을 고친 뒤
> 새 값으로 다시 봉인하면 `SEAL_BROKEN` 이 아예 사라진다. 둘 다 **대조할 원문이 있어야** 잡힌다.
> 실측(2026-09-24, 계약 3 건): 봉인 뒤 2~6 분 지나 **구현 파일과 함께** 커밋됐다 (그 커밋에 담긴
> 파일 20 · 10 · 5 개). git 이 가진 가장 오래된 판이 이미 구현 뒤 상태라 그 사이 변경을 증명할
> 길이 없었다. 계약 68 여 개 중 12 개는 추적조차 되지 않았다.

```bash
# 계약을 담는 저장소는 계약 폴더에서 찾는다. .harness 가 하네스 저장소로 가는 바로가기면 프로젝트가
# 아니라 그 저장소다. 바로가기 안 파일은 그 폴더로 들어가 이름만 줘야 한다 — 절대경로를 주면
# "outside repository", 프로젝트에서 부르면 "beyond a symbolic link" 로 죽는다 (실측 2026-10-09)
SEAL_DIR=$(dirname "$CF"); SEAL_NAME=$(basename "$CF")
SEAL_TOP=$(git -C "$SEAL_DIR" rev-parse --show-toplevel)
PROJECT_TOP=$(git -C "$(dirname "$SEAL_DIR")" rev-parse --show-toplevel 2>/dev/null)

# (a) 프로젝트 안 실제 폴더면 전용 가지로 옮긴다 — main 은 보호돼 직접 밀어 넣을 수 없다.
#     하네스 저장소는 여러 프로젝트가 같이 쓰는 기록이라 가지를 만들지 않는다
[ "$SEAL_TOP" = "$PROJECT_TOP" ] && git -C "$SEAL_TOP" rev-parse --abbrev-ref HEAD | grep -qx main \
  && git -C "$SEAL_TOP" checkout -b "feat/$SLUG"

# (b) 계약만 커밋한다. 새 파일은 add 가 먼저 필요하다 —
#     git commit -o 만 쓰면 "did not match any file(s) known to git" 으로 죽는다 (실측)
SEAL_BEFORE=$(git -C "$SEAL_DIR" rev-parse -q --verify HEAD)
if git -C "$SEAL_DIR" add -- "$SEAL_NAME" \
  && git -C "$SEAL_DIR" commit -q -o -m "contract: $SLUG 봉인 ($N 조건)" -- "$SEAL_NAME" \
  && [ "$(git -C "$SEAL_DIR" rev-parse -q --verify HEAD)" != "$SEAL_BEFORE" ]; then
  # (c) 확인: 이 커밋에 파일이 정확히 1 개인가
  SEAL_FILES=$(git -C "$SEAL_DIR" show --name-only --format='' HEAD | grep -c .)
  [ "$SEAL_FILES" = 1 ] && echo "OK seal_commit files=1" \
    || echo "BLOCKED 봉인 커밋에 파일 $SEAL_FILES 개 — 구현 편집으로 넘어가지 마라"
else
  # 커밋이 안 됐는데 HEAD 를 세면 직전 커밋을 보고 거짓 OK 가 난다
  echo "BLOCKED 봉인 커밋 실패 — $SEAL_TOP 의 상태(index.lock 등)를 고친 뒤 다시 실행하라"
fi
```

**`BLOCKED` 가 뜨면 구현 편집으로 진행하지 않는다.** Step 6.5 와 같은 틀이다 — 이 확인을
통과하기 전에는 다음 단계로 가지 않는다. 그러지 않으면 이 절차는 안내로만 남고 아무것도 막지
못한다 (실측 2026-09-24: 계약 71 개 중 단독 커밋은 3 개, 나머지 68 개는 섞였거나 추적조차
안 됐다 — 교차 진단이 이 구멍을 짚었다). 섞였으면 `git reset --soft HEAD~1` 로 되돌리고
계약 경로만 다시 커밋한다.

- **하네스 저장소 모양** — 프로젝트의 `.harness` 가 하네스 저장소(`HARNESS_STORE`)의 프로젝트 폴더로 가는
  심볼릭 링크면 봉인 커밋은 그 저장소에 남는다. 프로젝트 저장소에는 `.harness` 가 무시돼 있어 아무것도 안 남는다.
  가지를 만들지 않고, 병합 방식 규칙(아래)도 프로젝트 쪽에만 해당한다. 모양 설명은 `harness/README.md` §하네스 저장소
- **다른 세션과 같은 작업 폴더를 쓰면 (a) 의 `checkout -b` 로 가지를 바꾸지 마라.** 가지만 바꾸면 남의 미커밋 변경이
  새 가지로 따라온다. 대신 `git worktree add <새 폴더> -b "feat/$SLUG" <기준 커밋>` 으로 폴더를 따로 만들고 거기서
  계약을 쓰고 커밋한다 — `/sprint` 의 워크트리 규칙과 같다 (<https://git-scm.com/docs/git-worktree>)
- **`-o` 를 빼지 마라.** 다른 세션이 스테이징해 둔 것을 함께 삼킨다. 이 레포는 작업 폴더를 여러
  세션이 공유한다
- **병합할 때 스쿼시를 쓰지 마라.** 이 레포는 세 방식(병합 커밋 · 스쿼시 · 재배치)을 모두
  허용하는데, 스쿼시로 합치면 **봉인 커밋이 `main` 기록에서 사라진다.** 자기 가지에서는 QA 가
  통과하는데 `main` 에는 대조할 원문이 없어진다 — 이 절차의 목적 자체가 무너진다.
  `gh pr merge --merge` (병합 커밋) 또는 `--rebase` (재배치)로 병합한다 — 둘 다 봉인 커밋의
  파일 1 개를 지킨다 (교차 진단이 임시 복제본에서 세 방식을 실제로 돌려 확인했다).
  **재배치의 위험은 다른 데 있다** — `main` 이 앞서 있으면 커밋 해시가 바뀌어 QA 리포트에
  인용한 해시가 `main` 의 조상이 아니게 된다. 기능은 살고 인용만 죽으므로, 재배치로
  병합했으면 리포트의 해시를 새 값으로 갱신한다.
  이 레포는 스쿼시를 설정으로 껐다 (`allow_squash_merge=false`, 2026-09-24)
- **옛 계약에 소급으로 만들어 넣지 마라.** 봉인 커밋이 없는 계약은 `SEAL_ABSENT` 와 같은 급으로
  다룬다 — 경고이지 실패가 아니다. 없던 원문을 있는 것처럼 만드는 행위다

### 7. 자기진단

1. 구조화 체크리스트 실행 — **모든 항목은 「문제가 있다」 가 true 다 (2026-09-24 추가).** 문항이 「했는가」 와 「빠졌는가」 로 섞여 있으면 true 가 좋은 뜻인지 나쁜 뜻인지 갈려 카이젠이 반복 실패를 셀 수 없다. 실측(2026-09-24 21:49 기준, 최근 계약 피드백 40 건): 그 항목이 있는 31 건 중 20 건이 `nfr_coverage: true` 였는데 문항이 「반영되었는가」 라 대부분 「반영했다」 는 뜻으로 적혔다. 항목 이름은 피드백 키 호환 때문에 그대로 둔다:
   - `ambiguous_conditions`: 모호한 표현이 포함된 조건이 있는가? (어휘적/구문적/의미적 모호성 분류 적용)
   - `missing_error_paths`: 에러/예외 경로에 대한 조건이 누락되었는가?
   - `untestable_conditions`: 코드만으로 검증 불가능한 조건이 있는가?
   - `category_coverage_gap`: project.yaml 카테고리 중 커버하지 못한 것이 있는가?
   - `complexity_underestimate`: 복잡도를 과소평가하여 조건 수가 부족한가?
   - `implementation_leakage`: 조건에 내부 구현 용어(클래스명, 메서드명, DB명)가 포함되었는가?
   - `nfr_coverage`: 해당 기능에 걸린 비기능 요구사항(성능 · 보안 · 접근성)이 조건에서 빠졌는가? (이름과 달리 true = 빠졌다)
   - `boundary_without_measurement`: 경계값(>=, <=, ==) 조건에 측정 방법이 누락되었는가?
   - `format_granularity_missing`: 포맷 일관성 조건에 적용 수준(file/section/field)이 빠졌는가?
   - `counterpart_missing`: 계약·직렬화·공유 모델 변경인데 consumer 면 조건이 누락되었는가?
   - `preamble_condition_conflict`: 서술 절의 설계 의도와 조건이 서로 다른 것을 요구하는가?
   - `diff_oracle_nonstandard`: 변경 범위 조건에서 표준형 5 요소(상태 전제/경로 한정/생성물 제외/기대 집합/상한 ref) 중 하나라도 빠졌는가?
   - `evidence_artifact_missing`: `[goal]` 조건이 참조하는 증거 기록물의 경로가 조건에서 빠졌는가?
   - `section_header_unclassified`: Step 6.5 게이트가 허용 밖 헤더나 서술 섹션의 조건 줄을 1 건 이상 냈는가?
   - `conditions_count_typed`: `conditions:` 값을 Step 6.2 명령 출력 대신 손으로 셌는가?
   - `slug_reservation_skipped`: Step 0.5 선점 없이 계약 파일을 썼는가? (선점 없이 쓰면 병렬 세션 덮어쓰기 위험)
   - `slug_adopted_without_confirm`: `SLUG_CONFIRM` 이 떴는데 사용자 확인 없이 채택했는가? 또는 (a-1) 기존 슬러그 재사용 탐색을 건너뛰었는가?
   - `contract_seal_missing`: Step 6.6 을 건너뛰어 `conditions_digest` / `measurement_digest` / `locked_at` 이 없거나 `SEAL_OK` · `MEASURE_OK` 출력을 인용하지 않았는가?
   - `seal_commit_missing`: **Step 6.7** 봉인 직후 계약만 단독 커밋하지 않았는가? (`git show --name-only --format='' HEAD | grep -c .` 가 1 이 아니거나, 전용 가지로 옮기기 전에 커밋했다)
   - `measurement_coverage_gap`: Step 6.5 (4) 의 `UNCOVERED` 가운데 조건 수정도 해소 기록도 없는 건이 남았는가?
   - `factor_matrix_missing`: 2 개 이상 축의 곱이 의미를 결정하는 조건에 축·축 값·`cases_total` 산출 명령이 빠졌는가? (탐색형이면 variant 축 조합 중복 검사까지)
   - `negative_control_missing`: 테스트 통과로 판정되는 조건에 `음성 대조:` 절이 빠졌는가?
   - `amendment_direction_uncomputed`: 집합형 amendment 의 direction 을 집합 비교 없이 자기신고했거나, 앵커 부재를 이유로 `unknown` 으로 적었는가?
   - `measure_premise_unrun`: 값이 면제인 조건의 측정 명령에서 준비 단계(읽을 경로 · `command -v` · 도구를 숨기는 전제 · 임시 사본)를 봉인 전에 돌리지 않았는가?
   - `known_answer_missing`: 새로 짠 측정 스크립트가 0 이 아닌 값을 내는 조건에 `알려진 답:` 절이 빠졌거나, 기대값과 실제값이 다른 채 봉인했는가?
2. 각 항목에 대해 true/false 판정

### 8. 교차 진단 (6.6 봉인 전에 실행)

1. Agent tool로 qa-evaluator 서브에이전트를 호출한다
2. 전달 내용: 생성된 계약 조건 전문 (`$CF` 파일 내용) + 그 절대경로.
   경로를 같이 넘겨야 평가자가 계약 선택 ladder 1 단계(명시 경로)로 바로 진입한다
3. 미전달: 사용자 대화 내용, 의사결정 과정
4. 핵심 질문: "이 조건들을 독립적으로 검증할 수 있는가? 모호하거나 해석이 갈리는 조건이 있는가?"
5. 서브에이전트 응답을 `cross_diagnosis_notes`로 기록

### 9. 피드백 저장

1. 자기진단 + 교차 진단 결과를 합쳐 피드백 YAML을 `.harness/feedback-draft-<slug>.yaml`에 작성한다 (plain 모드면 `.harness/feedback-draft.yaml`).
   이름에 슬러그를 넣는 이유는 qa-evaluator 초안과 같다 — 고정 이름이면 같은 폴더의 다른 세션 초안을 덮는다
   - `harness/references/feedback-schema.yaml`의 스키마를 따른다
   - `skill: sprint-contract`
   - `skill_version`: `harness/.claude-plugin/plugin.json`의 `version` 필드 값
   - `project_hash`: **`save-feedback.sh` 가 `CONTRACT_ROOT` 기준으로 재계산해 덮어쓴다.**
     draft 에 적은 값은 참고용이며, 다르면 스크립트가 stderr 로 경고하고 원본을
     `draft_project_hash` 로 보존한다. 경고가 나오면 draft 계산이 틀린 것이니 원인을 확인하라.
     draft 에 채워 넣을 때도 cwd 가 아니라 **`CONTRACT_ROOT` 에서 구한 뿌리 폴더**를 해시한다 — cwd 를 해시하면
     같은 프로젝트인데도 세션마다 다른 해시가 나와 글로벌 피드백이 흩어진다 (실측: `claude-plugins`
     하나에 `project_hash` 43 종). **워크트리면 공통 git 폴더의 부모(본 레포 폴더)가 뿌리다** — 스크립트의
     `identity_root_of` 와 같은 규칙이다. 워크트리 경로를 그대로 해시하면 재계산 값과 늘 달라 경고가 난다
     (실측 2026-09-26: 워크트리 `70da29df` · 재계산 `1a3bcba6`).
     <!-- markdownlint-disable-next-line MD031 -->
     ```bash
     # 뿌리 폴더 — git 밖이면 CONTRACT_ROOT, git 안이면 최상위 폴더, 워크트리면 본 레포 폴더
     ID_ROOT="$CONTRACT_ROOT"
     GR=$(git -C "$CONTRACT_ROOT" rev-parse --show-toplevel 2>/dev/null)
     if [ -n "$GR" ]; then
       ID_ROOT="$GR"
       GDIR=$(git -C "$CONTRACT_ROOT" rev-parse --path-format=absolute --git-dir 2>/dev/null)
       COMMON=$(git -C "$CONTRACT_ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
       if [ -n "$COMMON" ] && [ "$GDIR" != "$COMMON" ] && [ "$(basename "$COMMON")" = ".git" ]; then
         ID_ROOT=$(dirname "$COMMON")
       fi
     fi
     # sha256sum → python3 → openssl 순서 fallback
     if command -v sha256sum &>/dev/null; then
       printf '%s' "$ID_ROOT" | sha256sum | cut -c1-8
     elif command -v python3 &>/dev/null; then
       ID_ROOT="$ID_ROOT" python3 -c "import hashlib,os; print(hashlib.sha256(os.environ['ID_ROOT'].encode()).hexdigest()[:8])"
     elif command -v openssl &>/dev/null; then
       printf '%s' "$ID_ROOT" | openssl dgst -sha256 | sed 's/.*= //' | cut -c1-8
     fi
     ```
     <!-- markdownlint-disable-next-line MD031 -->
   - `sprint_slug` · `contract_path` · `session_id` — `save-feedback.sh` 가 채운다.
     draft 에 손으로 적지 마라. 단 계약 경로는 2 번처럼 `HARNESS_CONTRACT` 로 넘겨야 채워진다
   - `diagnosis.checklist`: Step 7의 결과
   - `diagnosis.cross_diagnosis_by: qa-evaluator`
   - `diagnosis.cross_diagnosis_notes`: Step 8의 결과
2. `HARNESS_CONTRACT="$CF" bash "$HS/save-feedback.sh" contract .harness/feedback-draft-<slug>.yaml` 실행.
   `$HS` 는 Step 0.5 의 스크립트 폴더 찾기로 같은 Bash 호출 안에서 다시 구한다.
   `HARNESS_CONTRACT` 를 빼면 스크립트가 계약 경로를 추측하거나 필드를 뺀다 — 실측(2026-09-26): 슬러그 계약인데
   `contract_path` 가 빠진 채 저장됐다. `$CF` 는 Step 0.5 에서 선점한 계약 경로다.
   셸 변수는 Bash 호출이 바뀌면 사라진다 — 같은 호출 안에서 `CF=<계약 파일 절대 경로>` 를 다시 적고 부른다.
   빈 값으로 오면 스크립트는 초안 이름의 `<slug>` 로 계약을 찾는다
3. 출력된 저장 경로를 기록한다

### 10. 피드백 검증

1. `bash "$HS/verify-feedback.sh" {Step 9에서 출력된 경로}` 실행 (`$HS` 는 Step 9 와 같이 구한다)
2. PASS → 스킬 완료
3. FAIL → 피드백 YAML 수정 후 Step 9부터 재시도

## Red Flags + Rationalization Table

`references/red-flags.md`를 읽어라. 계약 작성 후 반드시 해당 체크리스트로 자가 검증한다.
