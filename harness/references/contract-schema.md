# Sprint Contract 스키마

> sprint-contract 와 qa-evaluator 가 공유하는 계약 포맷 정의.
> contract-kaizen 이 변경 제안 가능, evaluator-kaizen 이 읽어서 평가 루브릭에 반영.
>
> **최근 갱신: 2026-09-26 (v5.7)** — 계약마다 따로 써 온 측정 버릇을 §측정 관례 한 절로 모았다 — 두 판 풀기 `with_two` · 줄 번호 `line_of` · 넘김 목록은 `경로:줄` 로 재기. 조건 패턴 셋(산출물이 검사인 조건 · 기존 동작 유지 조건 · 페이지 맞추기 계약)을 더했고, 「미커밋 변경 0」 전제는 계약 자신의 status 줄을 빼고 잰다(`dirty_except_status`).
>
> 이전: 2026-09-26 (v5.6) — 조건 아래 들여쓴 줄(측정 명령 · 음성 대조 · 픽스처 · 조건의 둘째 줄)을 따로 잠그는 선택 필드 `measurement_digest` 와 검증 함수 `verify_measurement` 를 더했다. `conditions_digest` 는 그대로다 (§계약 봉인 > 측정 줄 봉인).
>
> 이전: 2026-09-24 (Phase 2 kaizen · v5.5) — 재는 명령의 준비 단계 실측(값만 면제), 알려진 답 대조 패턴, 조건 수는 기능 조건만 센다, 여러 주체가 한 가지에 커밋할 때의 서명 줄, 검사 스크립트는 이 스프린트 몫의 줄로 한정, zsh 배열 첨자, 시각 필드는 `date` 출력으로.
>
> 이전: 2026-09-08 (amend_direction 극성 · v5.3 보강) — 오라클(diff-scope 베이스라인 · 제외 pathspec · 측정 명령)을 바꾸는 amendment 의 direction 을 **측정 집합** 전용 헬퍼 `amend_direction_oracle` 로 계산한다. 기존 `amend_direction` 은 **허용 집합** 전용이며, 측정 집합을 넣으면 극성이 뒤집혀 `relaxing` 이 `narrowing` 으로 적힌다 (실측 howto-kit A-01, 39 → 37 경로). 결측 입력은 조용한 `unknown` 이 아니라 `unknown missing_input=` 으로 드러낸다. 버전 번호는 올리지 않는다 — 다음 번호는 다른 브랜치(`fix/contract-schema-unmeasured-oracle`)가 선점했다.
>
> 이전: 2026-08-13 (Phase 2 kaizen · v5.3) — write-once 를 서술에서 **결정론적 봉인**으로 승급. frontmatter `conditions_digest` / `locked_at` 신설 (조건 체크박스 줄만 정규화 해시 — 체크박스 토글·서술 편집은 통과, 조건 문구 변조·조건 추가는 즉시 `SEAL_BROKEN`), amendment 를 **direction × consent 2 축**으로 분리 (앵커 부재가 방향 판정을 `unknown` 으로 붕괴시키던 구조 제거 · 경로 집합 amendment 의 direction 은 집합 비교로 **계산**), 조건 패턴 3 종 추가 (측정 커버리지 표기 · 인자 매트릭스 · 음성 대조).
>
> 이전: 2026-07-28 (v5.2) — 실행 기반 재검증 잔여 결함 봉합. `CONTRACT_ROOT` 탐색 기준을 `.harness/project.yaml` 에서 **`.harness/` 디렉토리 자체**로 바꿔 조용한 오귀속·미초기화 BLOCKED 를 동시에 제거 (`contract_root_unconfigured: true` 경고 + `/harness init` 안내), active 열거 grep 이 `status: "active"` 도 잡도록 수정 (test-fixtures README 와 패턴 일치).
>
> 이전: 2026-07-28 (v5.1) — v5 회귀 봉합. ladder 3.5 레거시 브릿지 (active 0 개일 때 레거시 plain 우선 → 없으면 레거시 유일 → 채택 + `legacy_contract_used` 경고), `status: done` 전환 주체 명시 (qa-evaluator, APPROVE 직후, `status: active` 명시분만), frontmatter 값 따옴표 규약 (writer 무따옴표 · reader 벗겨서 비교), 셸 이식성 규약 (zsh `nomatch` 때문에 글로빙 대신 `find`), 슬러그 재사용 우선 규칙.
>
> 이전: 2026-07-28 (v5) — 병렬 스프린트 안전성. 접미형 산출물 경로 (`-<slug>`) 정식화, 슬러그 규칙, frontmatter `slug` / `status` / `owner_session` 3 필드, status 해석 규칙 (필드 없으면 레거시 → active 제외), amendment 사이드카 규약, `CONTRACT_ROOT` 단일 해석 규칙 명문화.
>
> 이전: 2026-07-27 (v4) — 허용 섹션 헤더 2 계층 분류 (조건 섹션 / 서술 섹션), Counterpart 조건 패턴 (producer/consumer 분리 필수), Diff-Scope Oracle 표준형 4 요소, 증거 아티팩트 경로 명시 의무 추가. 상세 작성법은 `harness/docs/guides/contract-design-guide.md` 참조.
>
> 이전: 2026-04-24 (v3) — 검증 수단 명시 의무, 스코프 범위 인라인 명시, sibling consistency enumerated 필수, `[미검증]` 마커 표기 규칙 추가.
>
> 이전: 2026-04-11 (v2) — 조건 태그 (Specificity Tag) 서브섹션 신설, aggregation mode 개념 추가.

## 계약 파일 — 산출물 경로 (v5 개정)

> **이 섹션이 경로·슬러그 규약의 SSOT 다.** sprint-contract 스킬, qa-evaluator 에이전트,
> `harness/scripts/*.sh`, 각종 가이드 문서는 여기를 **인용만** 하고 자체 규칙을 재정의하지 않는다.

### CONTRACT_ROOT 해석 — 먼저 만나는 `.harness/` 에서 멈춘다 (v5.2 개정)

`CONTRACT_ROOT` 는 현재 디렉토리부터 위로 올라가며 **처음 만나는 `.harness/` 디렉토리를 가진
조상의 절대경로**다. 판정 기준은 `.harness/project.yaml` 이 아니라 **`.harness/` 디렉토리 자체**다.
세션 도중 cwd 가 바뀌어도 이 값을 기준으로 경로를 해석한다 (v4 추가 — `cwd-contract-path-drift`
재발 방지).

**v5.1 까지는 `project.yaml` 을 기준으로 삼았고, 그것이 조용한 오귀속을 만들었다.** `project.yaml`
이 없는 `.harness/` 는 그냥 지나쳐 상위로 올라갔기 때문에, **자기 계약을 가진 디렉토리를 건너뛰고
남의 계약을 채점**했다. 실측 (2026-07-28): `apps/app_kiosk` 는 자체 `.harness/sprint-contract.md`
(sha256 `e1a45c8bb5744b66…` · "adm_statistic_screen 리팩토링") 를 갖고 있으나 `project.yaml` 이
없어, 조상 `apps/` 의 다른 계약 (`ac9cd299b0cc9711…` · "preset skin 화면 스펙 통합") 이 **경고
없이** 선택됐다. BLOCKED 보다 나쁘다 — 사용자는 남의 계약으로 받은 verdict 를 자기 판정으로 읽는다.

- **`.harness/` 를 가진 디렉토리를 건너뛰고 상위 계약을 채점하지 마라.** 탐색은 첫 `.harness/`
  에서 무조건 멈춘다.
- 멈춘 디렉토리에 `project.yaml` 이 **없으면** 그 디렉토리를 그대로 `CONTRACT_ROOT` 로 쓰되,
  산출물에 **`contract_root_unconfigured: true`** 를 남기고 `/harness init` 실행을 안내한다.
- **`project.yaml` 부재만으로 BLOCKED 하지 마라.** 계약 파일이 실재하면 정상 평가한다 —
  `contract_root_unconfigured` 는 경고이지 실패가 아니며 ladder 판정을 바꾸지 않는다.
  `project.yaml` 에서만 오는 값 (`contract_categories` · `commands` · `anti_patterns`) 을 읽을 수
  없다는 사실을 경고에 함께 적고, 그 값에 의존하는 진단은 실행 불가로 기록한다.
- **복구 안내 문구를 원인에 맞춰라.** 계약 파일이 실재하는데 "Sprint Contract 가 존재하지
  않습니다" 라고 말하지 마라 — 실제 원인은 `/harness init` 미실행 (= `project.yaml` 부재) 이다.
  실측 3 곳 (`flutter_playwright` · `purchase-bot` · `_sandbox/flutter_colorpicker`) 이 계약을
  가진 채 이 오안내로 BLOCKED 됐다.
- 조상 체인에 `.harness/` 가 여러 개 있어도 **가장 깊은 것 하나를 채택하고 그대로 진행한다.**
  **"후보가 2 개 이상이면 BLOCKED" 같은 규칙을 도입하지 마라** — 실측상 정상 중첩 배포본이
  존재한다 (`fit-pal/app`, `fit-pal/server`, `fit-pal-wt/app`, `fit-pal-wt/server` 4 개가 각자
  `.harness/` 를 가지면서 조상에도 있다). 중첩을 에러로 처리하면 이 배포본들이 전부 깨진다.

```bash
# CONTRACT_ROOT 탐색 — 첫 `.harness/` 에서 멈춘다 (zsh · bash 동일)
resolve_contract_root() { # [시작디렉토리] → "<절대경로> configured|unconfigured", 없으면 exit 1
  d=${1:-$PWD}
  while [ -n "$d" ] && [ "$d" != "/" ]; do
    if [ -d "$d/.harness" ]; then
      if [ -f "$d/.harness/project.yaml" ]; then echo "$d configured"
      else echo "$d unconfigured"; fi
      return 0
    fi
    d=$(dirname "$d")
  done
  return 1   # 조상 체인에 .harness/ 가 없다 — 이때만 "harness 미초기화" 다
}
```

### 셸 이식성 규약 — 글로빙 대신 `find` (v5.1)

**이 스키마를 구현하는 문서·스크립트의 셸 스니펫은 zsh 에서도 그대로 돌아야 한다.** 사용자 기본
셸이 zsh 이고, zsh 는 `nomatch` 가 기본이라 **매치가 0 인 글로브는 명령을 실행조차 하지 않고 죽인다.**
bash 는 패턴 문자열을 그대로 넘기므로 같은 코드가 bash 에서만 동작한다.

- 계약·피드백·amendment 파일을 열거할 때 `sprint-contract-*.md` 같은 **글로브를 쓰지 마라.**
  `find <dir> -maxdepth 1 -type f \( -name ... -o -name ... \)` 로 열거한다.
- `for f in a.md b-*.md; do [ -f "$f" ] || continue; ...; done` 형태는 **가드가 무력하다.**
  zsh 는 `b-*.md` 가 없으면 루프 본문에 진입하지 않고 스크립트를 중단한다 — `a.md` 까지 통째로
  누락된다.
- **파일 목록을 문자열에 모아 unquoted 로 넘기지 마라 (v5.2).** zsh 는 `SH_WORD_SPLIT` 이 기본
  off 라 `grep ... $files` 가 목록 전체를 **파일명 하나**로 넘긴다. bash 에서만 동작하고 zsh 에서는
  매치 0 으로 **조용히 미발동**한다 — 죽지도 않으니 발견이 더 늦다. 배열로 모아
  (`arr+=("$f")` → `"${arr[@]}"`) 넘긴다. 공백 포함 파일명도 이때만 안전하다.
- **zsh 배열은 기본 옵션에서 1 부터 센다 (2026-09-24 추가).** `${arr[1]}` 이 첫 원소이고 `${arr[0]}` 은 빈 값이다.
  `KSH_ARRAYS` 옵션을 켜면 0 부터 세고, bash 배열도 0 부터 센다. 두 셸에서 도는 코드는 첨자로 돌지 말고
  `for x in "${arr[@]}"` 로 원소를 돈다. 실측(2026-09-22): 0 부터 센다고 가정한 zsh 측정이 한 칸 밀린 값을 냈다
  ([zsh 매뉴얼 — Array Parameters](https://zsh.sourceforge.io/Doc/Release/Parameters.html#Array-Parameters) ·
  [Bash 매뉴얼 — Arrays](https://www.gnu.org/software/bash/manual/html_node/Arrays.html)).
- **`$변수` 바로 뒤에 `[` 를 붙이지 마라 — `${n}[` 로 감싼다 (2026-09-24 추가).** zsh 는 `$n[...]` 을 배열 첨자로 읽는다.
  `grep -cE "templates/ $n[^0-9]"` 가 `bad math expression: operand expected at '^0-9'` 로 명령째 죽었다. bash 에서는 멀쩡해서
  bash 로만 시험한 측정 명령이 봉인까지 갔다. 정규식 문자 클래스를 변수 뒤에 붙일 때 특히 걸린다.
- **`path` 라는 변수 이름을 쓰지 마라 (2026-09-24 추가).** zsh 는 소문자 `path` 배열을 `PATH` 에 묶어 두어, `path=$(...)` 한 번으로
  명령 검색 경로가 덮인다. 같은 셸에서 `tail: command not found` 가 났다. `fb` · `out_file` 같은 다른 이름을 쓴다.
- **`comm` 앞 정렬은 `LC_ALL=C sort` 로 한다 (v5.7 추가).** `comm` 은 두 입력이 글자 차례로 정렬돼 있다고 보고 한 줄씩 맞댄다.
  `sort -n` 은 숫자 차례라 `9` 뒤에 `10` 을 두는데 글자 차례로는 `10` 이 `9` 앞이다 — `comm` 이 겹치는 줄을 놓친다.
  로캘을 안 정한 `sort` 도 기계마다 차례가 달라진다. 줄 번호를 맞댈 때도 `LC_ALL=C sort` 로 맞추고 `sort -n` 을 쓰지 않는다
  (출처: 2026-09-26 C3a 계약 DG-02 측정).
- 선례: `harness/skills/harness-kaizen/scripts/trigger-check.sh` 의 `current_feedback_files()` /
  `history_feedback_files()` 가 `find` 형태이고, `check_repeated_antipatterns()` 가 배열 형태다.
  새 구현은 그 형태를 따른다.

```bash
# 계약 후보 열거 (plain + 접미형) — 매치 0 이어도 두 셸에서 동일하게 빈 출력 + exit 0
list_contracts() { # list_contracts <CONTRACT_ROOT>
  find -H "$1/.harness" -maxdepth 1 -type f \
    \( -name 'sprint-contract.md' -o -name 'sprint-contract-*.md' \) 2>/dev/null | LC_ALL=C sort
}
```

### 산출물 3 종

| 산출물 | 경로 | 생성 주체 |
| ------ | ------ | ------ |
| 계약 | `{CONTRACT_ROOT}/.harness/sprint-contract-<slug>.md` | sprint-contract |
| QA 산출물 | `{CONTRACT_ROOT}/.harness/sprint-feedback-<slug>.md` | qa-evaluator |
| amendment 사이드카 | `{CONTRACT_ROOT}/.harness/sprint-amendments-<slug>.md` | sprint-contract / qa-evaluator |

3 종은 **같은 슬러그**로 짝지어진다. `sprint-contract-emoji-picker.md` ↔
`sprint-feedback-emoji-picker.md` ↔ `sprint-amendments-emoji-picker.md`.

### plain 모드는 계속 유효하다

슬러그가 없으면 접미 없는 파일명이 **그대로 유효**하다:

```text
{CONTRACT_ROOT}/.harness/sprint-contract.md
{CONTRACT_ROOT}/.harness/sprint-feedback.md
{CONTRACT_ROOT}/.harness/sprint-amendments.md
```

plain 모드를 폐기하거나 마이그레이션을 강제하지 마라. 병렬 세션을 돌리지 않는 프로젝트에서는
plain 이 정상 경로다. 접두형(`<slug>-sprint-contract.md`)은 **쓰지 않는다** — 실측 배포본의
접미형 계약 40 개 · 접미형 피드백 7 개가 고아가 된다.

### 슬러그 규칙

슬러그는 feature 이름에서 도출한다:

1. 소문자화
2. 공백·특수문자를 `-` 로 치환
3. 연속된 `-` 를 하나로 축약
4. 앞뒤 `-` 제거

최종 형식은 다음 정규식을 만족해야 한다 (총 1~48 자):

```text
^[a-z0-9][a-z0-9-]{0,47}$
```

도출 결과가 이 정규식을 만족하지 않으면 (예: 한국어만으로 된 feature 명이라 전부 치환되어 빈
문자열이 되는 경우) **임의로 지어내지 말고 사용자에게 슬러그를 물어라.**

기존 배포본 슬러그와 호환된다: `emoji-picker`, `ws5-stage2-apply`, `s6`, `az4-current-session`.

#### 슬러그 재사용 우선 (v5.1)

**같은 스프린트를 이어서 작업할 때는 새 슬러그를 도출하지 말고 기존 계약의 슬러그를 재사용한다.**
계약 · 피드백 · amendment 3 종은 같은 슬러그로만 짝지어지므로, 이어작업에서 슬러그를 새로
도출하면 이미 존재하는 피드백·사이드카가 고아가 된다 (실측 배포본에 접미형 짝 40 개가 있다).

- 재사용 판정 순서: 대상 계약 파일의 frontmatter `slug` → 파일명 접미 → (둘 다 없으면) plain 모드.
  **도출 규칙은 신규 스프린트에서만 쓴다.**
- **비ASCII feature 명에서 정보를 잃은 슬러그는 자동 채택하지 마라.** 도출 규칙은 `[^a-z0-9]+` 를
  `-` 로 치환하므로 한국어 부분이 통째로 사라진다 — `"emoji picker 개선"` → `emoji-picker` 는
  정규식은 통과하지만 "개선" 이 소실되어 원 스프린트와 구별되지 않는다. 정규식 통과 여부와 무관하게
  **비ASCII 문자가 제거된 경우 사용자에게 슬러그를 확인받는다.**
- 전부 치환되어 빈 문자열이 되는 경우(`"병렬 스프린트 안전성"`)는 위 §슬러그 규칙대로 즉시 질의한다.

## 허용 섹션 헤더 (v4 추가)

계약 파일의 2 단계(`##`) 헤더는 아래 두 계층 중 하나여야 한다. 밖의 헤더는 금지다.

| 계층 | 허용 헤더 | 헤더 매칭 | 조건 체크박스 |
| ------ | ------ | ------ | ------ |
| **조건 섹션 (parsed)** | `project.yaml.contract_categories` 의 각 `id` + `Anti-patterns` + `Reusability` + `Diagnostics` | 정확히 일치 (괄호 부연 금지) | `- [ ] {PREFIX}-{NN}:` 형태로 **여기에만** 존재 |
| **서술 섹션 (non-parsed)** | `배경` · `리서치 소스` · `GAP 분석` · `범위 경계` · `회귀 게이트` | 접두 일치 (뒤에 부연 허용) | 조건 체크박스 **금지** — 일반 불릿만 |

**결정론적 검사 (E3)** — 계약 저장 직후 실행하고 위반 0 건을 확인한 뒤 다음 단계로 넘어간다
(`$CONTRACT` = 방금 저장한 계약의 절대경로):

```bash
CONTRACT="$CONTRACT_ROOT/.harness/sprint-contract-<slug>.md"   # plain 모드면 접미 없이

# (1) 헤더 목록 — 허용 목록 밖 헤더가 있으면 위반
grep -n '^## ' "$CONTRACT"

# (2) 서술 섹션에 조건 체크박스가 섞였는지 — 조건 섹션 밖의 '- [ ]' 는 위반
awk '/^## /{s=$0} /^- \[ \]/{print FILENAME":"FNR": "s" -> "$0}' "$CONTRACT"
```

**허용 헤더 목록은 v5 에서도 늘어나지 않았다.** 스프린트 도중 합의된 조건 변경(amendment)을
기록하려고 계약 본문에 `## 변경 이력` · `## Amendments` · `## Notes` 같은 섹션을 추가하지 마라 —
허용 목록 위반이며 `parser-incompatible-contract-section` 재발이다. amendment 는 **별도 사이드카
파일**에 쓴다 (§Amendment 사이드카 참조).

## 메타데이터 (YAML frontmatter)

```yaml
feature: "{기능명}"
created: "{YYYY-MM-DD HH:mm}"   # 저장하는 순간 date '+%Y-%m-%d %H:%M' 출력을 옮긴다
complexity: "{simple|medium|complex}"
conditions: {총 조건 수}
slug: {slug}                # v5 — 접미형일 때 필수, plain 모드면 생략. 따옴표 없이
status: active              # v5 — active | done | superseded. 따옴표 없이
owner_session: {세션 ID}    # v5 — $CLAUDE_CODE_SESSION_ID. 값이 없으면 필드 자체를 생략. 따옴표 없이
conditions_digest: sha256:{16hex}   # v5.3 — 조건 봉인. 따옴표 없이
measurement_digest: sha256:{16hex}  # v5.6 — 조건 아래 들여쓴 줄 봉인. 따옴표 없이
locked_at: "{YYYY-MM-DD HH:mm}"     # v5.3 — 봉인 시각
```

**시각 필드는 `date` 출력을 옮긴다 — 짐작해 적지 마라 (v5.5).** `created` · `locked_at` 과 개정 파일 · 피드백에
적는 시각이 모두 해당한다. 실측(2026-09-24): 개정 파일 머리에 `20:50` 이라 적었는데 그 파일을 처음 담은 커밋은
`20:41:11` 이라 뒤에 고쳤다 — 검증하면 반증되는 시각이다. 이 형식은 시간대와 초를 버리므로, 시간대가 다른 기록과
비교할 일이 있으면 `date '+%Y-%m-%dT%H:%M:%S%z'` 원본을 서술 절에 함께 남긴다
([GNU date](https://www.gnu.org/software/coreutils/manual/html_node/date-invocation.html)).

### 값 따옴표 규약 (v5.1 — writer / reader 대칭)

`slug` · `status` · `owner_session` 세 필드는 **기계가 문자열 동등 비교**로 소비한다. writer 와
reader 의 따옴표 규약이 어긋나면 비교가 영원히 실패한다 — v5 에서 writer 가 `owner_session: "abc"`
로 쓰는데 reader awk 가 따옴표를 벗기지 않아 `$CLAUDE_CODE_SESSION_ID` 와 **절대 일치하지 않았고**,
ladder 2 단계(세션 소유 계약)가 통째로 죽어 있었다.

- **writer (sprint-contract)**: 세 필드를 **따옴표 없이** 쓴다. `feature` · `created` 같은 자유
  서술 필드는 기존대로 따옴표를 써도 된다 (비교 대상이 아니다).
- **reader (qa-evaluator 등)**: 따옴표가 **있든 없든 벗겨서** 비교한다. 값 앞뒤가 같은 종류의
  따옴표(`"` 또는 `'`)로 감싸인 경우에만 한 쌍을 제거하고, 앞뒤 공백도 제거한다.

```bash
# frontmatter 스칼라 1 개 읽기 — 따옴표와 줄 끝 주석을 벗겨서 돌려준다 (zsh · bash 동일)
# 줄 끝 주석은 빈칸 · 탭 뒤의 # 부터다. abc#def 는 값 그대로다 (YAML 1.2 §6.6)
fm_get() { # fm_get <file> <key>
  awk -v k="$2" -v q="\"'" '
    NR==1 && /^---[[:space:]]*$/ { fm=1; next }
    fm && /^---[[:space:]]*$/    { exit }
    fm && index($0, k ":") == 1 {
      v = substr($0, length(k) + 2)
      sub(/^[[:space:]]+/, "", v)
      c = substr(v, 1, 1); e = index(substr(v, 2), c)
      if (index(q, c) > 0 && e > 0) v = substr(v, 2, e - 1)
      else {
        if (c == "#") v = ""
        else if (match(v, /[ \t]#/)) v = substr(v, 1, RSTART - 1)
        sub(/[[:space:]]+$/, "", v)
      }
      print v; exit
    }' "$1"
}
```

### v5 신규 필드

| 필드 | 값 | 규칙 |
| ------ | ------ | ------ |
| `slug` | 슬러그 규칙을 만족하는 문자열 | 파일명 접미와 **동일**해야 한다. plain 모드면 필드 자체를 생략 |
| `status` | `active` \| `done` \| `superseded` | 작성 시 `active`. `done` 전환 주체·시점은 §`status: done` 전환 주체 참조. `superseded` 는 같은 일을 새 판 계약으로 다시 쓸 때 옛 판에 붙인다 |
| `superseded_by` | 새 판 계약의 슬러그 | `status: superseded` 일 때만 쓰고 그때는 필수다. 따옴표 없이. 가리킨 계약(`sprint-contract-<슬러그>.md`)이 있어야 하고 그 계약이 다시 `superseded` 면 안 된다 — 사슬 금지. 옛 판의 조건 줄 · 측정 줄은 건드리지 않으므로 봉인은 그대로다. 기계 확인은 `bash harness/scripts/check-superseded.sh <.harness 폴더>` (CI 가 레포 `.harness` 에 돈다). 못 읽는 계약 · 새 판은 `UNREADABLE` 줄로 적고 통과로 치지 않는다 — 그때 종료 코드 2 |
| `owner_session` | `$CLAUDE_CODE_SESSION_ID` 값 | 환경변수가 비어 있으면 **필드를 쓰지 마라.** 빈 문자열·`unknown` 같은 placeholder 금지 |

### 계약 봉인 — `conditions_digest` / `locked_at` (v5.3 신규 · E3)

계약은 **write-once** 다. 승인 후에는 조건 문구를 고치지 않는다. v5 는 그 규칙을 amendment
사이드카라는 **대안 경로**로만 표현했고, 위반을 재는 오라클이 없었다. 실측 결과 규칙은 지켜지지
않았다 — 2026-08-11 REJECT: *"계약 write-once 위반 — 생성자가 자신이 만든 산출물을 사후에
허용하려 계약 AR-04 조건 문구를 직접 편집(5→7 경로, 사이드카/사용자 승인 앵커 없음)"*.

**근본원인 3 가지** (셋을 다 막아야 재발이 끊긴다):

| # | 근본원인 | 대응 |
| ------ | ------ | ------ |
| RC1 | write-once 규칙이 **읽기 측 문서에만** 있었다 (qa-evaluator / qa-evaluation-guide). 본문을 편집하는 주체는 **생성자**인데 생성자 문서(SKILL.md · contract-design-guide)에는 0 건이었다 | 쓰기 측 3 표면에 동일 규약 착지 |
| RC2 | 준수 경로(사이드카)의 기대 보상이 위반 경로보다 낮았다 — 앵커가 없다는 이유로 `unknown` 이 되어 아무 효력이 없었다 | §Amendment 사이드카 의 **direction × consent 2 축** 분리 |
| RC3 | 위반을 **탐지할 수 없었다** — 저장 검사 게이트는 헤더와 조건 **개수**만 본다. 문구가 바뀌어도 개수가 같으면 통과한다 | 본 절의 봉인 (E3) |

**정의** — `conditions_digest` 는 계약의 **조건 체크박스 줄만** 파일 순서대로 뽑아 체크 상태를
`- [ ]` 로 정규화한 뒤 sha256 을 취한 값의 앞 16 자리다. 접두 `sha256:` 을 붙여 쓴다.

- **정규화 대상이 조건 줄뿐인 이유**: 평가 진행에 따른 체크박스 토글(`- [ ]` → `- [x]`)과 서술
  섹션 보강은 계약 변조가 아니다. 이 둘로 봉인이 깨지면 게이트가 정상 작업을 막고, **우회된
  게이트는 없는 게이트보다 나쁘다.**
- 조건 **문구 변조**와 **조건 추가·삭제**는 반드시 깨진다. 이것이 봉인의 유일한 목적이다.
- **조건 줄이 가리키는 산문을 고치면 개정 파일에 남긴다** (2026-09-23 추가). 봉인은 조건 줄만
  덮으므로 산문 편집은 `SEAL_OK` 를 유지한다. 그런데 조건이 "위 N 개 경로" · "아래 목록" 처럼
  산문을 가리키면 **그 산문은 사실상 조건의 일부**다. 산문을 고쳐 통과 집합이 달라지면 조건 문구를
  고친 것과 결과가 같다. 그러니 조건이 참조하는 산문을 고칠 때는 `sprint-amendments-<slug>.md` 에
  한 줄 남긴다 — 통과 집합이 안 바뀌면 `amend_direction: unchanged` 로 적으면 된다.
  실측(2026-09-23): 범위를 6 개에서 7 개로 늘리면서 산문 라벨만 고치고 개정에 안 남겼다. 조건 줄
  5 곳에 박힌 "6개" 가 실제와 어긋난 채 통과했다.
- 조건 열거 정규식은 §조건 수 계산과 **같은 것**을 쓴다 (`([A-Z]{2,}|[^ -~]+)-[0-9]{2}`). 새 패턴을
  발명하면 두 게이트가 서로 다른 집합을 세게 된다.
  한국어 번호 몫은 `[^ -~]+`(출력 가능한 ASCII 밖 글자)로 적는다. 한글 범위식은 로캘마다 뜻이 달라 쓰지 않는다 — 우분투 GNU grep 은 C.UTF-8 에서 이 범위식을 오류로 거부해 0 건을 냈다(2026-09-30).

#### 봉인 커밋 — 봉인 시점 원문을 git 에 남긴다 (2026-09-24 추가)

위 두 규칙(산문 편집을 개정에 남기기 · 조용한 재봉인 금지)은 **대조할 원문이 있어야** 성립한다.
봉인 직후 계약 파일만 단독으로 커밋해 그 원문을 git 에 남긴다. 절차는
`harness/skills/sprint-contract/SKILL.md` Step 6.7 이 정의한다.

실측(2026-09-24, 계약 3 건): 봉인 뒤 2~6 분 지나 **구현 파일과 함께** 커밋됐다 (그 커밋에 담긴
파일 20 · 10 · 5 개). git 이 가진 가장 오래된 판이 이미 구현 뒤 상태라 그 사이 무엇이 바뀌었는지
증명할 길이 없었다. 계약 68 여 개 중 12 개는 추적조차 되지 않았다.

- 커밋에 **계약 파일 하나만** 담는다. 구현 파일이 섞이면 "봉인 시점 원문" 이라는 성질이 사라진다.
  새 파일은 `git add` 가 먼저 필요하고(추적 안 된 경로는 `git commit -o` 만으로는 죽는다),
  그래도 `-o` 를 붙여 다른 세션이 스테이징한 것을 삼키지 않는다
- **전용 가지에서 한다.** `main` 이 보호돼 있으면 직접 밀어 넣을 수 없다
- **병합할 때 스쿼시를 쓰지 마라.** 여러 커밋을 하나로 합치면 봉인 커밋이 `main` 기록에서
  사라져, 자기 가지에서는 통과하는데 `main` 에는 대조할 원문이 없어진다
- **옛 계약에 소급으로 만들어 넣지 마라.** 봉인 커밋이 없는 계약은 `SEAL_ABSENT` 와 같은 급으로
  다룬다 — 경고이지 실패가 아니다. 없던 원문을 있는 것처럼 만드는 행위다
- **두 모양 — 프로젝트 안 실제 폴더 · 하네스 저장소 바로가기 (v5.8).** `HARNESS_STORE` 로 init 하면 `.harness` 는 하네스
  저장소의 프로젝트 폴더로 가는 심볼릭 링크이고 봉인 커밋은 그 저장소에 남는다. 그래서 봉인 커밋 · 봉인 대조의 깃 명령은
  **계약 폴더로 들어가(`git -C "$(dirname "$CF")"`) 파일 이름으로** 부른다. 실측(2026-10-09) 두 오류가 근거다 —
  바로가기 안 계약을 절대경로로 주면 `fatal: ... is outside repository`, 프로젝트 저장소에서 `git add .harness/...` 하면
  `fatal: pathspec ... is beyond a symbolic link`. 이 방법은 실제 폴더 모양에서도 같은 결과다. 하네스 저장소에는 전용 가지를
  만들지 않는다. 계약 폴더를 뒤지는 `find` 는 `find -H` 로 쓴다 — 맥의 `find` 는 끝에 `/` 없는 바로가기 폴더를 열지 않는다

```bash
# 봉인 계산·검증 — zsh · bash 동일. 해시 백엔드 4 종은 같은 값을 낸다
sha256_16() {  # stdin → sha256 앞 16 자리
  if   command -v sha256sum >/dev/null 2>&1; then sha256sum
  elif command -v shasum    >/dev/null 2>&1; then shasum -a 256
  elif command -v python3   >/dev/null 2>&1; then python3 -c 'import hashlib,sys; print(hashlib.sha256(sys.stdin.buffer.read()).hexdigest())'
  else openssl dgst -sha256 | sed 's/.*= //'
  fi | cut -c1-16
}

contract_digest() {  # contract_digest <계약파일>
  grep -E '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$1" | sed -E 's/^- \[[ x]\]/- [ ]/' | sha256_16
}

verify_seal() {  # verify_seal <계약파일> → SEAL_OK | SEAL_BROKEN | SEAL_ABSENT
  rec=$(fm_get "$1" conditions_digest); rec=${rec#sha256:}
  if [ -z "$rec" ]; then echo "SEAL_ABSENT $1"; return 0; fi
  act=$(contract_digest "$1")
  if [ "$rec" = "$act" ]; then echo "SEAL_OK $1"
  else echo "SEAL_BROKEN $1 recorded=$rec actual=$act"; fi
}

measurement_digest() {  # measurement_digest <계약파일> — 조건 번호 + 그 아래 들여쓴 줄
  awk '
    /^- \[[ x]\] ([A-Z][A-Z]+|[^ -~]+)-[0-9][0-9]/ { inb=1; match($(0), /([A-Z][A-Z]+|[^ -~]+)-[0-9][0-9]/); print substr($(0), RSTART, RLENGTH); next }
    inb && /^[ \t]+[^ \t]/ { line=$(0); sub(/[ \t]+$/, "", line); print line; next }
    inb && /^[ \t]*$/      { next }
    { inb=0 }
  ' "$1" | sha256_16
}

verify_measurement() {  # verify_measurement <계약파일> → MEASURE_OK | MEASURE_BROKEN | MEASURE_ABSENT
  rec=$(fm_get "$1" measurement_digest); rec=${rec#sha256:}
  if [ -z "$rec" ]; then echo "MEASURE_ABSENT $1"; return 0; fi
  act=$(measurement_digest "$1")
  if [ "$rec" = "$act" ]; then echo "MEASURE_OK $1"
  else echo "MEASURE_BROKEN $1 recorded=$rec actual=$act"; fi
}
```

**하위호환 — 부재는 실패가 아니다.** 두 필드는 **선택 필드**다. `conditions_digest` 가 없으면
`SEAL_ABSENT` 이며 이것은 경고이지 실패가 아니다. ladder 판정·`status` 해석·`conditions` 검사에
전혀 영향을 주지 않는다. 실측 (2026-08-13): 이 레포와 `history/` 의 기존 계약 **109 개 전부**가
`SEAL_ABSENT` 이고 `SEAL_BROKEN` 은 0 건이다 (zsh·bash 동일). **레거시 계약에 봉인을 소급해서
써 넣지 마라** — 그 순간 그 계약의 원문이 무엇이었는지 증명할 수 없는 봉인이 된다.

**`SEAL_BROKEN` 을 만났을 때** — 조용히 다시 봉인하지 마라. 그것은 위반을 지우는 행위다.
사용자에게 `recorded` / `actual` 두 값과 함께 보고하고, 변경 의도가 정당하면 **사이드카
amendment** 로 기록한다 (§Amendment 사이드카).

#### 측정 줄 봉인 — `measurement_digest` (v5.6 · E3)

`conditions_digest` 는 조건 체크박스 줄만 덮는다. 조건 아래 **들여쓴 줄** — 측정 명령 · 음성 대조 · 픽스처 ·
두 줄로 이어 쓴 조건의 둘째 줄 — 을 고쳐도 `SEAL_OK` 다. 그런데 그 줄이 통과 기준이다. 측정을 바꾸면 조건
문구를 바꾼 것과 결과가 같다. 실측(2026-09-26, 이 레포): 봉인 커밋이 있는 계약 74 개 중 4 개가 봉인 뒤 측정
줄을 고쳤고 넷 다 `SEAL_OK` 였다. 그중 하나는 "바뀐 파일 3 개와 정확히 일치" 를 "5 경로" 로 넓혔다.

**정의** — 조건 체크박스 줄마다 **조건 번호 한 줄**을 쓰고, 이어서 그 아래 **들여쓴 줄**을 줄 끝 공백을 지워
모은다. 빈 줄은 건너뛰고, 들여쓰지 않은 줄을 만나면 그 조건의 묶음이 끝난다. 이것을 파일 순서대로 이어
`sha256_16` 을 취한다. 함수는 위 봉인 코드 블록의 `measurement_digest` · `verify_measurement` 다.

- 조건 줄 판정은 `contract_digest` 와 같은 모양(대문자 2 자 이상 · `-` · 숫자 2 자)이다. 조건 문구는
  `conditions_digest` 가 이미 덮으므로 여기서는 번호만 넣는다 — 측정 묶음이 다른 조건 밑으로 옮겨 가면 깨진다
- **측정 줄은 조건 아래 들여써 적는다.** 들여쓰지 않고 조건 바로 뒤에 붙인 줄, 조건 밖 서술 절(`### 공통 정의` 등)은
  이 봉인 밖이다. 그 줄은 §봉인 커밋 대조(평가자 1-e-3)의 산문 차이로만 드러난다
- 체크박스 토글 · `status` 전환 · 서술 절 편집 · 줄 끝 공백은 깨지 않는다. 측정 줄 문구 변경 · 측정 줄 추가 · 삭제 ·
  들여쓴 픽스처 블록 안 변경은 반드시 깬다

**하위호환 — 없으면 경고이지 실패가 아니다.** `measurement_digest` 가 없는 계약은 `MEASURE_ABSENT` 이고 종료 코드는
0 이다. 실측(2026-09-26): 기존 계약 104 개 전부가 `MEASURE_ABSENT` 였고 `SEAL_*` 판정은 하나도 바뀌지 않았다.
**옛 계약에 소급해서 써 넣지 마라** — `conditions_digest` 와 같은 이유다.

**`MEASURE_BROKEN` 을 만났을 때** — `SEAL_BROKEN` 과 같게 다룬다. 조용히 다시 봉인하지 말고 `recorded` / `actual` 을
보고한다. 측정을 바꿔야 하면 계약 본문이 아니라 개정 파일에 쓴다. 측정을 바꾸는 개정은 `amend_direction_oracle`
로 방향을 계산하고, 느슨해지는 쪽이면 `consent: anchored` 가 필요하다 (§Amendment 사이드카).

### status 해석 규칙 (backward-compat 의 핵심)

계약을 "active 인가" 로 세는 모든 로직 — 특히 qa-evaluator 의 계약 선택 — 은 아래를 그대로 따른다:

- **`status: active` 가 명시된 계약만 active 로 센다.**
- `status:` 필드가 **없으면 레거시**로 간주하고 **active 후보에서 제외**한다.
- **frontmatter 자체가 없어도 동일하게 제외**한다. 파싱 실패로 중단하지 마라.
- `status: done` 은 당연히 제외한다.
- `status: superseded` 는 active 후보에서도 레거시에서도 뺀다. 새 판(`superseded_by`)이 평가 대상이다 — 레거시로 세면 superseded 계약 하나만 남았을 때 3.5b 가 그것을 고르고, 레거시 하나와 함께 있으면 레거시를 둘로 세어 BLOCKED 가 된다.

**근거 (실측, 2026-07-27 기준)**: 배포본 fit-pal 계열 `.harness` 에 이미 존재하는 접미형 계약
40 개 중 `status:` 필드를 가진 것은 **0 개**다. 이들을 active 로 세면 후보가 수십 개가 되어 그
프로젝트의 QA 가 영구 BLOCKED 된다. **파일 개수를 세지 말고 `status` 를 읽어라.**

```bash
# active 계약 열거 — frontmatter 없는 레거시는 자연히 빠진다.
# 글로빙 금지 (§셸 이식성 규약): 매치 0 이면 zsh 가 명령을 죽인다.
# 따옴표 유무를 모두 잡는다 (§값 따옴표 규약): writer 는 무따옴표로 쓰지만 손으로 적은
# `status: "active"` 가 실재하며, 그걸 놓치면 active 를 0 개로 세어 없던 BLOCKED 를 만든다.
find -H "$CONTRACT_ROOT/.harness" -maxdepth 1 -type f \
  \( -name 'sprint-contract.md' -o -name 'sprint-contract-*.md' \) \
  -exec grep -lE "^status:[[:space:]]*[\"']?active" {} + 2>/dev/null
# grep 은 매치 0 이면 exit 1 이다 — `set -e` 아래에서 쓸 때는 `|| true` 를 붙여라
# 이 열거는 빠른 스크리닝이다. 값 동등 비교가 필요하면 §값 따옴표 규약의 `fm_get` 을 써라.
# 같은 패턴을 `harness/evals/test-fixtures/README.md` 의 사전 점검이 쓴다 — 두 곳이 어긋나면 안 된다.
```

`status` 를 나중에 `done` 으로 바꾸는 것은 frontmatter 값 수정이므로 허용 섹션 헤더 규칙과 무관하다
(본문에 새 `##` 를 만드는 것이 아니다).

### ladder 3.5 — 레거시 브릿지 (v5.1 · 회귀 봉합)

레거시를 active 후보에서 제외하는 규칙만으로는 **기존 프로젝트 전체가 0-active BLOCKED** 가 된다.
v5 이전에는 평가자가 plain 계약을 조건 없이 읽었으므로 이것은 명백한 회귀다. 따라서 ladder 3 과 4
사이에 브릿지 한 단계를 둔다. **active 후보가 0 개일 때만** 보며, 하위 규칙은 2 개다:

| 하위 규칙 | 조건 | 선택 |
| ------ | ------ | ------ |
| **3.5-a plain 우선** | 레거시 중 plain `sprint-contract.md` 가 **있다** | 그것을 쓴다 (= v5 이전 동작 그대로) |
| **3.5-b 유일 접미형** | plain 이 없고 레거시가 **정확히 1 개** | 그것을 쓴다 |
| 그 외 | plain 없고 레거시 2 개 이상 | 발동하지 않는다 → ladder 4 BLOCKED |

- 어느 하위 규칙으로 선택했든 산출물에 **`legacy_contract_used: true` 경고**를 남긴다.
- active 가 1 개 이상이면 이 단계를 보지 않는다 — ladder 3 이 확정했거나 (2 개 이상이면) ladder 4
  BLOCKED 다. **레거시와 active 를 섞어 판단하지 않는다.**
- **`legacy_contract_used: true` 는 경고이지 실패가 아니다.** verdict 는 정상 산출한다. 다만 그
  계약은 소유 세션을 알 수 없으므로, 병렬 세션 환경이라면 사용자에게 계약 확정
  (`status: active` 부여 또는 `HARNESS_CONTRACT` 고정)을 권고한다.

**왜 plain 을 우선하는가 (실측, 2026-07-28 · `~/Hub/10_Dev` 하위 `.harness` 13 개)**: active 가
1 개인 곳은 이 레포뿐이고 나머지 12 개는 전부 `status` 미보유 레거시다. 그 12 개는 **전부 plain
`sprint-contract.md` 를 갖고 있다.** 반면 접미형 레거시는 `fit-pal/app` 27 개 · `fit-pal/server`
12 개처럼 과거 스프린트가 쌓여 있어, "레거시가 정확히 1 개일 때만" 이라는 규칙만 두면 이 3 개
배포본이 BLOCKED 로 남아 회귀가 남는다. plain 우선은 v5 이전 동작과 정확히 같으므로 회귀가 0 이다
(실측 결과: 13 개 중 1 개 ladder 3 · 12 개 ladder 3.5-a · BLOCKED 0).

```bash
# ladder 2 / 3 / 3.5 / 4 판정 — fm_get · list_contracts 는 위 정의를 쓴다 (zsh · bash 동일)
n_act=0; n_own=0; n_leg=0; pick_act=""; pick_own=""; pick_leg=""; pick_plain=""
while IFS= read -r f; do
  [ -n "$f" ] || continue
  case "$(fm_get "$f" status)" in
    active)
      n_act=$((n_act + 1)); pick_act="$f"
      if [ -n "$CLAUDE_CODE_SESSION_ID" ] &&
         [ "$(fm_get "$f" owner_session)" = "$CLAUDE_CODE_SESSION_ID" ]; then
        n_own=$((n_own + 1)); pick_own="$f"
      fi ;;
    "done"|superseded) ;;
    *)
      n_leg=$((n_leg + 1)); pick_leg="$f"
      [ "$(basename "$f")" = "sprint-contract.md" ] && pick_plain="$f" ;;
  esac
done <<EOF
$(list_contracts "$CONTRACT_ROOT")
EOF

if [ -n "$CLAUDE_CODE_SESSION_ID" ] && [ "$n_own" -eq 1 ]; then
  echo "ladder2 $pick_own"
elif [ "$n_act" -eq 1 ]; then
  echo "ladder3 $pick_act"
elif [ "$n_act" -eq 0 ] && [ -n "$pick_plain" ]; then
  echo "ladder3.5a $pick_plain legacy_contract_used=true"
elif [ "$n_act" -eq 0 ] && [ "$n_leg" -eq 1 ]; then
  echo "ladder3.5b $pick_leg legacy_contract_used=true"
else
  echo "BLOCKED active=$n_act legacy=$n_leg"
fi
```

### `status: done` 전환 주체 (v5.1)

v5 는 "스프린트가 끝나면 `done` 으로 바꾼다" 고만 적어 **주체가 없었다.** 주체를 고정한다:

**전환하지 않으면 active 계약이 단조 증가한다** — 두 번째 스프린트부터 active 가 2 개가 되어
ladder 3(유일 active)이 무너지고 곧바로 BLOCKED 로 떨어진다. 종료 시점을 아는 주체는 판정을 낸
평가자이므로 평가자가 전환한다.

| 시점 | 주체 | 동작 |
| ------ | ------ | ------ |
| verdict = **APPROVE** 직후 | **qa-evaluator** | 평가한 계약의 frontmatter `status` 를 `done` 으로 전환 |
| verdict = **REJECT** | **qa-evaluator** | 전환하지 않는다 — `active` 를 유지한다 (재작업 대상) |
| verdict = **BLOCKED** | 아무도 | 전환하지 않는다 — 애초에 verdict 가 아니다 |
| 같은 슬러그 재작성 시 아카이브 | sprint-contract | `history/` 로 옮긴 **사본**의 `status` 를 `done` 으로 (§sprint-contract Step 6 아카이브) |

- **`status: active` 가 명시된 계약만 전환한다.** ladder 3.5 로 채택한 레거시 계약(= `status`
  필드 없음)에는 **`status` 를 새로 써 넣지 마라.** 레거시는 애초에 active 후보가 아니라 단조 증가를
  일으키지 않으며, `status: done` 을 박으면 다음 호출에서 브릿지 후보가 사라져 **없던 BLOCKED 를
  새로 만든다.**
- **전환은 verdict 산출 이후의 후처리다. 전환 실패는 verdict 를 무효화하지 않는다.** 파일이 읽기
  전용이거나 다른 세션이 이미 바꿨더라도 판정은 그대로 유효하며, 전환 결과
  (`active -> done` / `skipped` / `failed`)만 산출물에 기록한다.
- frontmatter 안의 `status:` 만 바꾼다. 본문에 우연히 등장하는 `status:` 줄은 건드리지 않는다.
- 전환은 frontmatter 값 수정이므로 §허용 섹션 헤더 규칙과 무관하다.

## 필수 섹션

### 1. 카테고리별 조건

```markdown
## {CategoryID}
- [ ] {PREFIX}-{NN}: {PASS/FAIL 이진 판정 가능한 조건문} [specificity-tag]
```

- `CategoryID` 와 `PREFIX` 는 `project.yaml.contract_categories` 에서 가져온다
- 조건문은 능동태, 단일 조건, 측정 가능해야 한다
- "잘 동작한다", "적절히 처리한다" 같은 모호 표현 금지
- 조건 끝에 **구체성 태그** 를 붙여라 — 상세는 아래 §조건 태그 섹션 참조

#### 조건 번호 앞자리 — 한국어 (2026-09-29 개정)

새 계약은 조건 번호 앞자리를 한국어로 쓴다. 사용자 결정(「계약서 작성할 때 줄임말 안 썼으면」)에 따른 것이다.
카테고리 앞자리는 `project.yaml` 의 `prefix` 에서, 자동 포함 · 금지 패턴 번호는 이 문서 §2~§4 에서 가져온다.

| 옛 앞자리 | 새 앞자리 | 쓰는 곳 |
| --- | --- | --- |
| `SK` | `스킬` | 카테고리 `Skill` |
| `SC` | `스크립트` | 카테고리 `Script` |
| `ER` | `오류` | 카테고리 `Error` |
| `AR` | `구조` | 카테고리 `Architecture` |
| `RE` | `재사용` | 자동 포함 `## Reusability` |
| `DG` | `진단` | 자동 포함 `## Diagnostics` |
| `AP` | `금지` | `## Anti-patterns` 번호 · 해당 없음 줄 `금지-00` |

- 옛 계약(영어 번호 `SK-01` · `DG-01`)은 고치지 않고 그대로 읽힌다 — 조건 세기 · 봉인 · 측정 줄 봉인 정규식
  `([A-Z]{2,}|[^ -~]+)-[0-9]{2}` 가 두 형식을 같은 뜻으로 읽는다. 봉인된 계약을 새 번호로 바꿔 쓰면 봉인이 깨진다
- 평가자는 옛 계약의 `DG-01` 을 `진단-01` 과 같은 조건으로 판정한다. 한 계약 안에서 두 형식을 섞지 않는다

#### 조건 태그 (Specificity Tag)

모든 계약 조건은 끝에 구체성 태그를 붙여야 한다. 미명시 시 `[structural]` 로 간주.

| 태그 | 의미 |
| --- | --- |
| `[exact]` | 이름/값/구조 문자 그대로 매칭 |
| `[structural]` | 섹션/필드/파일 존재 확인 (기본값) |
| `[goal]` | 목표 달성 여부만 판정, 수단 무관 |

**예시:**

```markdown
- [ ] UI-01: 라우터에 /settings 경로가 등록된다 [exact]
- [ ] UI-02: 설정 화면에 접근성 라벨이 모든 버튼에 존재한다 [structural]
- [ ] LO-01: 로그인 실패 시 사용자에게 실패 원인이 전달된다 [goal]
```

**Aggregation Mode** — 다수 대상 (파일/모듈/키워드) 조건은 태그에 모드를 함께 명시한다:

| 모드 | 의미 |
| --- | --- |
| `enumerated` | 각 대상을 개별 이름으로 명시해야 PASS |
| `collective` | 포괄 경로/패턴 하나로도 PASS (기본값) |

**예시:**

```markdown
- [ ] 스킬-01: References 에 g1, g2, g3, g4, g5, g5b, g6 7 개 파일이 각각 파일명으로 명시된다 [exact, enumerated]
- [ ] 스킬-02: References 에 docs/react/kit-design/ 경로가 명시된다 [structural, collective]
```

**규칙:**

- 숫자 레벨 태그 (L-one/L-two/L-three) 는 **QA 평가 깊이 전용** — 계약 태그로 재사용 금지
- 상세한 작성법은 `harness/docs/guides/contract-design-guide.md` §조건 구체성 태그 참조

#### 검증 수단 인라인 명시 (v3 추가)

모든 조건은 "어떤 도구 · 명령 · 관찰로 판정할지" 를 인라인 기술한다.
공용 측정 파일 (2026-09-26): 계약 안 도우미 블록은 `harness/scripts/extract-helpers.py` 로 떼고(`--sealed` 면 계약을 처음 담은 커밋의 판), 규약 함수 · 판 풀기 · 절 자르기는 `harness/scripts/measure-common.sh` 를 `.` 로 읽어 쓴다 — 계약마다 스크래치 스크립트로 다시 만들지 않는다.

**형식:**

```markdown
- [ ] {PREFIX}-{NN}: {조건} (측정: {명령/도구/관찰}) [specificity-tag]
```

**예시:**

```markdown
- [ ] AR-03: docs/flutter/ 총 줄 수 >= 1500 (측정: `wc -l docs/flutter/*.md | tail -1`) [exact]
- [ ] UI-05: 모달 overlay 가 표시된다 (측정: MCP Figma read-back 또는 Playwright snapshot) [goal]
```

**MCP / 외부 도구 fallback 3 단계 (v3 추가):**

외부 도구 의존 조건은 다음 3 단계를 인라인 기술한다:

```markdown
- [ ] LG-02: 모달 close 버튼 클릭 시 overlay 가 dismiss 된다
      (측정: 1차 MCP Figma read-back · 2차 fallback: MutationObserver 로 CSS display
      상태 확인 스크린샷 · 3차 불가능 시 `[미검증]` 마커 허용) [goal]
```

#### `[미검증]` 마커 (v3 추가)

평가 시점에 검증 도구가 모두 불가능하면 평가자는 해당 조건에 `[미검증]` 마커를
붙이고 근거 블록에 사유를 기록한다.

**수용 임계:**

- 계약 전체에서 `[미검증]` 마커 **1 건까지만** PASS 처리 가능
- **2 건 이상 누적 시 자동 REJECT** (qa-evaluation-guide 의 동일 정책과 맞물림)
- 계약 작성 단계에서 `[미검증]` 허용 건수 예상치가 2 건 이상이면 조건 재설계

#### Sibling Consistency enumerated (v3 추가)

플러그인 내 여러 스킬에 공통 원칙을 요구하는 조건은 반드시 `[exact, enumerated]`
또는 `[structural, enumerated]` 를 사용한다. 대상 스킬 개수를 숫자로 명시하고
이름 전부 열거.

```markdown
- [ ] SK-03: domain event + outbox 원칙이 rust-init, rust-feature, rust-service,
      rust-api 4 개 스킬 Gotchas 에 모두 존재한다 [exact, enumerated]
```

#### Counterpart 조건 (v4 추가)

계약 · 직렬화 포맷 · 공유 모델 · 공개 시그니처 · DB 스키마를 변경하는 스프린트는
**producer 면과 consumer 면을 각각 별도 조건**으로 담아야 한다. 한 조건에 양면을 묶는 것은
복합 조건이므로 금지다. 각 조건은 해당 면의 파일 경로를 `[exact, enumerated]` 로 열거한다
(`collective` 금지). consumer 가 없으면 "소비자 없음" 을 근거와 함께 조건에 명시한다.

```markdown
- [ ] AR-04: 응답 필드 rename 이 producer 면 파일 `server/src/handler/schedule.rs` 에
      반영된다 [exact, enumerated] (측정: 신규 필드명 존재 · 구 필드명 0 건)
- [ ] AR-05: 같은 rename 이 consumer 면 파일 `app/lib/data/model/schedule_model.dart`,
      `app/lib/data/model/schedule_model.g.dart` 2 개에 반영된다 [exact, enumerated]
      (측정: 신규 필드명 존재 · 구 필드명 0 건)
```

소비면의 **내부 구현**은 조건화하지 않는다 (과잉 계약). 한 스프린트에서 양면을 다 못 바꾸면
남는 쪽은 `[미검증]` 이 아니라 **명시적 미완 조건**으로 남긴다 — `[미검증]` 은 검증 도구 부재
전용 마커다.

#### Diff-Scope Oracle 표준형 (v4 추가)

"변경 범위" 를 조건으로 쓸 때 `git diff` 자유 서술을 금지한다. 아래 5 요소를 모두 채운다:
**(1) 상태 전제** (`Given: 이 스프린트의 커밋이 끝난 뒤` · `Given: 커밋 직전 working tree` · `Given: 스테이징 완료 후` 중 하나 — 평가 시점에 다시 잴 수 있는 것) ·
**(2) 경로 한정 pathspec** · **(3) 생성물 제외 pathspec** · **(4) 기대 집합**("정확히 일치" 인지
"포함" 인지) · **(5) 상한 ref** (아래 §커밋 구간 상한). 상한 ref 는 커밋 구간을 재는 조건에만 요구한다 — 커밋 전 두 상태(`git diff HEAD` · `--cached`)에는 상한이 없다.

```markdown
- [ ] AR-01: 변경이 변환 헬퍼 2 개 파일로 한정된다 [exact, enumerated]
      (Given: 이 스프린트의 커밋이 끝난 뒤 ·
       측정: `U=$(sprint_head <slug>) || exit 2; git diff --name-only <base>..$U -- app/lib ':(exclude)*.g.dart'` 결과가
       `app/lib/data/mapper/schedule_mapper.dart`,
       `app/lib/data/mapper/group_mapper.dart` 2 행과 정확히 일치)
```

계약 작성 시점에 그 명령을 1 회 실행하고 현재 출력(baseline)을 서술 섹션에 남긴다.

**상태 전제는 평가 시점에 다시 잴 수 있는 것으로 고른다 (v5.5).** `Given: 커밋 직전 working tree` 의
`git diff HEAD` 와 `Given: 스테이징 완료 후` 의 `--cached` 는 커밋하고 나면 빈 출력이다. `git status --porcelain`
줄 수도 같다. QA 는 대개 커밋 뒤에 돌므로 평가 시점에 재는 범위 조건은 커밋 구간 `<base>..<상한>` 으로 쓴다.
실측(2026-08-13): 커밋 뒤 평가에서 `git status --porcelain` 이 늘 0 줄이라 조건을 다시 잴 수 없었다.

##### `.harness/` 범위 조건 — 산출물 슬러그를 열거하지 마라 (2026-09-23 추가)

변경 범위 조건이 `.harness/` 를 재야 할 때, 이번 스프린트의 산출물 파일명을 화이트리스트로
열거하는 형태를 쓰지 마라. **여러 스프린트를 한 브랜치에 쌓으면 앞 스프린트의 status 전환이 항상
뒤 스프린트 구간에 들어온다.** 앞 스프린트가 APPROVE 되면 평가자가 그 계약의 `status` 를
`done` 으로 바꾸고, 그 한 줄이 뒤 스프린트의 화이트리스트에 없어 조건이 FAIL 한다.

실측(2026-09-23): 그 때문에 개정 1 건과 사용자 승인이 강제됐고, 다음 회차에서 같은 함정이
또 나올 구조였다. 재려던 것은 "과거 기록을 고치지 않았다" 인데 status 전환은 기록을 고치는 것이
아니라 기록이 스스로 완료를 표시하는 것이다.

**권장 형태** — status 전환과 조건 변조를 구별하는 검사를 쓴다.
`sprint-contract*.md 에 verify_seal 을 돌려 SEAL_BROKEN 이 0 개` 인지 본다.

```bash
# .harness/ 의 계약 파일만 골라 봉인 상태를 센다. 피드백·개정·project.yaml·handoff/ 는 계약이 아니다
# -maxdepth 를 걸지 않는다 — history/ 로 옮긴 계약이 조용히 검사에서 빠진다 (실측 1 건)
# 네 함수 가운데 하나라도 없는 셸에서 세면 모든 계약이 SEAL_ABSENT(fm_get 없음)나 SEAL_BROKEN(contract_digest · sha256_16 없음)으로 잘못 나온다 — 정의부터 확인하고 없으면 멈춘다
type verify_seal fm_get contract_digest sha256_16 >/dev/null 2>&1 || { echo "STOP verify_seal · fm_get · contract_digest · sha256_16 정의 없음 — §계약 봉인 · §값 따옴표 규약 블록을 먼저 읽는다" >&2; exit 2; }
find -H .harness -type f -name 'sprint-contract*.md' -print0 \
| while IFS= read -r -d '' f; do verify_seal "$f"; done \
| awk '{print $1}' | sort | uniq -c
```

- 판정은 **`SEAL_BROKEN` 이 0 개**다. `SEAL_OK` 와 `SEAL_ABSENT` 는 **둘 다 통과**다 —
  봉인 없는 레거시 계약이 실재하고 그것은 경고이지 실패가 아니다 (§계약 봉인)
- `status:` 토글과 새 산출물 추가는 위반이 아니다
- 블록 머리의 `type` 줄을 빼지 마라. 실측(2026-09-25): `fm_get` 만 빠진 셸에서 계약 79 개가 전부 `SEAL_ABSENT` 로 나왔고 종료 코드는 0 이었다
- 실측(2026-09-23): 계약 67 개에 돌려 `SEAL_OK` 56 · `SEAL_ABSENT` 11 · `SEAL_BROKEN` 0

**「미커밋 변경 0」 전제는 계약 자신의 status 줄을 빼고 잰다 (v5.7 추가).** 판정과 함께 QA 가 바꾸는 계약 자신의
`status:` 줄이 그 전제에 들어가면, 1 회차 QA 뒤로는 전제가 늘 깨진다. 실측(2026-09-26, C3a 계약 DG-05): 「미커밋 변경 0건」
전제가 2 회차부터 매번 깨졌다. 아래 `dirty_except_status` 가 그 수를 낸다 — 계약 밖 미커밋 · 추적 안 된 경로 수에,
계약 파일의 미커밋 차이 가운데 첫 앞머리 블록의 `status:` 줄이 아닌 더한 줄 · 지운 줄 수를 더한다 — 본문에 있는
`status:` 줄의 변경은 센다(앞머리 밖 줄까지 빼던 첫 판은 본문 변경을 0 으로 읽었다). 저장소 뿌리에서 부른다.
계약 파일이 없으면 표준 출력 없이 종료 코드 2 로 멈춘다 — 빈 값을 0 으로 읽지 않게 한다.

```bash
# 계약 자신의 status 줄만 뺀 미커밋 변경 수 — zsh · bash 동일
dirty_except_status() {  # dirty_except_status <계약파일>
  [ -f "${1}" ] || { echo "STOP 계약 파일 없음: ${1}" >&2; return 2; }
  _outside=$(git status --porcelain --untracked-files=all -- . ":(exclude)${1}" | grep -c .)
  _fm_end='NR == 1 && /^---[[:space:]]*$/ { f = 1; next } f && /^---[[:space:]]*$/ { print NR; exit }'
  _rel=$(git ls-files --full-name -- "${1}")
  _fm_old=0; [ -n "$_rel" ] && _fm_old=$(git show "HEAD:$_rel" 2>/dev/null | awk "$_fm_end")
  _fm_new=$(awk "$_fm_end" "${1}")
  # -U0 조각 머리 `@@ -옛줄,수 +새줄,수 @@` 로 줄 번호를 따라가 앞머리 안의 status 줄만 뺀다
  _inside=$(git diff -U0 --no-color HEAD -- "${1}" \
    | awk -v fo="${_fm_old:-0}" -v fn="${_fm_new:-0}" '
        /^@@/ { split($(2), old_hd, ","); old_no = -old_hd[1]; split($(3), new_hd, ","); new_no = new_hd[1] + 0; body = 1; next }
        body && /^-/  { if (!(old_no <= fo && /^-status:/)) cnt++; old_no++; next }
        body && /^\+/ { if (!(new_no <= fn && /^\+status:/)) cnt++; new_no++; next }
        END { print cnt + 0 }')
  echo $((_outside + _inside))
}
```

레포의 다른 부분(`harness/evals/` · `docs/kaizen/` 등)을 재는 조건은 경로 패턴을 그대로 쓰면
된다 — 그쪽은 스프린트 산출물이 자라지 않는다.

##### 커밋 구간 상한 — `HEAD` 를 쓰지 마라 (v5.4 추가)

`<base>..HEAD` 로 쓰면 상한이 **평가 시점마다 움직인다.** 봉인 이후 무관한 작업이 브랜치에
들어오는 순간 그 파일이 화이트리스트 위반으로 잡히고, 스프린트는 자기가 만들지도 않은 변경
때문에 FAIL 한다. 상한은 **이 스프린트가 소유한 ref** 여야 한다.

실측 (`mcp-dynamic-pull-collision`, 같은 결함 2 회): SC-02 가 `1752e9a..HEAD` 로 서버 `lib/`
화이트리스트를 재는데, 봉인 뒤 병합된 별개 버그 수정(0.14.1)이 화이트리스트 밖 파일을 고쳐
SC-02 가 새로 FAIL 이 됐다. 스프린트 머지 커밋까지로 좁히자 4 경로 전부가 원 화이트리스트
안에 들어왔다 — 조건도 구현도 옳았고 상한만 틀렸다.

- 계약에 **상한을 해석하는 명령**을 적는다. 작성 시점에는 머지 커밋 해시를 모르므로 해시를
  박지 말고, 슬러그로 해석되는 형태를 쓴다.
- 프로젝트의 브랜치·머지 메시지 관례에 의존하므로 **관례가 다르면 그 프로젝트의 형태로 적는다.**
  아래는 `sprint/<slug>` 브랜치 + `Merge sprint/<slug>: …` 머지 메시지 관례일 때의 형태다.
- 해석이 실패하면(`UNRESOLVED`) 조용히 `HEAD` 로 떨어지지 마라 — 평가자가 사용자에게 묻는다.
- 측정에서는 상한을 먼저 변수로 받고 `|| exit 2` 로 멈춘다(아래 SC-02 예시와 위 AR-01 예시의 첫 명령).
  상한 해석을 `<base>..` 뒤에 바로 이어 쓰면 해석이 실패해도 빈 값이 들어가 `<base>..` 가 되고, git 은 그것을 `<base>..HEAD` 로 읽는다.

```bash
# 스프린트 상한 해석 — 머지됐으면 머지 커밋, 아직이면 브랜치 tip (zsh · bash 동일)
sprint_head() {  # sprint_head <slug>
  m=$(git log --merges --format=%H --grep="Merge sprint/$1" -1)
  [ -n "$m" ] && { echo "$m"; return 0; }
  git rev-parse --verify -q "sprint/$1" && return 0
  echo "UNRESOLVED sprint/$1" >&2; return 1
}
```

```markdown
- [ ] SC-02: 서버 `lib/` 변경이 화이트리스트 5 경로에 포함된다 [exact, enumerated]
      (Given: 이 스프린트의 커밋이 끝난 뒤 ·
       측정: `U=$(sprint_head <slug>) || exit 2; git diff --name-only <base>..$U -- packages/server/lib
       ':(exclude)*.g.dart'` 의 각 줄이 아래 5 경로 중 하나)
```

##### 여러 주체가 한 가지에 커밋할 때 — 서명 줄로 내 커밋을 가린다 (2026-09-24 추가)

`<base>..<상한>` 구간에는 이 스프린트 말고도 오케스트레이터 · 다른 스프린트 · 다른 Phase 의 커밋이 들어올 수 있다.
실측(2026-08-13): 한 Phase 계약의 범위 조건이 세 번 깨졌고, 그중 두 번은 오케스트레이터가 감사 기록 커밋을 그 구간에 넣어서였다.
계약이 둘 중 하나를 고른다.

- **선택지 A — 누적 차이.** 한 주체만 커밋하는 가지의 기본값이다. `git diff --name-only <base>..<상한> -- .
  ':(exclude).harness'` 로 구현 경로를 재고, `.harness/` 는 위 §`.harness/` 범위 조건 으로 잰다. 구간의 변경이 전부
  어느 한쪽에 걸리므로 빠지는 커밋이 없다. 다른 주체가 같은 구간에 커밋하면 그 파일까지 이 계약이 떠안지만,
  그때는 소리 나게 실패한다
- **선택지 B — 서명 줄.** 여러 주체가 같은 가지에 동시에 커밋하면 A 는 늘 남의 파일을 잡는다. 이 스프린트의 모든
  커밋 메시지 끝 문단에 서명 줄 `<키>: <slug>` 한 줄을 달고, 그 줄로 내 커밋의 파일을 모은다(`mine`).
  서명 줄을 빠뜨린 커밋은 **조용히 빠진다.** 그래서 반대 방향 확인을 함께 건다 — 선언한 구현 경로를 건드린 구간 안
  커밋은 전부 서명 줄을 달아야 한다(`unsigned_on` 출력 0 줄). 그래도 남는 사각은 서명 줄 없이 선언 밖 경로를 고친
  내 커밋이다. 이것은 커밋 규칙으로 막는다 — `git add <경로> && git commit -o <경로>` 로 내 경로만 싣는다

`mine` · `unsigned_on` 은 메시지 어느 문단이든 서명 줄과 글자가 똑같은 줄을 찾는다 — 끝 문단인지는 보지 않는다.
서명 줄을 끝 문단에 두는 관례는 그대로 둔다 — 도우미가 자리를 보지 않을 뿐이다. 도우미는 줄 전체가 서명 줄과 같아야 잡으므로,
다른 주체가 본문 문장 안에 슬러그를 인용한 커밋은 잡히지 않는다 (실측 2026-09-24 스크래치 저장소: 본문 인용 커밋이 슬러그를
아무 데서나 찾는 옛 꼴에는 잡히고 서명 줄 꼴에는 안 잡혔다). 상한은 `sprint/<slug>` 가지가 없으면 개정 파일의 `end_sha:` 줄 마지막 값으로 읽는다 — 해석이 안 되면
`HEAD` 로 떨어지지 말고 멈춘다.

```bash
# 서명 줄로 이 스프린트 커밋의 파일을 모은다 · 선언 경로를 건드렸는데 서명이 없는 커밋을 찾는다 (zsh · bash 동일)
mine() {  # mine <base> <상한> <서명 줄>
  git log --format= --name-only "${1}..${2}" --grep="^${3}\$" | grep . | LC_ALL=C sort -u
}
unsigned_on() {  # unsigned_on <base> <상한> <서명 줄> <경로>... — 출력 0 줄이어야 한다
  _b=${1}; _u=${2}; _s=${3}; shift 3
  git log --format=%H "${_b}..${_u}" -- "$@" | while read -r _c; do
    git log -1 --format=%B "$_c" | grep -qxF "$_s" || echo "$_c"
  done
}
```

- **서명으로 커밋을 가르는 측정은 한 계약 안에서 모두 같은 정의를 쓴다 (v5.7 추가).** 기본은 위 `unsigned_on` 이다 —
  서명 줄과 글자가 똑같은 줄이 없는 커밋을 서명 없는 커밋으로 센다. 다른 Phase 서명이 달린 커밋을 빼고 싶으면 그 규칙을
  조건 하나에만 두지 말고 서명을 보는 측정 전부에 같이 건다. 실측(2026-09-24, Phase 4 계약): AR-05 는 다른 Phase 서명이 달린
  커밋도 서명 없는 커밋으로 셌고 ER-05 는 뺐다 — 같은 구간을 두 조건이 다르게 읽었다.

#### 범위 목록 블록 (2026-09-26 추가)

계약이 고칠 경로를 적어 두면 커밋 직전 훅(`harness/scripts/commit-guard.sh` pre)이 그 밖 경로를 싣는 커밋을 막는다.
`## 범위 경계` 절 안에 첫 줄이 `# sprint-scope` 인 `text` 코드 블록을 두고, 둘째 줄부터 한 줄에 경로 하나를 적는다.

```text
# sprint-scope
harness/scripts/commit-guard.sh
harness/evals/hooks/
docs/*.md
```

- 경로는 저장소 맨 위 폴더 기준이다(`git diff --name-only` 가 내는 모양). 끝이 `/` 면 그 폴더 아래 전부, `*` · `?` 가 들면 글롭 패턴(`*` 는 `/` 도 넘는다), 그 밖은 파일 하나 또는 그 이름의 폴더 아래 전부다
- 계약 폴더의 `.harness/` 아래는 블록에 적지 않아도 늘 허용한다 — 계약 · 개정 · 피드백 파일이 거기 쌓인다
- 훅은 커밋 폴더에서 위로 처음 만나는 `.harness/` 의 계약 가운데 frontmatter 가 `status: active` 이고 `owner_session` 이 훅 입력의 `session_id`(없으면 환경 변수 `CLAUDE_CODE_SESSION_ID`)와 같은 것만 본다. 여럿이면 블록을 합친다
- 커밋이 싣는 경로는 이름 바꾸기를 풀어 옛 경로와 새 경로를 따로 대조한다. 범위 밖으로 옮긴 파일이 옛 경로 뒤에 숨지 않게 하려는 것이다
- 조용히 통과하는 경우: 세션을 모름 · 해당 계약 없음 · 블록 없음 또는 경로 0 줄 · 계약을 못 읽음 · 블록이 `## 범위 경계` 절 밖. 판단이 안 서는 입력으로 정상 커밋을 막지 않는다
- 범위 밖 파일을 꼭 커밋해야 하면 블록을 넓히는 개정을 개정 파일에 적고 사용자 동의를 받는다. 동의를 받은 그 커밋에만 `HARNESS_COMMIT_GUARD=off` 를 git commit 앞에 붙인다
- 범위 조건(§Diff-Scope Oracle 표준형)의 기대 집합은 이 블록을 읽어 쓴다. 같은 목록을 조건에 다시 적지 않는다 (§측정 커버리지 표기 「목록을 두 번 적지 마라」)

#### 미실측 오라클 봉인 금지 (v5.4 추가)

수치·열거 오라클은 **봉인 전에 최소 1 회 실측한 값**이어야 한다. 아직 재보지 않았으면 그 조건에
`[미실측]` 을 붙이고, 실측으로 값을 확정하기 전에는 `conditions_digest` 를 계산하지 않는다.
`[미실측]` 은 봉인 시점에 계약에 남아 있으면 안 되는 임시 표기다 — 평가 시점의 도구 부재를
기록하는 `[미검증]` 과 다르다.

실측 배경 (2026-09-07 `mcp-dynamic-pull-collision`): RS-01 이 BEFORE 오라클로
«`summary.totalTools` 가 `0`» 을 잠갔는데 그 값은 작성 시점에 측정된 적이 없었다. 결함이 실제로
내는 값은 `37` 이었고 (`0` 은 VM 연결 **전**의 값이라 결함과 무관했다), 결함의 진짜 서명은 전혀
다른 관측 — `tools/list` 에서 서버 정적 도구가 앱 스텁으로 조용히 교체되는 것 — 이었다. 결함이
실재하는데도 조건이 구조적으로 PASS 할 수 없는 상태였다.

**이 실패는 개정으로만 빠져나갈 수 있고, 그 개정은 direction 계산상 반드시 `relaxing` 이 된다**
— 원 조건의 PASS 집합이 공집합이므로 무엇을 넣어도 집합이 늘어난다. 즉 미실측 수치 하나가
사용자 승인을 강제하는 amendment 를 만들어 낸다. 개정 오라클이 원 오라클보다 날카로워도
`narrowing` 으로 자기신고할 수 없다 (§Amendment 사이드카 축 1).

- **적용 대상**: 값을 고정하는 조건 (`== 0` · `>= 1500` · `정확히 N 행`) 과 열거 집합.
- **면제**: 이 스프린트가 **만들어 낼** 값 (신규 필드명 · 새 파일 경로 · 수정 후 기대 출력) 은
  실측 대상이 아니다. 존재하지 않는 것을 미리 잴 수는 없다. 구별 기준은 **"이 값이 구현 전에도
  관측 가능한가"** 이며, BEFORE · baseline · 회귀 오라클은 전부 관측 가능하므로 면제되지 않는다.
- **면제는 기대값에만 걸린다 (v5.5).** 그 값을 재는 명령의 **준비 단계**는 면제가 아니다 — 명령이 읽을 경로가
  지금 있는가, 부르는 도구가 이 기계에서 어디로 잡히는가(`command -v <도구>` 의 출력과 종료 코드 — 못 찾으면 출력이
  없고 종료 코드가 0 보다 크다), `PATH` · 환경변수를 바꿔 도구를 숨기는 전제가 이 기계에서 성립하는가, 임시 사본 ·
  빈 입력을 만드는 절차가 도는가. 이것들은 봉인 전에 한 번 돌려 출력과 종료 코드를 서술 절에 남긴다.
  `command -v` 는 셸 내장 · 함수도 보고하므로, 외부 도구를 숨기는 전제라면 출력이 경로인지까지 본다
  ([POSIX `command`](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/command.html)).
  실측(2026-09-22): 계약이 `PATH=/usr/bin:/bin` 으로 `jq` 를 숨긴다고 전제했는데 이 기계의 `jq` 는 `/usr/bin/jq` 라
  숨겨지지 않았고, 평가자가 명령을 그대로 돌리자 기준과 다른 출력이 나와 REJECT 됐다. 같은 날 다른 조건의 `find`
  명령은 범위 밖 파일 세 개를 더 잡았다. 둘 다 봉인 전에 한 번 돌렸으면 드러났다
- **측정 도구는 판과 설치 명령을 준비 단계에 적는다 (v5.7 추가).** `PATH` 에 없는 도구를 세션 임시 폴더에 깔아 쓰면
  평가자가 같은 판을 다시 만들 길이 없다. 서술 절 준비 단계에 설치 명령(예: `npm install --no-save markdownlint-cli2@0.23.2`)과
  판 확인 출력(`--help` 첫 줄)을 적거나, 도구를 오래 남는 자리에 둔다. 실측(2026-09-26, F2 계약 DG-02): 세션 스크래치에 깐
  markdownlint-cli2 에 기댄 측정이 판도 설치 명령도 남기지 않았다
- 잴 방법 자체가 없는 값이면 그 조건을 만들지 마라 (§증거 아티팩트 경로와 같은 논리).

#### 증거 아티팩트 경로 (v4 추가)

조건이 참조하는 증거가 코드 · 파일 · 명령 출력이 아니라 **기록물**(승인 로그, 합의 기록, 실측
수치)이면, 그 기록물이 평가 시점에 존재할 **경로**를 조건에 적는다. 경로를 적을 수 없으면 그
조건을 만들지 않는다.

```markdown
- [ ] UI-06: 채택 시안 ID 와 승인 일시가 `.harness/design-approval.md` 에 기록되어 있다
      [structural] (측정: 파일 존재 + 시안 ID 1 건 이상)
```

#### 측정 커버리지 표기 (v5.3 추가 · E2 검출기)

`enumerated` 조건은 **산문이 요구한 대상 집합**과 **측정이 실제로 훑는 대상 집합**이 같아야 한다.
실측 improvement: *"[AR-04] 계약-측정-불일치 — 조건 프로즈(화이트리스트 12항목)와 측정 필드(5개
무관 디렉토리 grep)의 커버리지 갭"*.

**표기 규약** — 두 집합을 **같은 표기**로 적어 기계가 대조할 수 있게 한다:

- 대상은 **백틱으로 감싼 공백 없는 토큰**으로 적는다 (`app/lib/foo.dart`, `RE-01`, `--cached`).
  백틱 안에 공백이 있으면 명령으로 간주해 대상 집합에서 제외한다 — `` `wc -l` `` 은 대상이 아니다.
- 산문 측 = 조건에서 `측정` 이라는 낱말이 처음 나오기 **전**의 토큰. 측정 측 = 그 **뒤**의 토큰.
- 상위 패턴 하나로 여러 대상을 덮을 때는 **작성 시점에 그 명령을 1 회 실행해 확장 결과를 측정 절에
  백틱으로 열거**한다 (Diff-Scope 표준형의 baseline 규칙과 같은 방식). 실행하지 않은 커버리지
  주장은 추측이다.
- **경로 화이트리스트는 예외 — 목록을 두 번 적지 마라.** 같은 경로 집합을 산문과 측정 명령
  양쪽에서 관리하면 한쪽만 고쳐지는 순간 계약이 자기모순에 빠진다 (실측 AR-04 의 배경 구조).
  화이트리스트형 조건은 **산문에 개수만** 적고(`정확히 N 경로로 한정된다`) **열거는 §Diff-Scope
  Oracle 표준형의 "기대 집합" 한 곳에서만** 한다. 이렇게 쓰면 산문 측 대상 토큰이 0 개라 위
  검출기도 자연히 통과한다.

```bash
# 커버리지 검출기 — zsh · bash 동일. 경로형 토큰이 2 개 이상인 enumerated 조건만 본다
awk -v MODE=path -v MIN=2 '
function collect(s, arr,   n, i, parts, t, c) {
  c = 0; n = split(s, parts, "`")
  for (i = 2; i <= n; i += 2) {
    t = parts[i]
    if (t == "" || t ~ /[ \t]/) continue
    if (MODE == "path" && t !~ /\// && t !~ /\.[A-Za-z0-9]+$/) continue
    arr[t] = 1; c++
  }
  return c
}
function flush(   i, p, m, pos, miss, np) {
  if (id == "") return
  if (buf ~ /enumerated/) {
    delete P; delete M
    pos = index(buf, "측정")
    if (pos > 0) { p = substr(buf, 1, pos - 1); m = substr(buf, pos) } else { p = buf; m = "" }
    np = collect(p, P); collect(m, M)
    if (np >= MIN) {
      miss = ""
      for (i in P) if (!(i in M)) miss = miss " " i
      if (miss != "") printf "UNCOVERED %s %s:%s\n", FILENAME, id, miss
    }
  }
  id = ""; buf = ""
}
match($0, /^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}/) {
  flush(); id = substr($0, RSTART + 6, RLENGTH - 6); buf = $0; next
}
/^## /  { flush(); next }
/^- \[/ { flush(); next }
{ if (id != "") buf = buf " " $0 }
END { flush() }
' "$CF"
```

**이것은 blocking 게이트가 아니라 검출기다.** 실측 오탐률 때문이다 (2026-08-13 · 계약 109 개 ·
`enumerated` 조건 114 개): 백틱 토큰 전부를 대상으로 보는 나이브 형태는 **76 건**을 잡아 사실상
전건 경보였고, 경로형 토큰 2 개 이상으로 좁혀도 **29 건**이 남았다. 표본을 확인하면 상당수가
"상위 명령이 실제로 덮는" 정당 케이스다. 따라서 `UNCOVERED` 1 건마다 **(a) 조건을 고치거나
(b) 서술 절에 해소 기록 한 줄을 남긴다.** 자동으로 FAIL 시키지 않는다.

#### 인자 매트릭스 (Factor Matrix · v5.3 추가)

축이 **2 개 이상**이고 그 곱이 조건의 의미를 결정할 때만 쓴다. 축 하나짜리 조건에 강요하면
과잉 절차다.

실측 REJECT 두 건이 같은 뿌리다 — *"3 visibility x 6 relation = 18 케이스 중 15케이스(5 relation)만
재현. GroupMemberAndFollower 관계가 전체 누락"* · *"16종 매핑 단위 테스트 커버리지 부족 (2종만 검증)"*.

**규약:**

- 축과 축 값을 조건에 **열거**하고, 값의 출처를 코드의 **공유 상수/enum** 으로 지정한다.
  개별 테스트가 값을 재입력하면 다시 어긋난다 (improvement: *"audience_matrix.rs 의 6 relation 을
  feed_integration.rs 가 상수/enum 으로 재사용해 … 기계적으로 순회"*).
- **`cases_total` 을 손으로 적지 마라.** 축 값 개수의 곱을 산출하는 명령을 조건에 적고 그 출력을 쓴다.
- 기본은 **full Cartesian** 이다. pairwise 로 낮추려면 곱셈 결과와 사유를 서술 절에 적고 사용자
  승인을 받는다. 임계 숫자를 지어내지 않는다.
- **판정 규칙을 바꾸는 계약의 대응표에는 FAIL 이 하나 이상인 칸을 넣는다 (v5.7 추가).** FAIL 이 0 인 조합만 재면
  FAIL 과 다른 판정 근거가 겹칠 때 어느 쪽이 이기는지를 표가 보지 못한다. 실측(2026-09-26, C4b 계약): 판정 대응표 두 개
  (28 칸 · 24 칸)가 FAIL 0 인 네 경우만 재서, FAIL 이 있고 비율도 0.60 미만인 조합에서 「더 강한 쪽」 규칙이 원문 순서와
  어긋난 것을 놓쳤다.

```markdown
- [ ] LG-01: visibility 3 값 × relation 6 값 전 조합이 테스트로 재현된다 [exact, enumerated]
      (축: visibility = `Public`,`Followers`,`Private` (출처 `audience.rs`) ·
       relation = `Self`,`Follower`,`GroupMember`,`GroupMemberAndFollower`,`Stranger`,`Blocked`
       (출처 `audience_matrix.rs`) ·
       cases_total: 축 값 개수의 곱을 명령으로 산출한 값 ·
       측정: 테스트가 두 상수를 import 해 순회하고 케이스 수가 cases_total 과 일치)
```

**두 번째 용법 — variant 구별성.** 탐색형 스프린트(시안·목업·변주)는 같은 매트릭스를 **variant
쪽에** 쓴다. variant 마다 축 값 조합을 `[exact, enumerated]` 로 열거하고, **동일 조합이 2 개 이상이면
FAIL** 이다. 실측 REJECT `UI-04`: *"B3(단일 컬럼)과 B6(조밀 로그)이 계약 지정 4축 전부에서
동일값 — 구조 구별 요구 위반"*. 스킬 측 짝은 `skill-design-guide.md` §5.6 Variant Budget 의
Variant Matrix 다 — 계약은 그 매트릭스를 **조건으로** 받는다.

```bash
# variant 축 조합 중복 검출 — 1 열 variant ID, 2 열부터 축 값 (탭 구분). zsh · bash 동일
TAB=$(printf '\t')
cut -f2- "$VARIANTS" | LC_ALL=C sort | uniq -d > "$DUPS"
n=$(grep -c . "$DUPS" || true)
while IFS= read -r dup; do
  [ -n "$dup" ] || continue
  printf 'DUP_AXIS [%s] <- variants: %s\n' "$dup" "$(grep -F "$TAB$dup" "$VARIANTS" | cut -f1 | tr '\n' ' ')"
done < "$DUPS"
[ "$n" -eq 0 ] && echo "VARIANT_DISTINCT_OK" || echo "VARIANT_DISTINCT_FAIL n=$n"
```

#### 음성 대조 (Negative Control · v5.3 추가)

조건이 **테스트 통과**를 요구하면, 그 테스트가 실제로 구현을 훑는지까지 조건에 담는다.
구현을 제거해도 통과하는 측정문은 오라클이 아니다.

실측 REJECT `ER-02` (2026-08-12): *"신규 통합 테스트가 실제 바이너리를 호출하지 않고 독립적으로
재작성한 SQL로 … **mutation test로 확정 — 실제 코드에서 동시성 가드(WHERE exercises = $3::jsonb)를
완전히 삭제해도 이 테스트는 여전히 통과한다**"*. 같은 날 `LG-01` · `LG-03` 도 "측정문은 통과하는데
구현과 결합되지 않은" 동형이다.

**적용 범위 (한정)** — 조건이 **테스트·실행 산출물로 판정**될 때만 필수다. 파일·섹션 존재를 보는
`[structural]` 조건에는 적용하지 않는다 (대상을 지우면 자명하게 실패하므로 무의미하다).

**규약:**

- 조건에 `음성 대조:` 절을 넣고 **어느 구현 지점을 무력화하면 그 측정이 FAIL 하는지**를 적는다.
- 측정이 구현을 **직접** 호출하는지 확인한다. 테스트가 로직을 재작성해 검증하면 결합이 없다 —
  바이너리·함수·쿼리를 그대로 호출하는 경로로 바꾼다.
- 계약 작성 시점에 음성 대조를 실제로 돌릴 수 없으면 그 사실을 조건에 적는다. **"돌렸다" 고
  적지 마라.**

```markdown
- [ ] ER-02: 낙관적 동시성 가드가 conflict 경로를 실제로 막는다 [goal]
      (측정: 백필 대상 행을 사전 변형한 뒤 실제 바이너리를 호출해 skipped 카운터 증가 관찰 ·
       음성 대조: 가드 술어를 제거하면 이 측정이 FAIL 해야 한다)
```

#### 해당 없음 마커 — `N/A (사유)` (표기 정본)

형식은 `- [ ] {PREFIX}-00: N/A (사유)` 이며 **사유를 괄호에 반드시 적는다** — 무엇과 무엇이 어긋나서 적용
불가인지를 쓰고, 그 사유를 재는 측정을 붙인다.

- **자동 포함 조건**(Reusability · Diagnostics)에 쓰는 경우와 사유별 측정은 아래 §적용 대상이 없는 자동 포함 조건 에 있다
- **금지 패턴**에도 같은 표기를 쓴다 — 변경 파일에 걸릴 수 있는 패턴이 하나도 없으면(대상이 레포 밖 · 스택 불일치)
  억지로 2 개를 채우지 말고 `금지-00: N/A (사유)` 로 적는다. 매치될 수 없는 패턴의 0 은 공허한 0 이라
  PASS 근거가 아니다 (`qa-evaluator.md` 규칙 10 · Anti-pattern 검증 절). 작성 절차는 SKILL.md Step 3
- `[미검증]`(재지 못함)과 다르다 — 경계는 `qa-evaluation-guide.md` §Canonical Unverified-Evidence Protocol 이 SSOT 다

#### 양성 대조 (Positive Control · 0 기대 측정 · v5.5 추가)

측정의 기대값이 **0 · 없음 · 빈 출력**인 조건은 그 0 이 "검사했는데 없다" 인지 "검사가 죽어서 0" 인지 구분되지 않는다. 그런 조건에는 `양성 대조:` 절을 넣는다.

- **무엇을 적나** — 같은 측정 명령이 **1 이상을 내는** 알려진 나쁜 예. 출처 순서: 같은 형식의 기존 기록(다른 파일 · 다른 세션) → 계약 작성자가 만들 임시 사본. 경로와 기대 건수를 함께 적는다
- **언제 재나** — **봉인 전에 1 회 실측**한다. 실측하지 않은 대조는 `[미실측]` 이며 §미실측 오라클 봉인 금지 · Step 6.5 (5) 가 막는다
- **명령 성공도 함께** — `2>/dev/null` · `|| true` 로 오류를 삼키는 측정은 "없음" 과 "실패" 를 못 가른다. 종료 코드로 가르는 형태로 적는다 (grep 은 1 = 없음, 2 = 오류)
- **평가자 쪽 대응** — `harness/agents/qa-evaluator.md` 규칙 10 이 이 절을 첫 출처로 읽는다. 절이 없으면 평가자가 직접 대조를 만들며, 만들 수 없으면 그 조건은 `[미검증:INVALID]` 다
- **음성 대조와의 차이** — 음성 대조는 "구현을 무력화하면 이 측정이 FAIL 하는가"(테스트 통과 조건용), 양성 대조는 "문제가 있으면 이 측정이 1 이상을 내는가"(0 기대 조건용)다

실측 배경: 2026-09-19 스프린트에서 세션 기록 형식에 없는 문자열(`hook error`)을 세는 조건이 항상 0 이라 통과했고, 같은 날 다른 계약에서는 대상 파일이 없어 명령이 실패하는데 `2>/dev/null` 이 오류를 삼켜 0 처럼 보였다.

#### 알려진 답 대조 (Known-Answer · 0 이 아닌 기대값 · v5.5 추가)

조건의 측정이 **새로 짠 스크립트**이고 기대값이 0 이 아닌 수(길이 · 개수 · 합계 · 비율)면, 그 스크립트의 첫 출력은
아직 아무도 확인하지 않은 값이다. 그럴듯한 숫자가 나왔다는 것은 스크립트가 옳다는 증거가 아니다. 그런 조건에는
`알려진 답:` 절을 넣는다.

- **무엇을 적나** — 손으로 답을 셀 수 있는 작은 입력(경로, 또는 만들 임시 사본 — 대상 파일은 건드리지 않는다),
  손으로 센 **기대값**, 그 입력에 스크립트를 돌린 **실제값**, 명령과 **종료 코드**
- **언제 재나** — 봉인 전에 1 회. 재지 않았으면 `[미실측]` 이다 (§미실측 오라클 봉인 금지 · SKILL.md Step 6.5 (5))
- **판정** — 기대값과 실제값이 다르면 봉인하지 않는다. 스크립트나 입력 중 하나가 틀렸다. 0 이 아닌 기대값에 0 이나
  빈 출력이 나와도 같다
- **양성 대조와의 차이** — 양성 대조는 나쁜 예에서 1 이상이 나오는지, 알려진 답 대조는 좋은 작은 입력에서 정확한
  값이 나오는지 본다. 기대값이 0 인 측정은 위 §양성 대조 를 쓴다
- **생성 측 짝** — `harness/docs/guides/skill-design-guide.md` §3.7 「0 이 아닌 값을 내는 새 측정 — 알려진 답 대조」
  (§11 parity 16 번째). 입력 크기 2~3 줄은 레포 관례이며 외부 근거는 없다

실측 배경(2026-09-22): 호 이동 길이를 빠뜨린 G-code 길이 측정이 그럴듯한 총합을 냈고, zsh 배열을 0 부터 센다고
가정한 측정이 한 칸 밀린 값을 냈다 (§셸 이식성 규약). 둘 다 작은 입력 하나로 드러났을 결함이다.

```markdown
- [ ] SC-03: 새 길이 측정 스크립트가 G-code 파일의 압출 경로 총길이를 낸다 [exact]
      (측정: `python3 measure_len.py out.gcode` ·
       알려진 답: 10 mm 직선 두 줄과 반지름 5 mm 반원 호 한 줄짜리 사본 `known.gcode` —
       기대 35.71 · 봉인 전 실제 35.71 · 종료 코드 0)
```

#### 산출물이 검사인 조건 — 사본 대조 ①~④ 의 계약 측 짝 (v5.7 추가)

이번 스프린트가 만든 파일이 입력을 읽어 통과 · 실패나 수를 내는 것(검사 스크립트 · 막는 훅 · 검증기 · 측정 스크립트 ·
새 시험 파일)이면, 원본 대상에서 나온 「위반 0」 은 그 검사가 살아 있다는 증거가 아니다. 평가자는 임시 사본으로 다섯
가지를 돌린다 (`harness/docs/guides/qa-evaluation-guide.md` §산출물이 검사일 때). ⑤ 의 계약 측 짝은 §양성 대조 ·
§알려진 답 대조 이고, ①~④ 는 아래처럼 조건에 사본과 기대 출력을 적는다. 해당 없는 항목은 `해당 없음 (사유)` 로 적는다.

| 평가 가이드 | 계약이 조건에 적을 것 |
| --- | --- |
| ① 첫 칸만 읽기 | 위반을 둘째 이후 칸에만 둔 사본 · 그 사본에서 나올 실패 줄(칸 번호 · 파일 이름) · 읽은 칸 수가 전체 칸 수와 같다. 여러 입력을 받는 검사면 입력 하나를 뺀 사본도 적는다 |
| ② 표에만 올린 시험 | 새 시험 파일이 들어갈 실행 목록(러너 수집 명령 · 실행 스크립트 · CI 단계)의 경로와, 실행 출력에서 그 파일 이름이나 시험 수를 확인하는 명령 |
| ③ 한 칸 못 읽으면 전체 꺼짐 | 한 칸은 못 읽게, 다른 칸에는 실제 위반을 넣은 사본 하나 · 실제 위반과 못 읽는 칸 번호가 둘 다 나오는 기대 출력 · 0 이 아닌 종료 코드 |
| ④ 셸마다 다른 대상 수 | zsh · bash 두 셸로 같은 명령을 돌려 읽은 대상 수가 같고 0 보다 크다. 해석기가 정해진 스크립트면 `해당 없음 (고정 해석기)` |

실측(2026-09-23, 한 킷의 검사 강화 스프린트): 새 검사가 첫 칸만 읽었고, 표에만 올린 시험 파일은 실행 목록에 없어 한 번도
돌지 않았고, 한 칸을 못 읽자 검사 전체가 꺼졌다. 계약 조건에 사본이 없어 셋 다 원본에서 통과로 보였다.

#### 기존 동작 유지 조건 — 기준 판과 새 판을 여러 입력으로 맞댄다 (v5.7 추가)

「A 는 풀되 B 는 그대로 막는다」 처럼 기존 동작을 지키라는 조건은, 계약에 열거한 입력 몇 개만 재면 목표 문장이 말한
모양을 다 담지 못한다.

- **목표 문장을 하위 문장으로 나눈다.** 「진짜 삭제는 그대로 막는다」 같은 목표 문장은 「어떤 모양의 삭제를」 로 쪼개,
  하위 문장마다 조건을 하나씩 둔다
- **기준 판과 새 판을 같은 입력으로 맞댄다.** 손으로 고른 입력에 더해 무작위로 만든 입력 3 개 이상을 최소 요건으로 두고,
  입력을 만든 시드를 조건에 적는다 — 평가자가 같은 입력을 다시 만들 수 있어야 한다. 입력마다 두 판의 판정이 같아야
  PASS 다. 두 판은 §측정 관례 의 `with_two` 로 푼다
- **이름.** 교차 진단이 찾는 이런 결함을 「계약 문언 밖」 이라 부르지 않는다. 조건 문장은 그 모양을 요구했고 측정만
  재지 않았으니 「조건 문장 안, 측정 밖」 이다. 「계약 문언 밖」 이라 부르면 계약이 요구하지 않은 것처럼 읽힌다

실측(2026-09-26, C1b 계약 SC-01): 열거한 G1 ~ G9 가 「진짜 삭제는 그대로 막는다」 의 실제 모양을 다 담지 못해 1 회차가
27/27 로 통과했고, 그 뒤 교차 진단이 결함 둘을 찾았다.

#### 측정 관례 — 두 판 풀기 · 줄 번호 · 넘김 목록 (v5.7 추가)

여러 계약이 따로 써 온 측정 버릇을 모은다. 출처는 2026-09-24 카이젠 Phase 1 · 3 · 4 · 7 · 9 · 10 기록과 F1 뒤처리 기록이다.

- **두 판 풀기는 `with_two` 로 한다.** 두 판을 각각 `git archive` 로 풀어 명령에 두 폴더를 넘기고, 명령의 종료 코드를
  그대로 돌려준다. 판을 못 찾거나 풀기에 실패하면 명령을 부르지 않고 멈춘다. 끝나면 폴더를 지운다. Phase 7 · 8 · 9 가
  같은 정의를 따로 썼다
- **임시 폴더는 `mktemp -d "${TMPDIR:-/tmp}/two.XXXXXX"` 처럼 틀을 준다.** 틀 없는 `mktemp -d` 는 이 맥에서 `TMPDIR` 를
  무시하고 시스템 임시 폴더에 만든다 — 두 판을 풀면 한 번에 40 ~ 70 MB 가 거기 쌓였다(Phase 7 실측)
- **경고 줄의 줄 번호는 `line_of` 로 뽑는다.** `경로:13:8` 처럼 열 번호가 붙은 줄에 탐욕 매치 `s#^.*:([0-9]+).*#\1#p` 를
  쓰면 마지막 `:` 뒤의 열 번호 8 을 줄 번호로 읽는다(Phase 1 계약 보조 스크립트 실측). `line_of` 는 첫 `:` 뒤 숫자만
  읽는다 — 경로에 빈칸은 있어도 되고 `:` 는 없어야 한다
- **넘김 목록은 `경로:줄` 로 쪼개 잰다.** 「넘김 기록에 아래 셋을 적는다」 는 조건은 파일 이름만 찾지 말고 `경로:줄`
  한 항목씩 찾는다. 줄 번호 뒤에 숫자가 이어지지 않는지도 본다 — `:12` 를 찾는 측정이 `:1210` 에 걸리면 안 된다
- **측정 묶음을 QA 에 같이 넘긴다.** 조건이 부르는 스크립트 · 도우미 파일은 `.harness/.meta/<slug>/` 에 두고 봉인 커밋과
  따로 커밋한다. 평가자가 같은 명령을 그대로 돌릴 수 있어야 한다. 파일마다 sha256 앞 16 자리를 조건에 적으면 봉인 뒤
  바뀐 것도 드러난다
- **검사기가 돌았다는 줄을 함께 센다.** 「종료 코드 0 또는 1 이고 경고 0 건」 은 검사기가 멈춰도 통과한다. 검사기가
  실제로 돌았다는 줄(예: `Linting: 1 file` · `검사 범위: 소스 디렉토리`)이 나오는지를 같은 조건에서 잰다(Phase 10 실측)
- **「바꾸지 않는다」 구간은 더한 줄의 자리와 수까지 잠근다.** 지운 줄 수만 재면 줄을 더해 판정을 느슨하게 만드는 편집이
  통과한다(Phase 3 실측). `git diff -U0` 의 `@@` 머리에서 더한 줄 · 지운 줄 번호를 모두 뽑아, 허용한 절 밖에 0 줄인지 잰다
- **풀어 둔 판에서 `validate-doc-contracts.py` 는 `NOT RUN` 이다.** 그 스크립트는 `git ls-files` 를 부르므로 `git archive` 로
  푼 폴더에서는 `NOT RUN: git ls-files 실패 (rc=128)` 와 종료 코드 2 를 낸다. 푼 폴더에서 `git init -q && git add -A` 를
  한 뒤 돌린다 (실측 2026-09-26, 판 `6378948` — 풀어 둔 판은 종료 코드 2, 같은 사본에 두 명령을 한 뒤 종료 코드 0)

아래 다섯은 2026-09-26 ~ 27 계약 넷의 측정이 헛 FAIL 을 내거나 결함을 놓친 자리다 (남은 일 목록 B22).

- **린트 끄기 주석을 읽는 측정은 세 모양을 가른다.** `<!-- markdownlint-disable-next-line … -->` 은 다음 한 줄,
  `disable-line` 은 그 줄만, 꼬리 없는 `disable` 은 `enable` 이 나올 때까지 끈다. `after-0926-mdlint` 측정 스크립트
  `meaning.py` 가 `disable-next-line` 을 구간 `disable` 로 읽어 끈 범위를 부풀렸다
- **파일마다 차이를 셀 때 첫 차이 하나에서 멈추지 않는다.** 같은 `meaning.py` 의 SPACING 검사가 파일마다 첫 차이만 내서,
  고친 뒤에도 남은 둘째 차이를 못 봤다. 차이는 모두 내고 그 수를 센다
- **커밋 메시지 끝 줄을 `git log --format=%B | tail` 로 재지 않는다.** `%B` 출력 끝에 빈 줄이 붙어 `tail -2` 가 서명 줄
  하나와 빈 줄을 잡는다 — cx3 `AR-02` 에서 여덟 커밋이 모두 헛 FAIL 했다. 서명 줄은
  `git log -1 --format='%(trailers:key=Co-Authored-By,valueonly)'` 로 뽑는다. 모델 이름은 바뀌므로 한 벌과 글자로 맞대지 말고
  `Claude … <noreply@anthropic.com>` 모양으로 잰다
- **기대 출력 글자는 봉인 전 실제 실행 출력에서 옮긴다.** 손으로 적으면 빈칸 수가 달라진다 — dr1a `SC-01` 은 출력이
  빈칸 둘인데 계약은 한 칸이라 헛 FAIL 했다
- **정렬은 `LC_ALL=C sort` 로 한다.** 로캘 없는 `sort -u` 는 이 맥과 CI 에서 차례가 갈린다 — k4 `DG-02` 가 이 규칙과
  다르게 정렬했다. 겹친 줄을 지울 때도 `LC_ALL=C sort -u` 로 쓴다

아래 셋은 2026-09-28 ~ 29 마지막 정리에서 모은 것이다 (ex2 · k1 · lt 기록).

- **원문 대조 계약은 항목마다 「레포 전체에서 같은 주장」 줄을 둔다.** 한 파일에서 찾은 틀린 주장은 다른 파일에도 옮겨져 있기 쉽다. 같은 주장을 `git grep` 으로 레포 전체에서 찾아, 고칠 자리 · 기록이라 두는 자리 · 시험 입력이라 두는 자리를 나눠 적는다 — ex2 에서 `.p8` 권장 전제가 원본 md 한 곳과 페이지 두 곳에 있었다
- **설치본이 있어야 도는 검사는 설치본을 지운 사본으로도 잰다.** 이 맥에는 슬라이서가 깔려 있어 슬라이서 설치본을 읽는 검사가 돌지만 CI 에는 설치본이 없다. 설치본 경로를 지운 사본으로 한 번 더 돌려 불일치 0 과 건너뛴 수를 같이 잰다 — k1 의 bambu 완료 검사 시험
- **경로 목록을 따옴표 없는 변수로 넘기지 않는다.** zsh 는 따옴표 없는 변수를 빈칸에서 쪼개지 않아 목록 전체가 경로 하나로 넘어간다. 경로를 낱낱이 적거나, `xargs` 로 넘기거나, 배열에 담아 `"${paths[@]}"` 로 넘긴다 — lt 기록 · §셸 이식성 규약

```bash
# 두 판 풀기 · 경고 줄 번호 — zsh · bash 동일
with_two() {  # with_two <저장소> <판1> <판2> <명령> [인자...] — 명령 뒤에 두 폴더를 붙여 부르고 그 종료 코드를 돌려준다
  local _repo=${1} _rev_a=${2} _rev_b=${3} _dir _rc
  shift 3
  git -C "$_repo" rev-parse --verify -q "${_rev_a}^{commit}" >/dev/null \
    && git -C "$_repo" rev-parse --verify -q "${_rev_b}^{commit}" >/dev/null \
    || { echo "STOP 판 없음: $_rev_a · $_rev_b" >&2; return 2; }
  _dir=$(mktemp -d "${TMPDIR:-/tmp}/two.XXXXXX") || return 2
  mkdir "$_dir/a" "$_dir/b"
  git -C "$_repo" archive "$_rev_a" | tar -x -C "$_dir/a" \
    && git -C "$_repo" archive "$_rev_b" | tar -x -C "$_dir/b" \
    || { rm -rf "$_dir"; echo "STOP 풀기 실패: $_rev_a · $_rev_b" >&2; return 2; }
  "$@" "$_dir/a" "$_dir/b"
  _rc=$?
  rm -rf "$_dir"
  return $_rc
}

line_of() {  # stdin 의 경고 줄 `경로:줄[:열] …` → 줄 번호 한 줄에 하나
  sed -E -n 's#^([^:]*):([0-9]+)([: ]).*#\2#p'
}
```

##### 시험 묶어 재기

같은 시험 파일을 여러 조건이 잴 때 쓰는 규칙이다 (2026-10-31 추가). 최근 30 일 QA 의 시험 실행기 호출 2,338 번 · 31 시간 가운데
`--plain-name` 으로 이름 하나만 골라 돌린 호출이 852 번 · 12 시간이었다. 조건마다 이름으로 골라 돌린 뒤 같은 파일을 통째로 또 돌리면
매번 다시 컴파일한다. 계약을 쓰는 쪽은 측정을 이 꼴로 적고, 평가하는 쪽은 이 꼴로 잰다.

- **(a) 같은 파일은 한 번만 돌린다.** 그 파일을 재는 조건이 여럿이면 파일 단위로 한 번 실행하고, 각 조건은 그 실행 결과로 판정한다.
  계약이 「따로 실행」 자체를 요구하는 조건(시험 사이 상태가 새는지를 재는 조건 등)만 예외로 따로 돌린다
- **(b) 이름별 결과가 찍히는 기록을 파일로 남긴다.** Flutter 는 `fvm flutter test <파일> --reporter expanded > <기록> 2>&1; echo "rc=$?" >> <기록>`
  꼴이다. 시험 하나가 시작될 때마다 `00:02 +1: <이름>` 줄이 찍히고 실패한 시험에는 `[E]` 가 붙는다. 다른 실행기는 이름별 결과를 내는
  형식(JUnit XML · JSON 보고 형식)을 쓴다. 리포트에는 기록 경로와 종료 코드를 적는다
- **(c) 이름으로 지목된 조건은 기록에서 그 이름으로 판정한다.** 그 이름의 줄이 있고 그 이름에 `[E]` 가 붙은 줄이 없으면 PASS 다.
  **이름이 기록에 0 번이면 FAIL 이다 — 파일 통째 실행이 통과해도 그렇다.** 이름이 바뀌거나 지워진 시험은 파일 통과 수에 숨는다.
  실측(2026-10-31): 시험 이름의 `UI-01` 을 `UI-0I` 로 바꾼 사본에서 이름으로 고르면 `No tests match` 종료 코드 79 인데, 같은 파일
  통째 실행은 `+9: All tests passed!` 이고 기록에는 `UI-0I` 줄만 있었다. 같은 이름이 두 번 이상이면 전부 `[E]` 가 없어야 PASS 다
- 실행 도구: `harness/scripts/qa-test-batch.sh --out <기록 폴더> -n <이름>… <파일>…` 가 (a)(b)(c) 를 그대로 한다 — 파일마다 한 번 돌려 기록을 남기고, 이름마다 `PASS` · `FAIL` · `MISSING` 한 줄을 낸다. Flutter 가 아닌 실행기는 `--cmd` · `--fail-mark` 로 준다
- **(d) 코드가 같으면 통과 기록을 다시 쓴다 (2026-12-18 추가).** `qa-test-batch.sh` 는 통과한 실행을 «코드 상태 지문 + 명령 + 파일» 열쇠로
  `<공통 git 폴더>/harness-test-records/` 에 남기고, 같은 열쇠가 있으면 돌리지 않고 그 기록으로 판정한다(`FILE … reused=<기록>`).
  지문은 HEAD · 커밋 안 한 차이 · 추적 안 된 파일 내용이라 한 글자만 달라도 다시 돈다. 실패한 실행과 끊긴 실행은 남지 않는다.
  구현 쪽도 시험을 이 스크립트로 돌리면 평가자가 같은 시험을 다시 돌리지 않는다. 계약이 「새로 실행」 자체를 요구하면 `--no-reuse` 로 돈다.
  실측(2026-12-18, 7 일 평가 202 회): 중앙값 2 분인데 긴 평가 15~114 분은 구현 쪽이 이미 통과한 시험을 폴더째 다시 돌린 시간이 대부분이었다
  여러 파일을 한 번의 `flutter test` 로 돌리는 구현 쪽은 가져오기로 기록을 남긴다: 실행 전 `--fingerprint-out <파일>` 로 지문을 재고,
  `--file-reporter json:<경로>` 로 돌린 뒤 `--import-json <경로> --fingerprint <지문>` 으로 옮긴다. 모두 통과한 파일만 같은 열쇠 · 같은 꼴로
  기록되고, 실행 중 코드가 바뀌었으면(지문이 다름) 하나도 기록하지 않는다(`SKIPPED … reason=tree-changed`). `--cmd` 는 평가자가 쓸 명령과
  글자까지 같아야 열쇠가 맞는다. 지문 파일과 JSON 은 저장소 밖에 둔다
- 기록에서 이름을 찾을 때는 ANSI 색 코드를 지우고 `LC_ALL=C grep -a -F` 로 찾는다 — 한글 이름과 제어 문자가 섞여 일반 `grep` 이
  바이너리로 보고 0 을 낸다

##### 검사 목록으로 재기

측정을 검사 목록 파일 하나에 적어 두고 `tig verify` 한 번으로 재는 꼴이다 (2026-12-20 추가, 선택 사항). `tig` 는 명령을 돌려 기대 종료 코드 · 출력과
맞대고, 입력 파일이 그대로면 통과 결과를 다시 쓰는 도구다. 평가자는 조건마다 명령을 다시 짜지 않고 조건 번호마다 한 줄을 받는다.
시험 파일은 위 「시험 묶어 재기」 의 `qa-test-batch.sh` 가 맡고, 검사 목록은 나머지 측정(글자 찾기 · 검증기 · 빌드 · 측정 묶음 호출)을 묶는다.

- **(a) 목록 파일.** `.harness/.meta/<slug>/checks.json` 에 둔다. 꼴은 `{"checks": [{"id": "…", "run": ["명령", "인자"], "expect": {"exit": 0, "stdout_has": "…"}}]}` 이다.
  `run` 은 셸을 거치지 않는다 — 파이프 · 변수가 필요하면 `["bash", "-c", "…"]` 로 쓰거나 측정 묶음 스크립트를 부른다. 명령은 프로젝트 폴더(레포 뿌리)에서 돈다
- **(b) 번호는 조건 번호다.** `id` 는 계약의 조건 번호(`스크립트-01`)이거나, 한 조건에 검사가 여럿이면 `<조건 번호>.<이름>`(`오류-01.a`)이다.
  계약에 없는 번호가 있으면 `CHECKS_UNKNOWN_ID` 로 끝난다 — 조건 실패가 아니라 목록을 잘못 쓴 것이다
- **(c) 조건의 측정 줄에 목록을 적는다.** 그 목록으로 재는 조건마다 들여쓴 측정 줄에 `검사 목록 <경로> sha256:<16자>` 를 적는다. 경로는 계약 폴더 기준이고
  지문은 `shasum -a 256 <파일> | cut -c1-16` 이다. 들여쓴 측정 줄은 `measurement_digest` 로 봉인되므로 봉인 뒤 목록을 고치면 지문이 어긋난다.
  서술 절에 적은 같은 글자는 가리킴으로 읽지 않는다. 계약 하나에 목록 하나다. 목록이 측정 묶음 스크립트를 부르면 그 스크립트의 지문도
  측정 줄에 적는다 — 목록 지문은 목록 파일만 덮는다
- **(d) `inputs` 는 결과가 그 파일들에만 달린 검사에만 적는다.** `inputs` 를 적은 검사는 그 경로가 그대로면 다시 돌지 않고 `REUSED` 로 나온다.
  커밋 구간(`git diff <기준>...<가지>`) · 바깥 서비스 · 시각에 달린 측정과 프로젝트 밖 스크립트를 부르는 측정에는 적지 않는다 — 적으면 옛 통과가 다시 쓰인다
- **(e) 봉인 전에 한 번 돌린다.** `bash harness/scripts/checks-run.sh <계약> <프로젝트 폴더>` 를 돌려, 구현 전에 실패해야 할 줄이 그 사유로 실패하고
  이미 성립하는 줄이 통과하는지 본다. 본문 측정(사람이 읽는 명령과 기대값)은 그대로 적는다 — 목록은 그것을 한 번에 돌리는 길이고,
  `tig` 가 없는 기계에서는 본문 측정이 기준이다
- **(f) 돌리는 도구.** `harness/scripts/checks-run.sh` 가 지문을 맞댄 뒤 `tig verify` 를 한 번 돌려 검사마다 `PASS <번호>` · `REUSED <번호>` ·
  `FAIL <번호> reason=… exit_code=… log=…` 한 줄, 끝에 `checks-run: total= passed= reused= failed=` 한 줄을 낸다. 종료 코드는
  `harness/evals/gate-exit-codes.md` 를 따른다

| 종료 코드 | 첫 낱말 | 뜻 |
| --- | --- | --- |
| 0 | `checks-run:` (`failed=0`) | 전부 통과 |
| 1 | `FAIL` · `CHECKS_CHANGED` · `CHECKS_UNKNOWN_ID` | 실패가 있다 · 봉인 뒤 목록이 바뀌었다 · 목록 번호가 조건 번호가 아니다 |
| 2 | `NOTIG` · `CHECKS_MISSING` · `CHECKS_BADJSON` · `CHECKS_AMBIGUOUS` · `TIG_ERROR` · `TIG_PARTIAL` · `NOPYTHON` · `USAGE` | 못 돌렸다 — 통과가 아니다. 본문 측정대로 잰다 |
| 3 | `NOCHECKS` | 계약에 검사 목록이 없다. 본문 측정대로 잰다 |

`CHECKS_CHANGED` 는 봉인 뒤 측정 기준이 바뀐 것이다 — `MEASURE_BROKEN` 과 같게 다루고, 그 목록의 결과는 측정값으로 쓰지 않는다.

#### 페이지 맞추기 계약 — 다섯 가지 (v5.7 추가)

원본 문서와 그것을 옮긴 페이지(문서 사이트 HTML · README 표)를 맞추는 계약에서 사람 눈으로만 잡힌 빈틈 다섯이다.
출처는 `.harness/sprint-amendments-plugin-validation-page-sync.md` 「다음 스프린트로 남기는 것」 1 · 2 · 3 · 4 · 6 이다.

1. **세는 식은 영어 꼴과 쉼표 나열까지 잡는다.** 「N개 킷」 만 세는 식은 `N plugins` 같은 영어 꼴을 놓치고, 이름 뒤
   `/` · `"` 만 세는 식은 쉼표로 늘어놓은 이름을 놓친다. 두 꼴이 든 사본을 조건에 적는다
2. **주소 검사는 모든 모양을 본다.** 큰따옴표 `<script src>` · `<link href>` 만 보는 검사는 작은따옴표 주소 · CSS
   `@import` · `//` 로 시작하는 주소를 놓친다
3. **도구가 죽어도 0 줄이면 통과로 읽힌다.** 「규칙 줄 0 개」 는 도구가 실패해도 나온다. 종료 코드와 검사한 파일 수를
   같은 조건에서 잰다 (§측정 관례 의 검사기가 돌았다는 줄)
4. **출력 모양 조건은 상세 줄까지 잰다.** 머리 줄(`V숫자 이름`)만 재면 그 아래 상세 줄(FAIL · WARN)의 모양이 틀려도
   통과한다. 두 번 연속 사람 눈으로만 잡혔다
5. **0 을 기대하는 조건에는 양성 대조를 붙인다.** 도구가 실패하거나 나쁜 입력을 받으면 0 이 아닌 값이 나오는지를 조건에
   적는다 (§양성 대조)

#### 조건 작성 preflight — QA 모호성 태그의 되먹임 (v5.3 추가)

평가자가 improvement 에 반복해서 붙이는 태그는 **계약 작성 단계에서 미리 잡을 수 있는 결함**의
목록이다. DRAFT 를 제시하기 전에 조건마다 6 항을 확인한다.

**이 표가 결함 태그 어휘의 SSOT 다.** 평가자(`harness/agents/qa-evaluator.md`)와 계약 작성
(`harness/skills/sprint-contract/SKILL.md`)이 **같은 어휘를 쓴다.** 다른 파일은 이 표를 복제하지
말고 경로로 참조하라.

> **왜 통합했나 (v5.3).** 이전 판은 평가자 집합 5 종과 작성 집합 6 종이 **교집합 `측정-중복`
> 하나뿐인 별개 어휘**였다. 그래서 평가자가 3 회 반복해 붙인 `측정-상태-모호` 가 작성 단계로
> 되먹여질 자리가 아예 없었고, 같은 결함이 계약마다 재생산됐다. 되먹임 루프의 단절이 원인이므로
> 규칙 문장을 더 쓰는 것으로는 안 걸린다 — **어휘를 하나로 만드는 것**이 수정이다.

| 태그 | 평가자 측 — 언제 붙이는가 | 작성자 측 — DRAFT 전 무엇을 자문하는가 |
| ---- | ------------------------- | -------------------------------------- |
| `측정-수단-부재` | 조건에 판정 명령·도구·관찰이 아예 없다 | 이 조건을 어떤 명령·도구·관찰로 판정하는지 인라인에 적었는가 |
| `측정-방식-불일치` | 측정이 조건 산문과 다른 값(뷰포트·경로·상태)을 쓴다 | 측정이 조건이 지정한 **값**과 같은 값을 쓰는가 |
| `측정-환경-오염` | 병렬 세션·잔여 산출물·설치본 차이가 결과를 흔들었다 | 환경 의존이 있는가 → `Given:` 에 환경 전제를 박았는가. **리터럴 환경값을 조건에 박지 않았는가** |
| `측정-산출물-부재` | 측정이 읽을 대상이 평가 시점에 없다 | 측정이 읽을 대상(테스트·기록물·출력)이 평가 시점에 실재하는가 |
| `검증경로-미기재` | 1 차 도구 부재 시 무엇을 할지가 없다 | 1 차 도구가 없을 때의 fallback 을 적었는가 |
| `측정-중복` | 같은 것을 두 조건이 재고 있다 | 같은 것을 두 조건이 재고 있지 않은가 (SSOT 위반) |
| `측정-상태-모호` | 측정 명령이 어떤 상태 전제에서 실행되는지 불명확해 판정이 갈린다 | 명령이 상태 의존적인가 → `Given:` 으로 전제(커밋 완료·빌드 산출·기동 여부)를 박았는가 |
| `태그-산출물-불일치` | `[exact]` 인데 산출물 이름이 다르거나, 태그가 요구하는 산출물이 제출되지 않았다 | 태그 강도가 실제 제출물과 맞는가. 낼 생각 없는 부산출물을 `[exact]` 로 적지 않았는가 |
| `범위-미명시` | "주요·모든·핵심" 같은 범위어가 열거 없이 쓰여 대상 집합이 갈린다 | 범위어를 인라인 enumerate 했는가. 예외를 조건 내부에 적었는가 |
| `증거-경로-부재` | `[goal]` 조건이 참조하는 기록물의 경로가 없어 읽을 대상이 없다 | 승인 기록·합의 로그에 의존한다면 그 기록물의 **경로**를 조건에 적었는가 |

이 표는 **검출용 자문 목록**이지 자동 판정기가 아니다. LLM 에게 "이 조건 모호한가?" 만 묻는
게이트를 만들지 마라 — 판정 근거가 남지 않는다.

##### 검사 스크립트 전체 통과를 조건으로 걸지 마라 — 이 스프린트 몫의 줄로 한정한다 (2026-09-24 추가)

여러 줄을 내는 검사(`validate-post-kaizen.py` 처럼 사이클 전체를 보는 것)를 측정으로 쓸 때 「전체 FAIL 0」 을 걸면,
이 스프린트가 만들지 않는 산출물의 상태가 판정에 섞여 조건이 원리상 만족 불가능해진다. 위 표의 `측정-환경-오염` 한
형태이며, 새 태그를 만들지 않는다.

- 조건에 **이 스프린트가 소유한 줄의 이름**을 적고 그 줄이 `FAIL` · `ERROR` 가 아닌지만 본다. 뺀 줄은 이름과 이유를
  조건에 함께 적는다
- 여러 주체가 같은 가지에 커밋하면 소유한 줄도 남의 결함으로 떨어질 수 있다. 그 줄이 가리키는 파일을 서명 줄
  `mine` (§여러 주체가 한 가지에 커밋할 때)과 대조해 겹치는 것만 이 스프린트 몫으로 센다
- 검사 전체 통과는 사이클 마지막 단계(카이젠이면 Final) 계약의 조건이다

실측 두 번: 2026-08-13 한 Phase 계약이 「`doc-contracts` 줄이 있고 FAIL 0 · 종료 코드 0」 을 걸었는데 그 검사는 사이클
마지막 단계 산출물 다섯 줄도 함께 봐서 Phase 안에서는 만족할 수 없었다. 2026-09-24 에는 다른 스프린트가 같은 검사의
「FAIL 0」 을 걸었다가 문서 사이트 재생성 · 범위 분리 두 줄 때문에 REJECT 를 받았다.

### 2. Anti-patterns

```markdown
## Anti-patterns
- [ ] {id}: {message}
```

- `project.yaml.anti_patterns`에서 최소 2개 선별 — 이번 변경 파일에 걸릴 수 있는 패턴이 그보다 적으면 걸리는 것만
  쓰고, 하나도 없으면 `금지-00: N/A (사유)` 한 줄로 쓴다 (§해당 없음 마커)
- 해당 구현에서 발생 가능성이 높은 것을 우선 선택

### 3. Reusability (자동 포함)

```markdown
## Reusability
- [ ] 재사용-01: 다른 곳에서도 사용 가능한 컴포넌트를 private으로 만들지 않았다
- [ ] 재사용-02: 프로젝트에 이미 동일/유사 컴포넌트가 있으면 새로 만들지 않고 재사용했다
```

### 4. Diagnostics (자동 포함)

```markdown
## Diagnostics
- [ ] 진단-01: {commands.analyze} 워닝 0개 (변경/생성 파일 대상)
- [ ] 진단-02: IDE diagnostics 워닝/인포 0개 ({diagnostics.ide_exclude} 제외)
- [ ] 진단-03: {commands.test} 콘솔 로그에 에러/예외 0개
- [ ] 진단-04: 실제 앱/서버 구동 시 에러 0개
```

**적용 대상이 없는 자동 포함 조건** (2026-09-19 신규) — 조건을 지우지 않고 ID 를 유지한 채 본문을 `N/A (사유)` 로 쓴다.
사유에는 그 사유를 재는 측정을 붙인다. 허용되는 경우와 판정 의미의 정본은 `harness/docs/guides/qa-evaluation-guide.md`
§Canonical Unverified-Evidence Protocol 2 항, 작성 절차는 `harness/skills/sprint-contract/SKILL.md` Step 4 다.

```markdown
## Diagnostics
- [ ] 진단-01: N/A (commands.analyze 대상 scripts/release.sh 가 이번 변경 파일에 없다. 측정: git diff --name-only <기준>...<브랜치> | grep -c '^scripts/release.sh$' 이 0)
- [ ] 진단-02: IDE diagnostics 워닝/인포 0개 ([] 제외)
- [ ] 진단-03: N/A (commands.test 대상도 같은 파일이라 이번 변경 파일에 없다. 측정: 진단-01 과 같은 명령)
- [ ] 진단-04: N/A (산출물이 설정 파일 · 문서뿐이라 구동할 앱이 없다. 측정: 변경 파일에 실행 진입점 0 개)
```

N/A 줄도 조건 줄이다 — §조건 수 계산과 §계약 봉인에 그대로 들어간다.

**자동 생성 블록 안 · 밖을 나눠 잰다 (v5.7 추가).** 편집기 경고 조건(`진단-02` 등)이 재는 파일에 `<!-- AUTO:* -->` 블록이
있으면 경고를 블록 안과 블록 밖으로 나눠 센다. 블록 안 줄은 `scripts/sync-docs.py` 같은 생성기가 쓰므로 손으로 고치면
다음 동기화에서 되돌아가고, 블록 밖 줄만 이 스프린트가 고칠 수 있다. 봉인 전에 두 수를 각각 재 서술 절에 적는다.
실측(2026-09-26, C4a 계약 DG-02): 바뀔 줄 안 README `AUTO:evals` 블록의 표 경고를 봉인 전에 재지 않아 개정이 필요했다.

## Amendment 사이드카 (v5 추가)

스프린트 도중 사용자와 합의해 조건을 바꿨다면 **계약 본문을 건드리지 말고** 사이드카 파일에 쓴다.

**경로**: `{CONTRACT_ROOT}/.harness/sprint-amendments-<slug>.md` (plain 모드면 `sprint-amendments.md`)

### 규약

- **계약 본문에 새 `##` 섹션을 추가하지 마라.** 허용 섹션 헤더 목록(§허용 섹션 헤더)은 고정이며,
  `## 변경 이력` / `## Amendments` 를 그 목록에 넣지 않는다. 사이드카는 **별도 파일**이지 계약
  섹션이 아니다.
- **원 조건을 삭제·수정하지 마라. 추가만 한다.** 계약 본문의 `- [ ]` 조건은 그대로 둔다. 사이드카는
  "이 조건을 이렇게 읽어라" 를 덧붙일 뿐이다.
- 각 amendment 는 **direction** 과 **consent** 두 축을 각각 갖는다 (v5.3 — 이전에는 한 축이었다):

축 1 · **direction** — PASS 집합이 어느 쪽으로 움직이는지를 본다.

판정 기준은 단 하나다: **이 amendment 를 적용하면 PASS 하는 구현의 집합이 줄어드는가, 늘어나는가.**
"범위 축소" 라는 말로 판정하지 마라 — 무엇의 범위인지에 따라 정반대가 된다.

| direction | 의미 | QA 에서의 취급 |
| ------ | ------ | ------ |
| `narrowing` | PASS 집합이 **줄어든다** (제약 강화 · 기준 상향 · 허용 범위 축소) | PASS 근거로 사용 가능 — 완화가 불가능하므로 consent 축과 무관 |
| `relaxing` | PASS 집합이 **늘어난다** (기준 하향 · 조건 면제 · 허용 범위 확대) | consent 가 `anchored` 일 때만 PASS 근거. `unanchored` 면 **불가** |
| `unknown` | PASS 집합의 증감을 판정할 수 없다 | **PASS 근거로 쓸 수 없다.** 사용자 확인 대상으로 표면화 |

**집합형 조건의 direction 은 자기신고하지 말고 계산한다.** 경로 화이트리스트·파일 열거·대상
목록처럼 조건이 집합을 담고 있으면 원 집합과 개정 집합을 비교해 direction 을 **계산**한다.
실측 위반(3 경로 → 5 경로)은 이 계산에서 `relaxing added=2 removed=0` 이 나온다 — 서술로
"범위 조정" 이라 부를 여지가 사라진다.

```bash
# 집합형 amendment 의 direction 계산 — zsh · bash 동일
amend_direction() {  # amend_direction <원집합파일> <개정집합파일> (각 줄 1 원소)
  added=$(comm -13 <(LC_ALL=C sort -u "$1") <(LC_ALL=C sort -u "$2") | grep -c . || true)
  removed=$(comm -23 <(LC_ALL=C sort -u "$1") <(LC_ALL=C sort -u "$2") | grep -c . || true)
  if   [ "$added" -eq 0 ] && [ "$removed" -gt 0 ]; then echo "narrowing added=$added removed=$removed"
  elif [ "$added" -gt 0 ]; then echo "relaxing added=$added removed=$removed"
  else echo "unknown added=$added removed=$removed"; fi
}
```

**헬퍼의 입력은 허용 집합이다 — 측정 집합을 넣으면 극성이 뒤집힌다.** `amend_direction` 은
"통과하는 것의 집합" 을 비교한다. 허용목록 · 파일 열거 · 대상 목록이 그것이다. 반면 diff-scope 오라클의
**베이스라인 · 제외 pathspec · 측정 명령**을 바꾸는 amendment 는 "재는 것의 집합"(측정 집합)을 바꾼다.
측정 집합이 **줄면** 통과하는 구현이 **늘어난다** — 허용 집합과 극성이 반대다. 그래서 측정 집합은
`amend_direction` 에 넣지 않고 아래 `amend_direction_oracle` 에 넣는다. 호출자가 환산하는 방식은 두지 않는다 —
환산이 사람이 틀리는 지점이다 (실측 2026-09-08: 작성자가 측정 집합의 comm 결과 `removed=2` 를 보고도
방향을 손으로 적어야 했고, 평가자는 두 오라클로 각각 판정해 반전을 확인해야 했다).

```bash
# 오라클 변경 amendment 의 direction 계산 — 입력은 **측정 집합** (원 오라클 결과 · 개정 오라클 결과). zsh · bash 동일
amend_direction_oracle() {  # amend_direction_oracle <원측정집합파일> <개정측정집합파일> (각 줄 1 경로)
  for f in "$1" "$2"; do [ -f "$f" ] || { echo "unknown missing_input=$f"; return 0; }; done
  added=$(comm -13 <(LC_ALL=C sort -u "$1") <(LC_ALL=C sort -u "$2") | grep -c . || true)
  removed=$(comm -23 <(LC_ALL=C sort -u "$1") <(LC_ALL=C sort -u "$2") | grep -c . || true)
  if   [ "$removed" -gt 0 ]; then echo "relaxing measured_removed=$removed measured_added=$added"
  elif [ "$added" -gt 0 ];   then echo "narrowing measured_removed=0 measured_added=$added"
  else echo "unknown measured_removed=0 measured_added=0"; fi
}
```

측정에서 **빠지는** 경로가 1 개라도 있으면 `relaxing` 이다 — 그 경로에 대한 검사가 사라지므로, 같은
amendment 가 다른 경로를 새로 넣더라도 보수적으로 완화로 본다 (`amend_direction` 이 `added>0` 을 무조건
`relaxing` 으로 보는 것과 같은 보수성이다). 결측 입력은 `unknown missing_input=` 으로 드러낸다 —
`amend_direction` 처럼 `sort` 에러 뒤에 `unknown` 을 내면 결측과 "실제로 차이 없음" 이 구별되지 않는다.

실측 (2026-09-08, howto-kit `A-01` — diff-scope 베이스라인 `4fb1382` → `54fb3b3`, 측정 집합 39 → 37):

```text
$ amend_direction_oracle measured-orig.txt measured-amended.txt
relaxing measured_removed=2 measured_added=0

$ amend_direction        measured-orig.txt measured-amended.txt      # 같은 입력을 허용 집합 헬퍼에 넣으면
narrowing added=0 removed=2                                         # ← 극성이 뒤집힌 오라벨
```

어느 헬퍼를 썼는지는 사이드카에 적는다. 평가자는 그것을 확인하고, 의심스러우면 원 오라클과 개정
오라클로 각각 판정해 대조한다 — FAIL→PASS 면 `relaxing` 이 맞다. 픽스처와 재현 명령은
`harness/evals/amend-direction/README.md`.

축 2 · **consent** — 사용자 동의 근거가 있는지를 본다.

| consent | 조건 |
| ------ | ------ |
| `anchored` | 사용자 발언 인용 + **reflect-kit prompt 로그 앵커**(timestamp · session · cwd) |
| `unanchored` | 앵커를 붙일 수 없다 (로그 미설치 · 구두 합의 · 에이전트 자체 판단) |

**앵커 출처는 두 가지다 (2026-09-23 추가).** 위 표의 요구 값 세 개(timestamp · session · cwd)는
그대로 두고 **출처만 늘렸다** — 요구 값을 늘리면 기존 개정이 소급으로 무효가 된다.

| 출처 | 어디서 뽑나 | 언제 쓰나 |
| --- | --- | --- |
| reflect-kit prompt 로그 | `~/.claude/logs/<프로젝트>/YYYY-MM.md` | 사용자가 **타이핑한** 동의 |
| 세션 기록의 `AskUserQuestion` 쌍 | `~/.claude/projects/<프로젝트>/<세션ID>.jsonl` | 사용자가 **선택지를 골라** 준 동의 |

**선택지로 받은 동의는 prompt 로그에 구조적으로 남지 않는다.** 그 로그는 `UserPromptSubmit` 훅이
쓰고 선택지 답은 도구 결과라 훅에 들어오지 않는다. 실측(2026-09-23): 한 달치 로그에서 답변 고정
문구를 33 건 찾았으나 **전부** 다른 프롬프트에 붙여넣은 기록 덩어리 속 줄이었고 사용자가 실제로
입력한 것은 0 건이었다. 그래서 prompt 로그만 인정하면 선택지 동의는 영원히 `anchored` 가 될 수
없고, 실제로 그 때문에 REJECT 가 한 번 났다.

`AskUserQuestion` 앵커는 아래를 적는다. 질문 본문·선택지·고른 답까지 들어 있어 prompt 로그보다
오히려 강한 근거다.

```bash
S=~/.claude/projects/<프로젝트-슬러그>/$CLAUDE_CODE_SESSION_ID.jsonl
# 호출과 답변을 tool_use_id 로 짝지어 네 값(질문 제목 · 호출 시각 · 답변 시각 · 세션 · 작업폴더)을 뽑는다
python3 -c 'import json,io,sys
calls={}; out=[]
for ln in io.open(sys.argv[1],encoding="utf-8"):
    try: d=json.loads(ln)
    except Exception: continue
    ts=d.get("timestamp"); sid=d.get("sessionId"); cwd=d.get("cwd")
    c=(d.get("message") or {}).get("content")
    if not isinstance(c,list): continue
    for it in c:
        if not isinstance(it,dict): continue
        if it.get("type")=="tool_use" and it.get("name")=="AskUserQuestion":
            q=(it.get("input") or {}).get("questions") or []
            calls[it.get("id")]=(q[0].get("header") if q else "?", ts)
        elif it.get("type")=="tool_result" and it.get("tool_use_id") in calls:
            h,call_ts=calls.pop(it.get("tool_use_id"))
            out.append((h,call_ts,ts,sid,cwd))
for h,a,b,sid,cwd in out:
    print("header=%s call=%s answer=%s session=%s cwd=%s" % (h,a,b,sid,cwd))
print("미응답 호출:", len(calls))' "$S"
```

**세 가지를 이 형태로만 얻을 수 있다.**

- **`answer` 가 동의 시각이다.** `call` 은 물어본 시각일 뿐이라 그 값으로 순서를 따지면 안 된다.
  실측(이 세션): 네 건의 간격이 28 분 57 초 · 33 초 · 15 분 15 초 · 16 초였다. 29 분이 벌어지면
  커밋이 그 사이에 들어와 **호출 시각으로는 "동의가 앞섰다" 로 읽히지만 실제 동의는 커밋보다
  늦다** — 아래 문단이 막으려는 시간 역전을 호출 시각이 만들어낸다
- **`session` 과 `cwd` 는 레코드에 있으므로 함께 적는다.** 위 표가 요구하는 값 세 개 중 둘이다
- **`tool_use_id` 로 짝지어야 한다.** 답변 쪽 문자열만 세면 부풀려진다 — 이 세션에서 호출은
  4 건인데 답변 고정 문구는 6 건 잡혔고, 2 건은 내가 그 문구를 인자로 쓴 명령이 기록에 남은
  것이었다. `grep -c '"name":"AskUserQuestion"'` 도 시스템 프롬프트의 도구 정의 문자열까지
  세서 5 를 낸다 (실제 4)

**동의가 그 개정을 담은 커밋보다 앞서는지 확인하라.** 시각을 짐작해 적으면 검증하는 순간
반증된다 — 실측(2026-09-23): 개정에 `16:05` 이라 적었으나 그 내용을 담은 커밋이 15:49:57 이라
시간 역전으로 읽혀 REJECT 가 났다. 실제 동의는 15:49:14 로 커밋보다 43 초 앞섰고 틀린 것은
적힌 시각 하나였다. **검증하면 반증되는 앵커는 앵커가 없는 것과 같다.**

**앵커 부재가 direction 판정을 무너뜨리지 않는다 (v5.3 의 핵심 교정).** v5 는 두 축이 한
필드에 뭉쳐 있어서, 앵커가 없다는 이유만으로 방향까지 `unknown` 이 되었다 — 실측:
*"amendment A-01은 prompt-log 앵커 부재로 unknown 분류, PASS 근거 불가"*. 그 결과 준수 경로가
아무 효력이 없어졌고, 다음 시도에서 **계약 본문 직접 편집**으로 우회가 일어났다. 두 축을 분리하면
`narrowing · unanchored` 는 정상적으로 PASS 근거가 된다 (제약을 강화하는 방향이라 남용 불가).

| direction \ consent | `anchored` | `unanchored` |
| ------ | ------ | ------ |
| `narrowing` | PASS 근거 가능 | **PASS 근거 가능** |
| `relaxing` | PASS 근거 가능 (사용자 재승인 성립) | PASS 근거 **불가** — 표면화 |
| `unknown` | PASS 근거 불가 — 표면화 | PASS 근거 불가 — 표면화 |

- **`relaxing` 의 승인 주체는 사용자뿐이다.** reviewer 확인을 추가 요건으로 두지 않는다 —
  평가자는 계약에 없는 요구를 만들지 않는 것이 원칙이다 (contract-design-guide §Cross-Surface
  Parity item 12 착지 구조).
- 사용자 발언을 인용할 때 로그는 redaction 을 거치므로 인용문은 "verbatim" 이 아니라
  **"redaction 거친 원문"** 이다 — 그렇게 표기하라.
- **`unanchored` 를 감추려고 앵커를 지어내지 마라.** 없으면 `unanchored` 라고 쓰는 것이
  `narrowing` 을 살리는 유일한 길이다.

#### REJECT 를 받고 개정을 고쳐 판정을 뒤집을 때 (2026-09-23 추가)

개정의 앵커가 틀렸다는 이유로 REJECT 를 받았다면, 고친 뒤 재평가를 받을 수 있다. 다만 **뒤집는
근거는 구현자가 쓰지 않은 기록에서 확인돼야 한다.** 개정 문서의 서술만 다듬어 통과시키는 것은
봉인 뒤 계약을 고쳐 판정을 바꾸는 것과 같다.

**판정 기준은 하나다 — 구현자가 사후에 고칠 수 있는가, 그리고 고친 것이 드러나는가.** 기록의 **구조적 값**(시각 · 식별자 ·
해시 · 도구가 찍은 출력)은 고칠 수 없으니 근거가 되고, 그 안에 **사람이 쓴 서술**은 고칠 수
있으니 근거가 못 된다. 같은 파일 안에서도 이 선으로 갈린다.

| 뒤집는 근거 | 인정 | 왜 |
| --- | --- | --- |
| 세션 기록의 시각 · `tool_use` 구조 · 도구가 찍은 출력 | 가능 | 구현자가 고칠 수 없다 |
| git 의 커밋 해시 · 커밋 시각 · diff | 가능 | 고치면 해시가 바뀌어 드러난다 |
| 평가자가 **직접 다시 돌려** 얻은 값 | 가능 | 구현자를 거치지 않는다 |
| **커밋 메시지 본문** | **불가** | git 기록이지만 구현자가 쓴 서술이다 |
| 개정 문서에 새로 쓴 설명·해명 | **불가** | 구현자가 쓴 글이 근거가 된다 |
| 계약·지침의 "실측(…)" 문장 | **불가** | 도구 출력을 구현자가 옮겨 적은 것이다 |
| **아직 원격에 밀어 올리지 않은 커밋** | **불가** | `commit --amend` · 재배치로 갈아도 드러나지 않는다. 밀어 올린 뒤 근거가 된다 |
| QA 피드백 파일 | **불가** | 평가자가 썼지만 구현자가 고칠 수 있는 평범한 레포 파일이다 |
| 계약의 `locked_at` | **불가** | 구현자가 손으로 적은 시각이다. `conditions_digest` 는 다시 계산해 확인되지만 이 값은 기준점이 없다 |

**행 이름을 "누가 썼나" 로 두면 갈린다.** 세션 기록 안의 대부분은 구현자 자신이 한 말이지만
그 **시각과 구조**는 못 고친다. 반대로 커밋 메시지는 git 기록인데 본문은 구현자가 쓴 글이다 —
실측(2026-09-24): 이번 세션의 커밋 메시지 하나가 "불릿 목록 뒤로 이동" 이라 적었으나 실제로는
헤딩 뒤에 불릿이 남아 사실과 달랐다. 교차 진단이 이 경계 흔들림을 짚었다.

평가자는 그 값을 **직접 뽑아** 확인한다. 구현자의 서술을 인용하지 마라. 교차 진단이 독립으로
같은 값을 뽑으면 근거가 한 겹 더 굳는다.

실측(2026-09-23): 개정 A-01 이 동의 시각을 짐작해 적어 REJECT 를 받았고, 고칠 때 세션 기록의
`AskUserQuestion` 쌍을 앵커로 냈다. 평가자와 교차 진단이 각각 그 기록을 직접 파싱해 같은 값을
얻어 APPROVE 로 갔다. 그 사이 **구현 파일은 한 줄도 바뀌지 않았다** — 뒤집힌 것은 근거의
검증 가능성이었다.

### 엔트리 포맷

```markdown
## AM-01 — narrowing
- 대상 조건: AR-02
- 변경: 대상 파일을 `harness/scripts/save-feedback.sh` 1 개로 한정 (원 조건은 `harness/scripts/` 전체)
- 근거 (redaction 거친 원문): "피드백 스크립트만 손대고 나머지는 다른 에이전트가 한다"
- 앵커: 2026-07-28T10:14:02+09:00 · session=8a9c2ebc · cwd=/Users/jackson/Hub/10_Dev/claude-plugins
```

사이드카 파일은 계약 파서 대상이 아니므로 `##` 헤더 이름에 제약이 없다. 다만 위 5 개 항목
(대상 조건 · 변경 · 근거 · 앵커 · 헤더의 유형)은 전부 채운다. 앵커를 붙일 수 없는 구두 합의는
amendment 로 인정하지 않는다 — 계약 조건과 동일하게, 평가 시점에 읽을 대상이 없으면 판정 불가다.

**개정 번호는 파일 안에서 이어 붙인다 (v5.7 추가).** 같은 개정 파일의 다음 항목은 마지막 번호 다음 번호(`AM-03` 뒤는
`AM-04`)를 쓴다. 같은 번호를 두 번 쓰지 않는다 — 앞 항목을 고칠 때도 번호를 다시 쓰지 말고 새 번호로 더한다. 평가자
리포트와 넘김 기록이 번호로 항목을 가리킨다.

## 복잡도별 조건 수 가이드

조건 수는 **기능 조건**만 센다 (v5.5 개정). 기능 조건은 조건 줄에서 자동 포함 여섯 줄(`재사용-01` · `재사용-02` ·
`진단-01`~`진단-04`), `## Anti-patterns` 절의 줄, `N/A (사유)` 줄을 뺀 나머지다. 옛 표는 전체 조건 줄을 셌는데, 그러면
이 레포(카테고리 4 개)에서 가장 작은 계약도 카테고리마다 한 줄 · 금지 패턴 한 줄 · 자동 포함 여섯 줄로 11 줄이라
단순 작업의 「4-6 개」를 지킬 수 없었다. 실측(2026-09-19): 한 줄 훅 수정이 무거운 계약 · QA 절차에 묻혔다.

| 복잡도 | 기능 조건 수 |
| ------ | ------ |
| 단순 | 1~3 |
| 중간 | 4~8 |
| 복잡 | 9~20 |

- 수는 레포 내부 정책이다. 외부 근거는 조건을 짧게, 한 조건에 한 규칙만 재라고 권할 뿐 개수를 주지 않는다
  ([Gherkin Best Practices](https://github.com/andredesousa/gherkin-best-practices))
- 복잡도는 파일 수가 아니라 SKILL.md Step 1 의 4 축 표로 판정한다. 20 을 넘기면 스프린트를 나눌지 먼저 본다
- 세는 명령은 SKILL.md Step 6.2 의 두 번째 명령이다 (같은 식):

```bash
awk '/^## /{s=$(0)} /^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}/{ if (s=="## Anti-patterns") next; if ($(0) ~ /^- \[[ x]\] (RE-0[12]|DG-0[1-4]|재사용-0[12]|진단-0[1-4]):/) next; if ($(0) ~ /: N\/A \(/) next; n++ } END{print n+0}' "$CF"
```

## 스키마 버전

현재: **v5.8** (2026-10-09)

변경 이력:

- **v5.8 (2026-10-09)** — **하네스 저장소 모양.** `.harness` 가 하네스 저장소(`HARNESS_STORE`)의 프로젝트 폴더로 가는
  심볼릭 링크여도 봉인 커밋 · 봉인 대조가 돈다 — 깃 명령은 계약 폴더로 들어가 파일 이름으로 부르고(절대경로는
  `outside repository`, 프로젝트에서는 `beyond a symbolic link`), 커밋이 실패하면 직전 커밋을 세지 않고 `BLOCKED`.
  계약 폴더를 뒤지는 `find` 는 `-H`. 봉인 대조의 산문 변경 거르기가 더한 목록 줄(`+- …`)까지 버리던 결함을 고쳤다.
- **v5.7 (2026-09-26)** — **§측정 관례** 새 절(두 판 풀기 `with_two` · 줄 번호 `line_of` · 넘김 목록 `경로:줄` · 측정
  묶음 넘기기 · 검사기가 돌았다는 줄 · 「바꾸지 않는다」 구간의 더한 줄 · 풀어 둔 판의 `validate-doc-contracts.py`).
  조건 패턴 셋 — 산출물이 검사인 조건(평가 가이드 ①~④ 의 계약 측 짝) · 기존 동작 유지 조건 · 페이지 맞추기 계약.
  `.harness/` 범위 조건에 `dirty_except_status`, 서명으로 가르는 측정은 한 정의, 셸 이식성에 `comm` 앞 `LC_ALL=C sort`,
  인자 매트릭스에 FAIL 칸, Diagnostics 에 `<!-- AUTO:* -->` 블록 안 · 밖, 측정 도구의 판과 설치 명령, 개정 번호 이어 붙이기.
- **v5.6 (2026-09-26)** — 조건 아래 들여쓴 줄을 잠그는 선택 필드 `measurement_digest` 와 `verify_measurement`
  (§계약 봉인 > 측정 줄 봉인). 이 줄은 v5.7 에서 뒤늦게 채웠다.
- **v5.5 (2026-09-24)** — **양성 대조**(2026-09-19 추가분의 번호를 확정) · **알려진 답 대조** 두 패턴을 조건 패턴에
  올린다. **면제는 기대값에만** — 재는 명령의 준비 단계(경로 · `command -v` · 도구를 숨기는 전제 · 임시 사본)는 봉인
  전에 돌린다. **조건 수는 기능 조건만** 센다 — 자동 포함 여섯 줄 · 금지 패턴 · `N/A` 줄을 빼고 단순 1~3 · 중간 4~8 ·
  복잡 9~20. **Diff-Scope 상태 전제** — 커밋 뒤 빈 출력이 되는 working tree · `--cached` · `--porcelain` 대신 커밋
  구간. **여러 주체가 한 가지에 커밋할 때** 서명 줄 `mine` 과 반대 방향 확인 `unsigned_on`. **검사 스크립트는 이
  스프린트 몫의 줄로 한정**(새 태그 없이 `측정-환경-오염`). zsh 배열 첨자, 시각 필드는 `date` 출력.
- **v5.4 (2026-09-08)** — **커밋 구간 상한에서 `HEAD` 금지.** 실측 `mcp-dynamic-pull-collision`
  (같은 결함 2 이터레이션 연속): SC-02 가 `<base>..HEAD` 로 재는 바람에, 봉인 이후 병합된 무관한
  버그 수정이 화이트리스트 밖 파일을 건드리자 스프린트가 자기가 만들지 않은 변경 때문에 FAIL 했다.
  상한은 스프린트가 소유한 ref (머지 커밋 또는 브랜치 tip) 여야 하고, 계약이 그 해석 명령을
  적는다. Diff-Scope 표준형이 4 요소 → 5 요소가 된다. **미실측 오라클 봉인 금지.** 실측 `mcp-dynamic-pull-collision`:
  RS-01 이 «`totalTools` 가 `0`» 을 BEFORE 오라클로 잠갔으나 그 값은 작성 시점에 측정된 적이
  없었고, 결함이 내는 실제 값은 `37` 이었다. 원 조건의 PASS 집합이 공집합이 되어 개정이 유일한
  출구가 됐고, 그 개정은 집합 비교상 필연적으로 `relaxing` 이라 사용자 승인을 강제했다 —
  잘못 쓰인 계약 한 줄이 사용자 시간을 소비하는 구조다. 값을 고정하는 조건은 봉인 전에 1 회
  실측하고, 미실측이면 `[미실측]` 표기 후 봉인을 보류한다 (구현이 만들어 낼 값은 면제).

- **v5.3 (2026-08-13)** — write-once 를 서술에서 **결정론적 봉인(E3)** 으로 승급 + 조건 패턴 3 종 추가.
  **계약 봉인** (`conditions_digest` · `locked_at` 선택 필드 · 조건 체크박스 줄만 정규화 해시 ·
  체크박스 토글과 서술 편집은 `SEAL_OK` · 조건 문구 변조와 조건 추가·삭제는 `SEAL_BROKEN` ·
  부재는 `SEAL_ABSENT` 경고이지 실패 아님) — 직전 사이클이 도입한 amendment 사이드카만으로는
  2026-08-11 REJECT (*"계약 write-once 위반 — 생성자가 자신이 만든 산출물을 사후에 허용하려 계약
  AR-04 조건 문구를 직접 편집(5→7 경로)"*) 를 막지 못했다. 근본원인은 3 개였다 — 규칙이 **읽기 측
  문서에만** 존재 (쓰기 측 grep 0 건) · 준수 경로의 기대 보상이 위반 경로보다 낮음 · **위반을 재는
  오라클 부재**. 실측 하위호환: 기존 계약 109 개 전부 `SEAL_ABSENT` · `SEAL_BROKEN` 0 (zsh·bash 동일).
  **amendment direction × consent 2 축 분리** — v5 는 두 축이 한 필드에 뭉쳐 있어 앵커 부재만으로
  방향 판정까지 `unknown` 으로 붕괴했고 (실측: *"amendment A-01은 prompt-log 앵커 부재로 unknown
  분류, PASS 근거 불가"*) 그 결과 준수 경로가 무력화됐다. 이제 `narrowing · unanchored` 는 PASS
  근거가 되고, 집합형 조건의 direction 은 `comm` 집합 비교로 **계산**한다 (3→5 경로 = `relaxing`).
  **측정 커버리지 표기 + 검출기(E2)** — improvement *"[AR-04] 계약-측정-불일치"* 대응. blocking
  게이트가 아니다: 실측 오탐률(계약 109 개 · enumerated 조건 114 개 · 나이브 76 건 / 좁힌 형태
  29 건) 때문에 "검출기 + 해소 기록" 으로 착지했다. **인자 매트릭스** — 조합 케이스 수 수기 오류
  (`3 x 6 = 18 중 15 만 재현` · `16 종 중 2 종만 검증`) 와 variant 축 값 중복 (`UI-04`) 을 같은
  패턴으로 처리. **음성 대조** — `ER-02` 의 mutation test 확정 결함(가드를 삭제해도 테스트 통과)
  대응. 테스트 통과를 요구하는 조건에만 적용. **조건 작성 preflight** — QA 모호성 태그 6 종을
  작성 단계 자문 목록으로 되먹임.
- **v5.2 (2026-07-28)** — v5.1 을 실행 기반으로 재검증해 남은 결함 봉합.
  **`CONTRACT_ROOT` 탐색 기준 개정** (조상 체인에서 **먼저 만나는 `.harness/` 에서 멈춘다** ·
  기준이 `project.yaml` 이 아니라 디렉토리 자체 · `project.yaml` 이 없으면 그 디렉토리를 쓰되
  `contract_root_unconfigured: true` 경고 + `/harness init` 안내 · 부재만으로 BLOCKED 금지) —
  v5.1 기준으로는 `project.yaml` 없는 `.harness/` 를 건너뛰어 **자기 계약을 가진 `apps/app_kiosk`
  대신 조상 `apps/` 의 다른 계약을 경고 없이 채점**했고 (실측 sha256 `e1a45c8b…` vs
  `ac9cd299…`), 반대로 계약이 실재하는 배포본 3 곳 (`flutter_playwright` · `purchase-bot` ·
  `_sandbox/flutter_colorpicker`) 은 `CONTRACT_ROOT` 가 빈 문자열이 되어 "계약이 존재하지
  않습니다" 라는 **틀린 사유로 BLOCKED** 됐다. **active 열거 grep 의 따옴표 대응**
  (`grep -lE "^status:[[:space:]]*[\"']?active"`) — v5.1 패턴은 `status: "active"` 를 놓쳐
  active 를 0 개로 세었고, `harness/evals/test-fixtures/README.md` 의 사전 점검 패턴과도
  어긋나 있었다. 두 곳의 패턴을 동일하게 맞춘다.
- **v5.1 (2026-07-28)** — v5 회귀 봉합 (적대적 검증 blocking 5 · major 6 대응).
  **ladder 3.5 레거시 브릿지** (active 0 개일 때만 · 3.5-a 레거시 plain `sprint-contract.md` 우선 ·
  3.5-b plain 이 없고 레거시가 정확히 1 개면 그것 · 둘 다 아니면 BLOCKED · 선택 시
  `legacy_contract_used: true` 경고) — v5 의 레거시 제외 규칙만 적용하면 실측 CONTRACT_ROOT 13 개 중
  12 개가 0-active BLOCKED 가 되어, plain 계약을 조건 없이 읽던 v5 이전 대비 명백한 회귀였다
  (브릿지 적용 후 실측: ladder 3 1 개 · 3.5-a 12 개 · BLOCKED 0). **`status: done` 전환 주체 명시**
  (qa-evaluator 가 APPROVE 직후 전환 · REJECT/BLOCKED 면 `active` 유지 · `status: active` 명시분만
  전환하고 레거시에는 필드를 새로 쓰지 않음 · 전환 실패는 verdict 를 무효화하지 않음 · 아카이브
  사본은 sprint-contract 담당). **frontmatter 값 따옴표 규약** (`slug`/`status`/`owner_session` 은
  writer 가 따옴표 없이 쓰고 reader 는 있든 없든 벗겨서 비교 — v5 에서 writer 가 `"..."` 로 쓰고
  reader awk 가 벗기지 않아 ladder 2 단계가 상시 불성립이었다). **셸 이식성 규약** (사용자 기본 셸
  zsh 의 `nomatch` 로 매치 0 인 글로브가 명령을 죽이므로 파일 열거는 글로빙 대신 `find` —
  `harness/skills/harness-kaizen/scripts/trigger-check.sh` 선례). **슬러그 재사용 우선** (이어작업은
  기존 `slug`/파일명 접미를 재사용 · 비ASCII 문자가 제거되어 정보를 잃은 슬러그는 자동 채택 금지).
- **v5 (2026-07-28)** — 병렬 스프린트 안전성. 계약/피드백/amendment 3 종의 **접미형 경로**
  (`sprint-{contract,feedback,amendments}-<slug>.md`) 정식화 + plain 모드 병존 유지, 슬러그 규칙
  (`^[a-z0-9][a-z0-9-]{0,47}$`), frontmatter `slug` / `status` / `owner_session` 3 필드 추가,
  **status 해석 규칙** (`status: active` 명시분만 active · 필드 없거나 frontmatter 자체가 없으면
  레거시로 active 제외 — 배포본 접미형 계약 40 개 전부 `status` 미보유라 이 규칙이 없으면 영구
  BLOCKED), amendment 사이드카 규약 (유형 narrowing/relaxing/unknown · relaxing·unknown 은 PASS
  근거 불가 · 계약 본문 `##` 섹션 추가 금지 · prompt-log 앵커 필수), `CONTRACT_ROOT` 는 "가장 가까운
  조상" 단일 규칙임을 명문화 (중첩 배포본 4 개 보호 — 다중 후보를 BLOCKED 로 처리하지 않는다).
- **v4 (2026-07-27)** — 허용 섹션 헤더 2 계층 분류 (조건 섹션 parsed / 서술 섹션 non-parsed) 와 저장 직후 결정론적 검사, `CONTRACT_ROOT` 기준 경로 해석, Counterpart 조건 (producer/consumer 분리 · `[exact, enumerated]` 필수), Diff-Scope Oracle 표준형 4 요소, 증거 아티팩트 경로 명시 의무. Phase 1 §3.7 enforcement 등급 사다리를 계약 레이어에 적용하여 재발 규칙 4 건을 승급.
- **v3 (2026-04-24)** — 검증 수단 인라인 명시 필수, MCP/외부 도구 의존 조건의 3 단계 fallback 규칙, `[미검증]` 마커 및 수용 임계 (1 건 허용 / 2 건 이상 REJECT) 명문화, Sibling Consistency 조건 enumerated 필수. Phase 1 (skill/agent-design-guide) Cross-Surface Parity 원칙을 계약 레이어에 전수.
- **v2 (2026-04-11)** — 조건 구체성 태그 (`[exact]` / `[structural]` / `[goal]`) 와 aggregation mode (`enumerated` / `collective`) 필수화. 숫자 레벨 태그 금지 명시.
- **v1** — 초기 스키마.
