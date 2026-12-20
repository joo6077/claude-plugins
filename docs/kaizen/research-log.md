---
title: Kaizen Research Log
version: 1.6.0
last_updated: 2026-09-25
---

<!-- markdownlint-disable-next-line MD025 -->
# Kaizen Research Log

## [2026-09-24] — 카이젠 사이클 (Phase 1 ~ 4 · 12 · 13 · 14 · 17 · Final)

이 항목의 외부 근거는 Phase 마다 오케스트레이터가 미리 고정한 근거 파일(`.harness/.meta/evidence/phase{N}.md`)뿐이다. Phase 는 새로 조회하지 않았고, 아래 URL 은 전부 그 파일과
Phase notes(`.harness/.meta/kaizen-0924/phase{N}-notes.md`)에 있다. 킷 전용 연구 기록이 따로 있는 Phase(5 · 6 · 7 · 8 · 9 · 10 · 11 · 15 · 16)는 그 파일에 적었다 —
`docs/kaizen/flutter-research-log.md` · `docs/design/research-log.md` · `docs/{backend,infra,rust,react,planning,tone,api}/research-log.md`.

### Phase 1 — 설계 가이드 (2026-09-24 사이클)

skill-design-guide · agent-design-guide 판을 올렸다. 근거:
[Skill Authoring Best Practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices.md) (검증기 실행 → 고침 → 재실행, 500 줄 미만은 최적 성능 권고),
[Create custom subagents](https://code.claude.com/docs/en/sub-agents.md) (2026-09-22 수정본 — frontmatter 18 종, `initialPrompt` 범위, 내장 Explore 모델 상속, 세션 전체 스폰 수 상한 없음),
[skill-creator SKILL.md](https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md) (`expected_output`, 500 줄은 ideal),
[Claude Code v2.1.281](https://github.com/anthropics/claude-code/releases/tag/v2.1.281) (2026-09-23 게시),
[zsh 매뉴얼 — Array Subscripts](https://zsh.sourceforge.io/Doc/Release/Parameters.html#Array-Subscripts) (기본 zsh 배열은 1 부터, `KSH_ARRAYS` 예외).
근거 파일이 밝힌 한계 — 「우회 1 개 이상 의무」 의 공식 문구는 없다, 「2~3 줄」 은 레포 관례, 세션 누적 상한이 없어진 릴리스는 특정 못 함.

### Phase 2 — contract (2026-09-24 사이클)

contract-schema v5.5 · contract-design-guide v5.1. 근거:
[POSIX.1-2024 `command`](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/command.html) (`command -v` 는 못 찾으면 출력 없이 0 보다 큰 종료 코드, 셸 내장 · 함수도 보고),
[zsh Array Parameters](https://zsh.sourceforge.io/Doc/Release/Parameters.html#Array-Parameters) · [GNU Bash Arrays](https://www.gnu.org/software/bash/manual/html_node/Arrays.html) (zsh 일반 배열은 기본 옵션에서 1 부터, bash 는 0 부터),
[Gherkin Best Practices](https://github.com/andredesousa/gherkin-best-practices) (조건을 짧게, 한 조건에 한 규칙 — 개수는 주지 않는다),
[GNU Coreutils `date`](https://www.gnu.org/software/coreutils/manual/html_node/date-invocation.html).
근거 파일이 밝힌 한계 — 기능 조건 1~3 · 4~8 · 9~20 은 레포 내부 정책, 「사용자가 할 일」 끝맺음과 도구 없는 세션의 멈춤은 직접 근거 없음, 알려진 답 입력 2~3 줄은 레포 관례.

### Phase 3 — evaluator (2026-09-24 사이클)

qa-evaluation-guide v5.1. 트리거 orchestrator-phase-3. 피드백: 글로벌 평가 피드백 최근 30 건(APPROVE 26 · REJECT 4) + `grep` 으로 찾은 네 건. 근거:
[MITRE CWE-20](https://cwe.mitre.org/data/definitions/20.html) (빠진 입력 · 남는 입력까지 관련 속성 전부 검사),
[MITRE CWE-754](https://cwe.mitre.org/data/definitions/754.html) (예외 조건 하나를 잘못 다뤄 예상 밖 상태),
[pytest Exit Codes](https://docs.pytest.org/en/stable/reference/exit-codes.html) (수집 0 건은 종료 코드 5),
[zsh Parameter Expansion](https://zsh.sourceforge.io/Doc/Release/Expansion.html) (`SH_WORD_SPLIT` 이 꺼진 기본값),
[git diff](https://git-scm.com/docs/git-diff) (`--name-status` 의 `D` — 삭제 열거),
[CheckEval](https://arxiv.org/abs/2403.18771) (판정을 추적 가능한 yes/no 로).
근거 파일이 밝힌 한계 — 사본 절차 셋을 그대로 규정한 1 차 출처는 없다(레포 규칙으로 옮긴 추론), 모든 칸을 읽어야 안전한 검사는 실패로 닫는 쪽이 옳을 수 있다.

### Phase 4 — harness (2026-09-24 사이클)

harness-kaizen. 트리거 orchestrator-phase-4. 근거:
[git commit](https://git-scm.com/docs/git-commit) (`--only` 는 지정한 경로의 작업 폴더 내용을 싣는다),
[git worktree](https://git-scm.com/docs/git-worktree) (워크트리마다 `HEAD` 와 목록을 따로 둔다),
[git merge-base](https://git-scm.com/docs/git-merge-base) (분기점이지 기준 가지의 지금 상태가 아니다),
[Claude Code Subagents](https://code.claude.com/docs/en/sub-agents) (`isolation: worktree` 는 기본 가지에서 만든다),
[Claude Code Skills](https://code.claude.com/docs/en/skills) (`argument-hint` 는 자동 완성 힌트),
[Claude Code Hooks](https://code.claude.com/docs/en/hooks) (`PreToolUse` 는 exit 2 로 막는다).
근거 파일이 밝힌 한계 — 피드백 초안과 최종본을 가르는 외부 표준은 없다, `-o` 는 누가 고쳤는지 판정하지 않는다, 범위 선언 자리는 열린 선택이었다(계약 안 블록을 골랐다).

### Phase 12 — reflect-kit (2026-09-24 사이클)

처리 배정표 Phase 12 행 셋(`reflect-collector:P3` · `P4` · `P5`). P3 을 고치다 대체 경로가 원시 로그를 더럽힌 것(분석기 표식)을 새로 찾았다. 근거:
[Codex non-interactive mode](https://developers.openai.com/codex/noninteractive) · [Codex CLI v0.156.1](https://github.com/openai/codex/releases/tag/rust-v0.156.1) ·
[Claude Code model configuration](https://code.claude.com/docs/en/model-config) · [Claude Code CLI reference](https://code.claude.com/docs/en/cli-reference) ·
[headless mode](https://code.claude.com/docs/en/headless) · [git-rev-parse](https://git-scm.com/docs/git-rev-parse) · [Reflexion](https://arxiv.org/abs/2303.11366).

### Phase 13 — bambu-kit (2026-09-24 사이클)

MakerWorld JSON 주소 셋은 공식 문서가 없어 `[관측 2026-09-24]` 로 적었다:
[design](https://makerworld.com/api/v1/design-service/design/1186414) ·
[instances](https://api.bambulab.com/v1/design-service/design/1186414/instances) ·
[commentandrating](https://api.bambulab.com/v1/comment-service/commentandrating?designId=1186414&offset=0&limit=100).
가짜 3mf 의 최소 구조는 [3MF Core 1.4.0](https://github.com/3MFConsortium/spec_core/blob/1.4.0/3MF%20Core%20Specification.md) 을 따랐다.
근거 파일이 밝힌 한계 — 403 에서 기다리지 말라는 공식 지침은 없다(킷의 운영 규칙으로 적었다), 두 댓글 수가 무엇을 세는지 근거가 없다.

### Phase 14 — onboarding-kit (2026-09-24 사이클)

막는 요구 세 칸의 근거: Cloud Messaging 은 실제 Apple 기기를 요구한다(<https://firebase.google.com/docs/ios/setup>).
Push notifications 는 무료 계정 열에 없고(<https://developer.apple.com/help/account/reference/supported-capabilities-ios>), 일반 개발과 개인 기기 시험은 멤버십 없이 된다
(<https://developer.apple.com/help/account/membership/programs-overview>). 개발 환경에서 기기 토큰으로 시험 발송이 된다
(<https://developer.apple.com/documentation/usernotifications/testing-notifications-using-the-push-notification-console>).
CI 우분투 이미지에 zsh 가 없다는 근거는 <https://github.com/actions/runner-images> 다.

### Phase 17 — howto-kit (2026-09-24 사이클)

셸 함수는 `find` 가 새로 띄운 셸로 넘어가지 않는다([ShellCheck SC2033](https://www.shellcheck.net/wiki/SC2033),
[POSIX Shell Command Language](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html) · [POSIX find](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/find.html)).
`export -f` 는 bash 기능이라([bash(1)](https://man7.org/linux/man-pages/man1/bash.1.html)) dash · zsh 자식에게 안 넘어간다([zsh Functions](https://zsh.sourceforge.io/Doc/Release/Functions.html)).
`${CLAUDE_PLUGIN_ROOT}` 는 플러그인 스킬 본문에서 글자로 치환되고 환경 변수로는 훅 · 보조 서버에만 간다
([Claude Code skills](https://code.claude.com/docs/en/skills) · [Plugins reference](https://code.claude.com/docs/en/plugins-reference)).
CI 우분투 이미지에 zsh 가 없고 `sh` 가 dash 인 것은 [runner-images Ubuntu 24.04](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md) 로 확인했다.

### Final — kaizen-0924-f1-harness-followups (2026-09-24 사이클)

입력: 교차 진단 P1 ~ P17 · final-todo · Phase notes 열일곱 · Codex 독립 검토 r1 7 건 · REVIEW 검토 두 회차. 외부 근거는 사이클 근거 파일에서만 옮겼다 — 서브에이전트 동시 20 상한이
ultracode 에 없다 · `initialPrompt` 가 플러그인 서브에이전트에서 무시된다 · 배치 우선순위 1 위가 managed settings 다([Claude Code sub-agents](https://code.claude.com/docs/en/sub-agents.md),
`.harness/.meta/evidence/phase1.md` · `phase4.md`). 나머지는 저장소 안 실측 — 킷 Phase 동시 5 · 4 개에서 과부하 오류 529, api-verify 의 종료 코드 3, reflect-kit `project_root` 규칙.

### Final — kaizen-0924-f1-kit-followups (2026-09-24 사이클)

입력: 교차 진단 P5 ~ P17 · final-todo · Phase notes · Codex 독립 검토 r2 8 건 · r3 6 건 · REVIEW 검토 두 회차. 외부 근거는 사이클 근거 파일에서만 옮겼다 — Firebase Apple 셋업의 실제 Apple 기기 요구
(<https://firebase.google.com/docs/ios/setup>, `phase14.md`), Vite `strictPort`(<https://vite.dev/config/server-options.html#server-port>, `phase10.md`),
RFC 8785 정정 7920 의 `-0`(<https://www.rfc-editor.org/errata/rfc8785>, `phase16.md`). 나머지는 저장소 안 실측 — backend 다섯 필드는 `docs/api/contract/error-status-contracts.md` §2,
build_runner 2.7.0 동작은 설치본 CHANGELOG.

## [2026-09-21] — contract-kaizen (수동) — 인자 치환 안전 · N/A 경로 · 봉인 전 교차 진단 · 양성 대조

### 데이터 소스 (Triage)

- **실측 결함 (A)** — 스킬 본문의 `$` + 숫자가 호출 인자로 치환된다 (공식: <https://code.claude.com/docs/en/skills>).
  `sprint-contract` 를 인자와 함께 부른 3 회 모두 `read_fm` 의 awk 와 6.5 게이트 스니펫이 깨진 채 로드됐고
  (`fm && 전역 ~ k`), 인자 없이 부른 4 번째 회차만 멀쩡했다. 레포 전체 SKILL.md 6 개에 23 곳.
- **계약 피드백 최근 10 건 (B)** — 교차 진단 메모에 `RE-01` 5 · `RE-02` 4 · `DG-03` 4 · `AP-01` 3 회가
  "아무것도 재지 않는 조건" 으로 지적됐다. 자기진단 `untestable_conditions: true` 가 10 건 중 8 건.
- **(D)** `l3-miss` 회귀 검사는 2026-03-31 생성 이후 대상 파일 21 판 전부에서 0 건이었다. contract-kaizen
  회귀 시험에도 죽은 검사가 2 개 더 있었다 (`ambiguous-conditions` 의 SKILL.md 검사 · `category-bias`).

### 조회로 정정된 사실

- `$N` 은 **그 자리에 인자가 있을 때만** 치환된다 — 인자 없는 호출이 멀쩡했던 이유. 이스케이프는 역슬래시
  하나(`\$1`)이고, `$` 뒤가 숫자가 아니면 치환 대상이 아니다.
- **`$(0)` 은 awk 전용이다.** 순수 bash 에서는 명령 치환이라 `0: command not found` 로 깨진다 (실행 확인).
  초안 v1 은 5 개 킷을 한 규칙으로 묶었는데, 봉인 전 교차 진단이 `infra-test:265`(순수 bash)를 잡아냈다.

### 기계 검출기 보류 (실측 근거)

0 이 기대값인 조건을 자동 경보하는 검출기 3 변종을 이 레포 계약 **56 개**에 돌렸다 — 나이브 54/56 계약,
"대조" 절 제외형 53/56 (경보 259 건), `grep -c` 한정형 29/56 (경보 52 건)인데 셋째는 정작 동기가 된 조건
(`hook error` 0 건)을 놓쳤다. 전건 경보이거나 핵심을 놓치므로 **검출기 대신 작성 시점 패턴 + 평가자 규칙**으로 막는다.

### DEFERRED

- `8 카테고리 / V1~V8` 표기가 남은 문서 18 곳(각 킷 kaizen 스킬 · README · CLAUDE.md 등) → 이번 스프린트의
  변경 허용 경로 16 개 밖이라 harness-kaizen 및 각 킷 카이젠으로 넘긴다
- agent-design-guide 의 `Agent(agent_type)` 서브에이전트 예외 · skill-design-guide 마스터 대응 표 15 번 등록 → harness-kaizen
- `save-feedback.sh` 가 워크트리에서 `CONTRACT_ROOT` 를 `PWD` 기준으로 잘못 계산 (이번 세션 2 회 관측) → harness-kaizen

## [2026-09-19] — evaluator-kaizen (수동) — 0 건 측정의 양성 대조 · 7단계 교차 진단 실행 경로

<!-- markdownlint-disable-next-line MD024 -->
### 데이터 소스 (Triage)

- **실측 결함 1건** — 같은 날 `qa-pending-stop-hook` 스프린트에서 qa-evaluator 가 DG-04("세션 기록에 `hook error` 0건")를
  통과시켰다. 그 문자열은 세션 기록 형식에 없어 항상 0 이었다. 뒤이은 계약 교차 진단이 사후에 잡았다.
- **글로벌 evaluator 피드백 420건** — 최근 10건 APPROVE 8 · REJECT 2(80%), 최근 30건 18 · 12.
  이번 개선은 기준을 조이는 방향이라 편향 점검(APPROVE 90% 초과 시 완화 금지)에 걸리지 않는다.
- **최근 60건 중 34건이 "교차 진단 못 함"** 을 적었다. 그런데 `cross_diagnosis_by` 는 44건이 `sprint-contract` 였다 —
  하지 않은 교차 진단을 한 것처럼 적은 기록이 섞였다. 값은 7종으로 흩어졌다.
- L3 샘플링 태그: 최근 10건 중 0건. 샘플링을 전수라고 주장한 흔적은 찾지 못했다.

### 외부 리서치 출처 (Codex 조사 `r2` · `r3`, 인용 주소는 curl 200 재확인)

- 빈 검사 판별: [GNU grep Exit Status](https://www.gnu.org/software/grep/manual/grep.html) (매치 없음 1 · 오류 2) ·
  [pytest exit codes](https://docs.pytest.org/en/stable/reference/exit-codes.html) (수집 0 건 = 5) ·
  [Xu & Wu 2026, arXiv 2607.28871](https://arxiv.org/abs/2607.28871) (통과 증거 46.0% 가 버그를 구별 못 함) ·
  [Zhang et al. 2026, arXiv 2606.11686](https://arxiv.org/abs/2606.11686) (반응 없는 검사에 점수를 주지 않음)
- 서브에이전트 중첩: [Create custom subagents](https://code.claude.com/docs/en/sub-agents) — 기본 3층까지 스폰 가능(v2.1.219+),
  `tools` 에서 `Agent` 를 빼면 막힌다. **`Agent(agent_type)` 허용 목록은 `claude --agent` 메인 스레드에만 적용되고
  서브에이전트 정의에서는 괄호 안이 무시된다.**
- EICAR 시험 파일 페이지는 조사 중 한때 503 · 타임아웃이 나서 인용에서 뺐다.

<!-- markdownlint-disable-next-line MD024 -->
### 조회로 정정된 사실

- qa-evaluator 7단계는 첫 커밋부터 도구 목록(`Read, Grep, Glob, Bash`)으로는 실행할 수 없는 절차였다. 2026-08-13
  Phase 1 에서 agent-design-guide 는 "중첩 허용" 으로 정정됐지만 이 에이전트에는 반영되지 않았다.
- agent-design-guide 247~262줄은 `Agent(agent_type)` 를 서브에이전트 정의에도 먹히는 화이트리스트처럼 적었다 —
  공식 문서와 다르다 (적용 전 초안 검토에서 옛 평가자가 원문으로 잡음).

<!-- markdownlint-disable-next-line MD024 -->
### DEFERRED

- agent-design-guide 의 `Agent(agent_type)` 서브에이전트 예외 명시 · skill-design-guide 마스터 대응 표 15번 등록 → harness-kaizen
- 계약 쪽 "0 기대 조건의 `양성 대조:` 절" → contract-kaizen (이어서 실행)
- 운영 경로(설치본 서브에이전트로 불린 평가자)의 7단계 실제 동작 → 배포 뒤 첫 QA 의 `cross_diagnosis_by` 로 확인

## [2026-08-13] — 사실 정정 사이클 (14/14 CHANGED)

### 데이터 소스 (Step 0)

- **`/insights` 2026-08-13** (`~/.claude/usage-data/report.html`, 2026-08-13T08:33:57 · VERY FRESH 0.1h) —
  62일 / 81 세션 중 71 분석 / 1,551 메시지 / 241 커밋.
  Friction #1~#3 은 직전 사이클(2026-07-27)에 이미 승격된 주제였고, 관측 윈도(2026-06-12~08-12)가
  그 수정 착지일(2026-07-28) 이전을 대부분 포함한다 → §0 재승격 금지 판정.
  유효 신호는 **신규 델타 D1~D5** 로 한정: D1 3D 프린팅 실측 실패 3종(곡면 계단현상 · voronoi
  스트링잉 · 바닥 박리) · D2 디자인 탐색의 축 미고정 + 산출물 개수 미상한 · D3 사용자 버그
  리포트에 자기 테스트 증거로 반박 · D4 TOCTOU 를 SQL 술어로 해소 · D5 성능 조사에서 환경 먼저 배제.
- **글로벌 evaluator 피드백 279건** (APPROVE 166 / REJECT 110 / UNKNOWN 3).
  canonical 귀속은 fit-pal 149 · claude-plugins 122 · flutter_playwright 6 · 기타 2.
  이 중 **2026-08-11~12 REJECT** 를 §0 다음 우선순위 신호로 썼다.
- **2026-08 reflection 태그** — `skipped-required-api-doc-check` 30 ·
  `edit-before-read` 27 + `edited-before-read` 4.
- **reflections 로그 전량 실측**(Phase 12) — 4,691 엔트리 / 원시 distinct 2,639 / 클러스터 2,578 ·
  singleton 2,279(**singleton_share 0.884**) · `fold_ratio` 1.02.
- `sync-orchestrator.py --check-only` exit 0 (Step 0.5, drift 없음 · 10 plugins).
- Step 0.6 신호 농도: HIGH 8(1·2·3·5·6·9·12·13) / MED 2(4·7) / LOW 4(8·10·11·14).
  LOW 4 제외를 제안했으나 사용자가 전체 14 Phase 를 선택.

### 외부 근거 확보 방식 (이번 사이클에 바뀐 것)

각 Phase 서브에이전트가 실행 중에 직접 웹을 조회하던 방식을 버렸다. 오케스트레이터가 **codex 를
foreground 로 11회** 호출해 근거를 먼저 확보하고, Phase 별로 `.harness/.meta/evidence/phase1~14.md`
**14종**에 원문 인용과 URL 을 고정한 뒤, 서브에이전트는 **그 파일만** 읽게 했다
(evidence frontmatter 에 "추가 외부 조회 금지 · 여기 없는 URL·수치를 지어내지 마라" 명시).

이유는 두 가지다. 백그라운드로 도는 Phase 는 네트워크 조회가 불안정하고, 무엇보다 근거를 파일로
고정해야 QA 가 "출처가 evidence 에 있는가" 를 결정론적으로 잴 수 있다. 실제로 배치 A(Phase 8·9·10)는
QA REJECT 0회로 통과했다. Phase 13 은 외부 조회 0회로 evidence 만 읽고 사실 정정 3건을 냈다.

### 외부 리서치 출처 (Phase 별 — `.harness/.meta/evidence/phase*.md`)

- **Phase 1**: code.claude.com sub-agents(중첩 3층 · frontmatter 15 필드 원문) ·
  platform.claude.com agent-skills best-practices · anthropics/skills skill-creator ·
  anthropic.com/research/trustworthy-agents · openai-agents-js guardrails ·
  arXiv 2606.09863 · 2607.07405 · 2605.29442 · ASQ design-of-experiments ·
  ResearchGate 358854029(item constraints on designer ideation)
- **Phase 2**: arXiv 2412.05579(LLMs-as-Judges) · 2506.13639 · NIST combinatorial coverage
  measurement + ACTS FAQ · IEEE 830 · ISO/IEC/IEEE 29148 · NASA requirements verification matrix ·
  Berry ambiguity in RS · gherkin-best-practices
- **Phase 3**: arXiv 2403.18771(**CheckEval** — decomposed binary Q, agreement +0.45) ·
  2506.22316(scoring bias — 오인용 정정 대상) · 2410.02736 · 2502.01534 · 2506.09038 ·
  2404.10960 · 2406.07791 · 2410.21819 · 1705.08500 · Just et al. FSE 2014 mutation
  effectiveness · Google mutation testing 3편(practical at scale / long-term effects /
  industrial application) · Google human-in-the-loop LLM-as-a-judge patch evaluation
- **Phase 4**: code.claude.com plugins-reference · platform.claude.com agent-skills
  best-practices · mgechev/skills-best-practices · Python argparse·doctest ·
  Google shell style guide · BashFAQ/105 · ShellCheck SC2310·SC2312 · bats-core ·
  OASIS SARIF 2.1.0 · Sentry fingerprint rules · Segment identity resolution ·
  stripe.com/blog/online-migrations
- **Phase 5**: flutter.dev/blog/whats-new-in-flutter-3-47 · docs.flutter.dev release-notes ·
  perf/impeller · perf/ui-performance · testing/build-modes · pub.dev freezed changelog
  (3.1.0 재추가) · flutter_riverpod changelog · riverpod.dev refs·auto_dispose·testing ·
  flutter/agent-plugins
- **Phase 6**: W3C WCAG 2.2(SC 2.5.5 / 2.5.8) · W3C ACT Rules Format · DTCG CG-FINAL-20251028 +
  first stable version 공지 · MDN container queries · Tailwind v4 · Playwright
  test-snapshots·assertions·actionability · Chromatic · Percy · BackstopJS ·
  Cambridge IfM morphological charts · design.google expressive Material research ·
  Apple adopting-liquid-glass · 변형 다양성 논문 2편(Clemson · Strathprints)
- **Phase 7**: PostgreSQL transaction-iso·explicit-locking·indexes-partial·sql-insert ·
  SIGMOD Record "A Critique of ANSI SQL Isolation Levels" · RFC 9700 ·
  draft-ietf-httpapi-idempotency-key-header · docs.stripe.com idempotent_requests ·
  microservices.io transactional-outbox · OpenAPI 3.1.1 · AsyncAPI 3.0 · Pact provider·verifier ·
  Testcontainers · pitest.org
- **Phase 8**: GitHub Actions secure-use · OIDC · Dependabot options reference ·
  K8s Pod Security Admission · Terraform ephemeral · OpenTofu state encryption ·
  SLSA provenance · Sigstore cosign attestation · OTel spec status(signal 별) ·
  conftest options · brendangregg.com USE method
- **Phase 9**: docs.rs sqlx attr.test(테스트별 새 DB 원문) · sqlx macro.query ·
  tokio.rs/blog/2025-01-01-announcing-axum-0-8-0(발표일 정정) · axum CHANGELOG ·
  cargo-test·cargo-metadata · workspaces lints table · Rust 1.85.0 릴리스 ·
  edition-guide 2024 cargo-resolver · clippy unwrap_used·expect_used·panic ·
  SeaORM mock · testcontainers · nonempty · parse-don't-validate · cliffle typestate · mutants.rs
- **Phase 10**: vite.dev announcing-vite8 + migration · npm registry(react/@lingui/core/
  @tanstack/react-query/@hookform/resolvers 버전) · react-hook-form/resolvers v5.1.0 릴리스 ·
  lingui migration-6 · react.dev React 19 · TanStack Query v5 migration·invalidation ·
  Tauri 2 blog·capabilities·core-permissions·CLI 릴리스 · Tailwind v4 · MDN ViewTransition ·
  @view-transition · animation-timeline/view · caniuse(view-transitions · scroll-timeline ·
  animation-timeline scroll)
- **Phase 11**: docs.github.com REST projects/items(v2 REST 존재 확인) · issues · milestones ·
  projects best practices · cli.github.com gh project item-add·item-edit ·
  cucumber.io gherkin reference(one-When 미기재 확인) · basecamp.com/shapeup ch.8 ·
  hbr.org/2007/09/performing-a-project-premortem
- **Phase 12**: code.claude.com hooks(이벤트별 차단 semantics) · arXiv 2303.11366(Reflexion) ·
  ACL J08-4004 · PubMed 24153215(라벨 신뢰도) · Prometheus Alertmanager configuration ·
  getsentry/sentry#75567(직접 인용 재확인 실패 → 1차 근거를 Prometheus group_by 로 이동)
- **Phase 13**: BambuStudio `PrintConfig.cpp` 원문(`adaptive_layer_height` 주석 처리 + legacy
  ignore set) · BBL 프로파일 원본 3종(fdm_process_common · fdm_process_single_0.12 ·
  fdm_filament_common) · BambuStudio issues#9518 · Bambu 포럼 variable layer height 스레드
- **Phase 14**: firebase.google.com/docs/cloud-messaging/flutter/get-started
  (현행 절차에 네이티브 `FirebaseApp.configure()` 없음)

### 조회로 정정된 사실 (학습 데이터 추측이었다면 틀렸을 것)

- 서브에이전트 중첩 "불가" 는 거짓 — main 아래 3층까지 허용, frontmatter 필수는 name·description 둘뿐.
- CheckEval 이 binary decomposition 의 실제 근거다 — 그동안 scoring bias 논문을 그 자리에 인용했다.
- Freezed `when`/`map` 은 3.1.0 에서 재추가됐다 ("3부터 영구 제거" 는 6 스킬 표면에 박혀 있었다).
- Flutter stable 은 3.47.0, Impeller 는 데스크톱 3종 기본 (Web 만 Skia).
- WCAG 2.2 터치 타겟은 AA 24×24(SC 2.5.8) / AAA 44×44(SC 2.5.5) — 44 를 AA 로 적고 있었다.
- `#[sqlx::test]` 는 테스트별 새 DB + 자동 migration + 성공 시 cleanup (트랜잭션 롤백 아님).
- Axum 0.8 발표일은 2025-01-01.
- GitHub Projects v2 는 REST `/projectsV2` 도 제공 — 금지 대상은 sunset 경과한 classic 이다.
- Cucumber 원문에 "한 시나리오 = one When" 은 없다 ("as many steps as you like").
- outbox + CDC 는 at-least-once — "exactly-once 보장" 서술은 거짓.
- `adaptive_layer_height` 는 `PrintConfig.cpp` 에서 주석 처리 + legacy ignore set 이라 JSON 에
  넣어도 무시된다 → 근사 구현이 아니라 "지원 불가" 로 명시해야 한다.
- Flutter FCM 현행 절차에 `AppDelegate.swift` 수정은 없다. 단 "네이티브 코드 수정 없음" 이
  "Xcode 프로젝트 설정 없음" 은 아니다 — Capability/Background Modes 는 그대로 남는다.

### 도구 부재·오라클 결함으로 드러난 것 (실행해서 알았다)

- `yq` 가 이 머신에 없어 `aggregation-test.sh` 가 3 사이클 이상 무검증 통과 상태였다.
  "도구 부재를 통과로 접지 않는다" 는 이번 사이클에 Phase 4(exit taxonomy) · Phase 8(gate result
  taxonomy) 양쪽에서 각각 구조로 착지했다.
- infra 핀닝 검사의 현행 grep 오라클은 이 레포 워크플로의 미핀닝 6건을 **전부 0건**으로 보고했다
  (`grep -vE 'uses: actions/'` 가 GitHub-owned 을 조용히 면제). YAML 파서로 교체 후 fixture 8종
  전수 재검증.
- `fold_ratio` 는 클러스터링이 아무것도 못 묶으면 1.00 이라 파편화를 영원히 "정상" 으로 답한다
  (실측 1.02 vs singleton_share 0.884).
- 나이브 오라클 오탐이 Phase 1·5·6·12 에서 반복 확인됐다 — 닫는 펜스를 세던 bare-fence grep,
  parity 열 오독, substring 오탐(`bed_temperature` 가 `bed_temperature_initial_layer` 를 잡는 문제는
  dict 키 정확 일치로 회피 확인), fixture 를 `- mistake_tag:` 로 잘못 만들어 24회 실행이 전부
  거짓음성이던 사례. 이후 **음성 대조(mutation)** 를 오라클 채택 조건으로 돌렸다.

### 방법론 메모

- 전 14 Phase **직렬** 실행. 직전 사이클의 병렬 웨이브에서 겪은 API 529 중단과 git 충돌을 피하고,
  Phase 1~4 의 정본 개정이 Phase 5~14 의 인용 대상이 되는 순서를 보장하기 위해서다.
  Phase 8·9·10 만 배치로 묶었다.
- 서브에이전트는 git 쓰기 금지 · 계약은 Phase 별 경로 · 커밋과 finalize 는 오케스트레이터가 직렬 처리.
  그런데도 오케스트레이터가 감사 로그를 사이클 도중에 커밋해 Phase 3 의 scope 측정을 오염시켰다
  (커밋을 되돌려 해소). 파일 단위 exact enumeration 의 구조적 취약성은
  `.harness/.meta/phase4-handoff-to-contract.md` 로 다음 contract-kaizen 에 넘겼다.
- 이번 사이클은 "규칙 문장을 추가하지 않는다" 를 하드 프레이밍으로 걸었다. 그 결과 대부분의 Phase 가
  기존 조항의 **등급 상향**(E1→E2/E3) 또는 **사실 정정**으로 처리됐고, 신규 SSOT 는 근거 조항이
  0건임을 먼저 증명한 경우에만 신설했다.

## [2026-07-27] — enforcement 등급화 전면 도입 (14/14 CHANGED)

<!-- markdownlint-disable-next-line MD024 -->
### 데이터 소스 (Step 0)

- **`/insights` 2026-07-27** (`~/.claude/usage-data/report-2026-07-27-182904.html`) — 53일 / 56 세션 중
  51 분석 / 1,092 메시지 / 187 커밋. VERY FRESH(0.1h) 로 인식됨.
  friction: wrong_approach 21 · misunderstood_request 8 · fully achieved 10/50 vs partial 18.
- **`/reflect-digest` 30일** — 760 엔트리 (fit-pal 747 / purchase-bot 13, claude-plugins reflection 0).
  primary: tool_failure 479 / misunderstanding 133 / wrong_approach 109 / repeated_error 39.
  4축: scope(project 479 / session 261 / global 20) · enforce(hard_gate 205 / soft 555).
- **글로벌 evaluator 피드백 240건** (REJECT 89 / APPROVE 149). 귀속은 claude-plugins 118,
  fit-pal 계열 104, 기타 18.
- validate-plugin 스냅샷: 11 plugins OK Exit 0 (사이클 시작 시점).

### 핵심 발견

- **직전 승격분의 빈도가 줄지 않았다.** Friction #1·#3 은 2026-06 사이클에 이미
  `~/.claude/rules/architecture-guardrails.md` 등으로 승격됐는데 세션당 비율은 오히려 상승
  (wrong_approach 53건/168세션 → 21건/51세션). → **새 규칙 추가가 아니라 enforcement 등급 상향**을
  사이클 전체 프레이밍으로 채택.
- **신규 최상위 신호 = 시각·런타임 검증 불신(Friction #2).** 빈 화면을 MCP 스냅샷 근거로
  "정상 렌더링"이라 반복 주장 → 실제로는 unbounded-height ListView collapse. 욕설로 끝난 세션 2건,
  사용자가 "MCP 를 UI 검증에 쓰지 않는 재발 습관을 영구히 고쳐달라"는 전용 세션 개설.
- **digest 40%(351건)가 훅 실패이고 54종 태그로 파편화** — 개별 빈도가 승격 임계 미달.
  근본원인은 Claude 행동이 아니라 fit-pal 환경 오설정 2종(스크립트 3종 부재 + 상대경로 훅이
  서브디렉토리 cwd 에서 해석 실패, 후자가 145건/41%). `${CLAUDE_PROJECT_DIR}` 권고를 공식 문서로 확인.

### 외부 리서치 출처 (Phase 별 — Context7 OAuth 미인증이라 전 Phase WebFetch fallback)

- **Phase 1**: platform.claude.com Agent Skills best practices · code.claude.com sub-agents ·
  anthropics/skills skill-creator · arXiv 2606.09863(False Success in LLM Agents) ·
  arXiv 2607.07405(Deterministic Gates) · arXiv 2605.29442(20,574 세션 developer-agent misalignment)
- **Phase 2**: arXiv 2412.05579(LLMs-as-Judges Survey) · gherkin-best-practices ·
  docs.pact.io contract_tests_not_functional_tests · augmentcode AI spec template
- **Phase 3**: arXiv 2606.22737(GroundEval — 판정자는 validity 가 아니라 plausibility 를 채점) ·
  arXiv 2603.03116(Corrupt Success) · arXiv 2606.21451(assertion vacuity) · plugins-reference
- **Phase 4**: code.claude.com/docs/en/hooks · mgechev/skills-best-practices ·
  arXiv 2606.27416(Glite ARF) · arXiv 2605.06527(STALE) · arXiv 2604.08224(harness engineering)
- **Phase 5**: docs.flutter.dev release-notes(stable 3.44.7) · flutter_riverpod 3.4.1 ·
  go_router 17.3.0 · flutter_hooks 0.21.3+1 · matchesGoldenFile · alchemist 0.14.0 ·
  golden_toolkit(discontinued)
- **Phase 6**: W3C WCAG 2.2 target-size · DTCG CG-FINAL-20251028 · MDN oklch ·
  MDN container queries · MDN prefers-reduced-motion · Playwright test-snapshots·assertions
- **Phase 7**: RFC 9110 · RFC 3339 · OpenAPI 3.1.1 · Pact · PactFlow bi-directional ·
  Idempotency-Key draft-07(만료 상태 명시) · AsyncAPI 3.0 · Testcontainers
- **Phase 8**: K8s Pod Security Admission · Terraform ephemeral · OpenTofu state encryption ·
  SLSA provenance · Sigstore cosign · OTel spec status · GitHub Actions workflow-syntax ·
  Docker build best-practices (템플릿 필수 6종은 "현행 일치, 변경 불필요"로 확인)
- **Phase 9**: cargo-test / cargo-metadata / cargo-locate-project · sqlx::test · SeaORM mock ·
  GNU bash Pipelines · RustSec · Clippy lint index
- **Phase 10**: Testing Library queries · Vitest CLI·passWithNoTests·allowOnly ·
  Playwright test-snapshots·assertions · TanStack Query invalidation
- **Phase 11**: Cucumber Gherkin · Agile Alliance INVEST · Basecamp Shape Up ch6 ·
  GitHub Projects best practices · SVPG four-big-risks · Product Talk OST
- **Phase 12**: code.claude.com hooks · arXiv 2303.11366(Reflexion) · arXiv 2605.06940(label
  collapse — 닫힌 라벨 집합 강제 시 소수 카테고리 79% 미탐지, Fleiss κ≈-0.001) ·
  arXiv 2605.24247(라벨링 일관성) · Sentry fingerprint rules · Prometheus Alertmanager
- **Phase 13**: BambuStudio PrintConfig.cpp/.hpp · PrintObjectSlice.cpp(보정값 = 경계 오프셋 근거) ·
  BambuStudio Releases API · OrcaSlicer quality_settings_precision · 3MF Core Spec
- **Phase 14**: Firebase cloud-messaging/ios/client · Firebase flutter/setup ·
  Apple Developer Account Help · docs.stripe.com/keys · pub.dev firebase_messaging

### 조회로 **정정된** 사실 (학습 데이터 추측이었다면 틀렸을 것)

- 서브에이전트 중첩은 "불가"가 아니라 기본 3층 허용 (가이드 4곳 정정).
- Flutter FCM 절차에 네이티브 `FirebaseApp.configure()` 는 존재하지 않는다 (evals 가 이를 요구하고 있었음).
- Firebase 문서는 `.p8` 을 권장할 뿐 `.p12` 를 deprecated 로 표기하지 않는다 (eval 이 날조 주장).
- `xy_hole_compensation` 은 경계 오프셋 → 지름 변화 2× (SSOT 수치 오류의 근본원인).
- zsh 에서 `PIPESTATUS` 는 unset (`pipestatus` 가 소문자) — 실행으로 직접 확인 후 쉘 분기 명시.
- Stripe 현행 호스트는 `docs.stripe.com`, GitHub Releases fetch 는 구 프리릴리스만 반환.

<!-- markdownlint-disable-next-line MD024 -->
### 방법론 메모

- Phase 1~4 는 직렬(각 단계가 다음의 기준), Phase 5~14 는 문서상 독립 스택이라 병렬 실행.
  병렬 git 충돌을 막기 위해 서브에이전트는 **git 쓰기 금지**, 계약 파일은 Phase 별 경로로 분리,
  커밋·finalize 는 오케스트레이터가 직렬 처리했다.
- 병렬 5개 동시 실행 시 API 529 로 4개가 중단 → `SendMessage` 로 컨텍스트 보존 재개.
  이후 웨이브는 2~3개로 낮춰 재발 방지.
- 각 Phase 의 self-audit 이 **자기 날조를 스스로 검출**한 사례가 다수 (Pact 미사용 용어 인용,
  논문 수치 과대 인용, 검증 없이 단정한 콘솔 라벨). Evidence Gate 의 의도된 작동.

## [2026-06-11] — hook permission-denied 근본원인 + validate-plugin V8 (인사이트 주도 부분 카이젠)

<!-- markdownlint-disable-next-line MD024 -->
### 데이터 소스 (Step 0)

- reflect-digest `project=all` 30일 cross-project 집계: 27 프로젝트 / 2,586 엔트리. primary: tool_failure 1537 / misunderstanding 496 / wrong_approach 415 / repeated_error 138.
- 글로벌 evaluator 피드백 190건(REJECT 80, APPROVE 109) — 귀속은 대부분 외부 프로젝트(fit-pal 등) 실사용 QA.
- `/insights`: `~/.claude/usage-data/report.html` (6d). 직전 2026-06-05 사이클과 동일 윈도우 → 한계효용 낮음(triage 반영).
- validate-plugin 스냅샷: 11 plugins OK Exit 0.

### 핵심 발견 (인사이트)

- **hook permission-denied 957건 / 24 프로젝트 (전체 friction 38%)** — 단일 근본원인: `hooks.json`의 `${CLAUDE_PLUGIN_ROOT}/x.sh` 직접 실행 명령이 가리키는 4개 스크립트가 git mode 100644. SessionStart·PreToolUse 매 발화 실패.
- 잔여 신호는 스킬 콘텐츠가 아니라 enforcement gap(필수 스킬 미호출, edit-before-read) — 설계 가이드에 이미 흡수.

### 외부/내부 리서치 출처

- Phase 4: git 파일 모드 추적(100644 vs 100755) + Claude Code plugin hooks 실행 모델(`${CLAUDE_PLUGIN_ROOT}` 직접 실행 vs 인터프리터 경유) — 레포 hooks.json 4종 + reflect 로그 실측 957건.
- 근거 연결: reflect-digest precedence rule #1 (enforcement_need=hard_gate → hook 검토). 본 사이클은 가드를 "검출"(validate-plugin V8)로 구현.

### Phase 5~14 reuse — NO_CHANGE 근거 매트릭스

병렬 triage 에이전트 10기가 각 kit에 대해 4축(kit_feedback_signal / domain_currency / hook_exec_ok / design_guide_drift) 실측. 전 10 kit NO_CHANGE — 도메인 스택(Flutter 3.41·Riverpod 3 / WCAG 2.2·DTCG v1 / OAuth 2.1·FAPI 2.0 / Terraform 1.10·Gateway API v1.4 / Rust 2024·Axum 0.8 / React 19·Vite 8 / OST·Shape Up / Reflexion / Bambu H2S / 셋업 가이드)이 직전 2026-06-05 사이클에 이미 반영됨을 확인.

## [2026-06-05] — Phase 1~13 (/insights 2026-06-04 마찰 패턴)

<!-- markdownlint-disable-next-line MD024 -->
### 데이터 소스 (Step 0)

- `/insights`: `~/.claude/usage-data/report.html` VERY FRESH(14.4h), 168 세션. §0 최우선 주입.
- 글로벌 evaluator 피드백 184건(REJECT 80, APPROVE 103), Hub 외부 4 프로젝트, validate 11 OK.

### 외부 리서치 출처 (Phase별)

- Phase 1: arxiv 2604.14228, cloudzero.com/blog/claude-code-agents, arxiv 2604.08401.
- Phase 2: testrigor.com test-oracle, nextgenanalysts acceptance-criteria.
- Phase 3: arxiv 2601.14691 (Gaming the Judge), arxiv 2603.10060 (Tool Receipts).
- Phase 6: report.zeroheight.com (Design Systems Report 2026).
- Phase 11: basecamp.com/shapeup Ch.6, agilealliance.org/glossary/invest.
- Phase 12: arxiv 2604.20911 (Omission Constraints Decay), arxiv 2509.03990, arxiv 2605.06445.

## [2026-05-07] — Phase 1~4 (harness 도메인) + /insights 산출물 자동 통합 파이프라인

<!-- markdownlint-disable-next-line MD024 -->
### 데이터 소스 (Step 0)

- **`/insights` 산출물 자동 통합 파이프라인 신규** — `.claude/kaizen-input/insights-report.md` 자동 탐색. `/insights` 슬래시 커맨드 자체는 Claude Code CLI 사용자 직접 실행 명령으로, 메인 세션이 invoke 불가. 이번 사이클은 13 일 전 (2026-04-24 자) 사용자가 사전 생성해둔 산출물을 입력으로 사용.
  - 3 Friction Points · 3 Recommended Patterns · 3 Feature Suggestions
- 글로벌 evaluator 피드백 150 건 (REJECT 64, APPROVE 85, 외부 4 프로젝트 + claude-plugins)
- Hub 외부 프로젝트 4 (apps, fit-pal*, flutter_playwright)
- followup 1 건 (followup-2026-04-11.md)
- 레포 sprint-contract 이력 10 건
- validate-plugin 9 OK 스냅샷

### Phase 1 신규 원칙 도출

| 원칙 | 출처 | 적용 위치 |
| ------ | ------ | ---------- |
| Pre-Edit Batch Audit | /insights Friction #1 + Recommended Pattern #1 | skill-design-guide §3.6 |
| Pre-Sprint Sync Check | /insights Recommended Pattern #2 | skill-design-guide §9 |
| Session Lifecycle 카테고리 | /insights Feature Suggestion #1 | skill-design-guide §2 (10번째 유형) |
| Hook-Triggered Auto-Correction | /insights Feature Suggestion #2 | agent-design-guide §6 (패턴 7) |
| Self-Evaluator Rule-by-Rule Audit | orchestrator-audit-log 2026-04-24 학습 + agent §10 | agent-design-guide §10 + qa-evaluator Step 3.5 |

### 외부 리서치 인용 (Phase 1~3 가이드 변경 근거)

- Anthropic Best Practices for Claude Code (2026-04 최신) — Rule-by-Rule Audit + 검증 가능성 원칙
- arxiv:2603.05344 — Plan-Execute 분리 패턴
- claudefa.st sub-agent best practices — 병렬 vs 순차 vs 백그라운드
- LLM-as-judge 2026 연구 (이전 사이클 인용 보존)

### Phase 5~12 reuse — cross-kit-principles 매트릭스

각 kit 별 무거운 변경 대신 `harness/references/cross-kit-principles.md` 매트릭스 단일 진실 원천(SSOT) 도입. 8 kit × 5 신규 원칙 = 40 셀 매트릭스로 전수 적용 위치 명시.

### Sprint Contract Self-Evaluator 결과

- DG-01 (Pre-Edit Batch Audit 신규) — PASS
- DG-02 (Pre-Sprint Sync Check 신규) — PASS
- DG-03 (10번째 유형 표 행) — PASS
- DG-04 (패턴 7 + PostToolUse) — PASS
- DG-05 (self-evaluator gotcha) — PASS
- DG-06 (version bump 1.3.0) — PASS
- DG-07 (Cross-Surface Parity 표 5 → 8 행) — PASS

---

> 매주 연구한 소스와 채택/폐기 여부를 기록한다.
> 다음 실행 시 이 로그를 참조하여 중복 연구를 방지한다.

---

<!-- 엔트리는 최신순으로 추가 -->

## [2026-04-12] - 리서치 확충 + Phase 1~10 카이젠

**트리거:** 자동화 성숙도 Gap 3번(리서치 깊이) 해소

### 리서치 소스 (per-kit)

| Kit | 파일 | 줄 수 | 소스 수 | 주요 토픽 |
| ----- | ------ | ------- | --------- | ---------- |
| Flutter | docs/flutter/research-log.md | 319 | 45 | Riverpod 3.0, Impeller, Shorebird, Flame |
| Design | docs/design/research-log.md | 304 | 68 | DTCG spec, OKLCH, Radix, Panda CSS |
| Backend | docs/backend/research-log.md | 358 | 62 | FAPI 2.0, OTel, Temporal, Hono |
| Infra | docs/infra/research-log.md | 292 | 61 | K8s 1.35, Cilium, SpinKube, WASI |
| Rust | docs/rust/research-log.md | 370 | 58 | Axum 0.8, SQLx 0.9, SeaORM, Dioxus |
| React | docs/react/research-log.md | 322 | 61 | React Compiler, Vite Rolldown, Storybook 9 |

### 리서치 방법

- 1차: Claude WebSearch/WebFetch로 232개 소스 수집 + 3중 검증
- 2차: Codex 교차검증으로 123개 소스 추가
- 합계: 355개 검증된 소스

### 카이젠 적용 결과

Phase 2~10에서 research-log 인사이트를 스킬 Gotchas/Process에 반영. Phase 1 SKIP (이미 최신).

## [2026-04-11] - Research mode rerun (Phase 1~10)

### Phase 1 — 설계 가이드 (Anthropic 공식 패턴)

- [Skill Authoring Best Practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices) — 채택
- [Claude Code Sub-agents 공식](https://code.claude.com/docs/en/sub-agents) — 채택
- [skill-creator SKILL.md](https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md) — 채택 (500 라인 상한, gerund form, MCP fully-qualified name)
- [Equipping Agents with Agent Skills (Anthropic engineering)](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills) — 채택

### Phase 2 — Contract 계약 기반 QA (학술 + 실무)

- [LLMs-as-Judges: A Comprehensive Survey — arxiv 2412.05579](https://arxiv.org/abs/2412.05579) — 채택 (judge criteria 체계화)
- [LLM-as-Judge Reliability Empirical Study — arxiv 2506.13639](https://arxiv.org/html/2506.13639v1) — 채택 (CoT minimal gain)
- [SE of LLM-Empowered Agentic System — arxiv 2510.09721](https://arxiv.org/html/2510.09721v3) — 채택 (unit test = formal contract)
- [Automatically Benchmarking LLM Code Agents (AAA) — arxiv 2510.24358](https://arxiv.org/html/2510.24358v1) — 채택 (PRD + AAA 패턴)
- [Specification & Evaluation of Multi-Agent LLM Systems — arxiv 2506.10467](https://arxiv.org/html/2506.10467) — 참조
- [Gherkin Best Practices](https://github.com/andredesousa/gherkin-best-practices) — 채택 (one When-Then pair)
- [Avoiding Ambiguity in Requirements — Tjong thesis](https://cs.uwaterloo.ca/~dberry/FTP_SITE/tech.reports/TjongThesis.pdf) — 채택 (어휘/구문/의미 모호성 분류)

### Phase 3 — Evaluator LLM-as-Judge 최신 연구

- [Judging the Judges Position Bias — arxiv 2406.07791](https://arxiv.org/abs/2406.07791) — 채택 (Swap Test)
- [Self-Preference Bias in LLM-as-a-Judge — arxiv 2410.21819](https://arxiv.org/abs/2410.21819) — 채택
- [Justice or Prejudice — arxiv 2410.02736](https://arxiv.org/html/2410.02736v1) — 채택 (12 편향 분류)
- [Evaluating Scoring Bias — arxiv 2506.22316](https://arxiv.org/html/2506.22316v1) — 채택 (binary PASS/FAIL)
  **[정정 2026-08-13]** 이 논문은 binary PASS/FAIL 을 주장하지 않는다. 원문은 score rubric order ·
  score IDs · reference answer score 3 종 scoring bias 를 정의하고 scoring prompt perturbation 이
  judge robustness 를 흔든다고 보인다. **binary/decomposed 의 직접 근거는 CheckEval**
  ([arxiv 2403.18771](https://arxiv.org/abs/2403.18771) — decomposed binary Q 로 evaluator
  agreement 평균 +0.45) 다.
- [A Survey on LLM-as-a-Judge — arxiv 2411.15594](https://arxiv.org/html/2411.15594v6) — 채택
- [CheckEval — arxiv 2403.18771](https://arxiv.org/abs/2403.18771) — 채택 (boolean 분해)
- [Recursive Rubric Decomposition — arxiv 2602.05125](https://arxiv.org/html/2602.05125v1/) — 채택 (RRD for [goal] tag)

### Phase 4 — QA 자동화 프레임워크

- [Growthbook: Feedback loops in agentic coding](https://blog.growthbook.io/feedback-loops-are-the-next-breakthrough-in-agentic-coding/) — 채택
- [Sauce Labs QA 2026 trends](https://saucelabs.com/resources/blog/beyond-pass-fail-3-strategic-trends-that-will-define-qa-in-2026) — 참조
- [Agentic testing guide 2026](https://vtestcorp.com/insights/agentic-testing-the-complete-guide-to-ai-powered-software-testing-in-2026/) — 참조
- [mgechev skills best practices](https://github.com/mgechev/skills-best-practices) — 채택 (negative trigger 패턴)

### Phase 5 — Flutter 2026 생태계

- [Riverpod 3.0 migration](https://riverpod.dev/docs/3.0_migration) — 채택
- [Freezed 3.0 changelog](https://pub.dev/packages/freezed/changelog) — 채택 (sealed + switch expression)
- [go_router StatefulShellRoute](https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html) — 채택 (preload)
- [Flutter 3.29 release notes](https://docs.flutter.dev/release/release-notes/release-notes-3.29.0) — 채택

### Phase 6 — Design System 2026

- [Tailwind v4 announcement](https://tailwindcss.com/blog/tailwindcss-v4) — 채택 (OKLCH 기본)
- [W3C DTCG v1 Final Report 2025-10-28](https://www.w3.org/community/reports/design-tokens/CG-FINAL-format-20251028/) — 채택
- [W3C WCAG 2.2 What's New](https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/) — 채택 (SC 2.5.8 24×24)
- [Material 3 Expressive](https://supercharge.design/blog/material-3-expressive) — 참조
- [MDN Container Queries](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_container_queries) — 채택

### Phase 7 — Backend 아키텍처 2026

- [Hexagonal vs Clean vs Onion 2026](https://dev.to/dev_tips/hexagonal-vs-clean-vs-onion-which-one-actually-survives-your-app-in-2026-273f) — 채택
- [OpenAPI 3.1 spec](https://swagger.io/specification/) — 채택 (JSON Schema)
- [AsyncAPI 3.0](https://www.asyncapi.com/docs/reference/specification/v3.0.0) — 채택
- [RFC 9700 OAuth 2.1 BCP](https://datatracker.ietf.org/doc/rfc9700/) — 채택
- [DPoP best practices](https://konghq.com/blog/engineering/demonstrating-proof-of-possession-dpop-preventing-illegal-access-of-apis) — 채택
- [Transactional Outbox pattern](https://microservices.io/patterns/data/transactional-outbox.html) — 채택
- [Pact + Testcontainers](https://prgrmmng.com/contract-testing-with-testcontainers-and-pact) — 채택

### Phase 8 — Infrastructure 2026

- [Kubernetes Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/) — 채택
- [Terraform 1.10 ephemeral](https://developer.hashicorp.com/terraform/language/ephemeral) — 채택
- [OpenTofu state encryption](https://opentofu.org/docs/v1.11/language/state/encryption/) — 채택
- [SLSA provenance](https://slsa.dev/provenance) — 채택
- [Sigstore Cosign attestation](https://docs.sigstore.dev/cosign/verifying/attestation/) — 채택
- [OpenTelemetry status](https://opentelemetry.io/docs/specs/status/) — 채택 (3 signals stable)
- [Argo Rollouts](https://argoproj.github.io/argo-rollouts/) — 채택
- [Flux v2.6](https://fluxcd.io/blog/2025/05/flux-v2.6.0/) — 채택

### Phase 9 — Rust 백엔드 2026

- [Rust Edition 2024 Guide](https://doc.rust-lang.org/edition-guide/) — 채택
- [Axum 0.8 announcement](https://tokio.rs/blog/2025-01-01-announcing-axum-0-8-0) — 채택 ({id} 문법)
- [SQLx 0.8 CHANGELOG](https://github.com/launchbadge/sqlx/blob/main/CHANGELOG.md) — 채택
- [SeaORM 1.1 docs](https://www.sea-ql.org/SeaORM/) — 채택 (MockDatabase)
- [Tonic 0.13 CHANGELOG](https://github.com/hyperium/tonic/blob/master/CHANGELOG.md) — 채택
- fit-pal `server/` ground truth — 채택 (실무 패턴 검증)

### Phase 10 — React 19 + Tauri 2 + Tailwind v4

- [React v19 blog](https://react.dev/blog/2024/12/05/react-19) — 채택
- [Tauri 2.0 stable](https://v2.tauri.app/blog/tauri-20/) — 채택
- [Tauri capabilities](https://v2.tauri.app/security/capabilities/) — 채택 (core:default ACL)
- [Tailwind v4 theme](https://tailwindcss.com/docs/theme) — 채택
- [shadcn Tailwind v4](https://ui.shadcn.com/docs/tailwind-v4) — 채택
- [Vite 8 Rolldown](https://vite.dev/blog/announcing-vite8) — 채택
- [TanStack Query v5 migration](https://tanstack.com/query/v5/docs/react/guides/migrating-to-v5) — 채택 (object-form)
- [Zustand v5 announce](https://pmnd.rs/blog/announcing-zustand-v5/) — 채택 (useShallow 강제)
- [Lingui v5 migration](https://lingui.dev/releases/migration-5) — 채택 (macro split)
- [RHF+Zod v4 호환성 issue #813](https://github.com/react-hook-form/resolvers/issues/813) — 채택 (zod/v3 workaround)

---

## 2026-03-30 (evaluator-kaizen)

**트리거:** manual (첫 실행, 리서치 전용 모드)
**피드백 분석:** 0건, 피드백 없음 — search-sources.md 우선순위 상위 3개 도메인 리서치

### 조사한 소스

| # | 제목 | URL | 유형 | 신뢰도 | 결과 |
| --- | ------ | ----- | ------ | -------- | ------ |
| 1 | A Survey on LLM-as-a-Judge | <https://arxiv.org/abs/2411.15594> | peer-reviewed survey `[preprint]` | 높음 | 채택 |
| 2 | CheckEval: Robust Evaluation Framework using LLM via Checklist | <https://arxiv.org/abs/2403.18771> | EMNLP 2025 | 높음 | 채택 |
| 3 | Understanding LLM-Driven Test Oracle Generation | <https://arxiv.org/abs/2601.05542> | AIware 2025 | 높음 | 채택 |
| 4 | Rubric Is All You Need: LLM-based Code Evaluation with Question-Specific Rubrics | <https://arxiv.org/abs/2503.23989> | ICER 2025 | 높음 | 채택 (참고) |
| 5 | A Statistical Approach to Model Evaluations | <https://www.anthropic.com/research/statistical-approach-to-model-evals> | 공식 (Anthropic) | 높음 | 채택 |
| 6 | Bloom: Automated Behavioral Evaluations | <https://alignment.anthropic.com/2025/bloom-auto-evals/> | 공식 (Anthropic) | 높음 | 채택 (참고) |
| 7 | Test Oracle Automation in the Era of LLMs (ACM TOSEM) | <https://dl.acm.org/doi/10.1145/3715107> | peer-reviewed | 높음 | 폐기 |

### 채택한 인사이트

- **구현 추종 편향 (Implementation-following bias):** LLM은 코드를 읽을 때 구현된 로직을 "의도된 행동"으로 추종하는 경향이 있다. qa-evaluator는 계약을 먼저 읽고 기대 행동을 확립한 뒤 코드를 검증해야 한다 (Specification-First 원칙) — 적용 영역: guide, skills
- **확장된 편향 분류:** 기존 3개(위치/장황함/자기강화)에서 6개로 확장. 구체성 편향, 구현 추종 편향, 지시 해석 불일치 추가. 각 편향별 완화 전략 명시 — 적용 영역: guide
- **CheckEval 3단계 분해 프로토콜:** Aspect Selection → Checklist Generation → Boolean Evaluation. 평가자 간 일치도 0.45 향상. 복합 조건에 대한 체계적 분해 예시 추가 — 적용 영역: guide, skills
- **판정 확신도 체계:** Anthropic 통계적 접근법 기반. 검증 레벨(L1/L2/L3)과 연동한 높음/중간/낮음 확신도 태그. 낮은 확신도 PASS는 미검증 취급 — 적용 영역: guide

### 폐기 사유

- **소스 7 (ACM TOSEM):** HTTP 403 접근 불가. GATE 2 실패로 폐기

### 개선 적용

- 대상: `docs/guides/qa-evaluation-guide.md`
- 변경: 편향 테이블 6개로 확장, 구현 추종 편향 경고 blockquote 추가, CheckEval 3단계 분해 프로토콜 + 복합 조건 예시, 판정 신뢰도 평가 섹션 신설 (확신도 테이블 + Specification-First 원칙)
- 대상: `harness/agents/qa-evaluator.md`
- 변경: Specification-First 원칙 Step 2에 추가, 복합 조건 분해(CheckEval) 프로토콜 참조 추가, Red Flags에 구현 추종 편향 항목 추가, Rationalization Table에 구현 추종 변명 차단 추가
- 버전: v0.3.4 → v0.3.5

### PR

- 커밋으로 직접 적용 (첫 실행, 리서치 전용 모드)

---

## 2026-03-30 (contract-kaizen)

**트리거:** manual (첫 실행, 리서치 전용 모드)
**피드백 분석:** 0건, 피드백 없음 — search-sources.md 우선순위 상위 3개 도메인 리서치

<!-- markdownlint-disable-next-line MD024 -->
### 조사한 소스

| # | 제목 | URL | 유형 | 신뢰도 | 결과 |
| --- | ------ | ----- | ------ | -------- | ------ |
| 1 | Spec-driven development (Thoughtworks) | <https://www.thoughtworks.com/en-us/insights/blog/agile-engineering-practices/spec-driven-development-unpacking-2025-new-engineering-practices> | blog `[blog]` | 중간 | 채택 |
| 2 | Automated Repair of Ambiguous Problem Descriptions (SpecFix) | <https://arxiv.org/abs/2505.07270> | preprint `[preprint]` | 높음 | 채택 |
| 3 | Evaluation-Driven Development of LLM Agents (EDDOps) | <https://arxiv.org/abs/2411.13768> | preprint `[preprint]` `[dated: 2024-11]` | 높음 | 채택 (참고) |
| 4 | ATDD for Claude Code (swingerman/atdd) | <https://github.com/swingerman/atdd> | community `[community]` | 중간 | 채택 |
| 5 | Given-When-Then Acceptance Criteria Guide | <https://www.parallelhq.com/blog/given-when-then-acceptance-criteria> | blog `[blog]` | 중간 | 채택 |

<!-- markdownlint-disable-next-line MD024 -->
### 채택한 인사이트

- **구현 누수 방지 (External Observables Only):** 조건에 클래스명/메서드명/DB명 등 구현 상세를 쓰면 구현 변경 시 조건이 깨진다. ATDD 프레임워크(swingerman/atdd)에서 "Golden Rule"로 강조 — 적용 영역: guide, skills
- **반구조화 조건의 할루시네이션 감소:** Thoughtworks SDD 리서치에서 semi-structured specs가 LLM 추론 정확도를 높이고 할루시네이션을 줄인다고 확인. 복잡도 중간 이상에서 GWT 필수화 — 적용 영역: guide, skills
- **모호성 분류 체계 (Ambiguity Taxonomy):** SpecFix 논문에서 문제 기술의 43.58%에 수정 가능한 모호성 존재 확인. 어휘적/구문적/의미적 3단계 분류로 체계적 점검 — 적용 영역: guide
- **비기능 요구사항 커버리지:** BDD 리서치에서 NFR(성능/보안/접근성) 누락이 일반적 안티패턴으로 지적 — 적용 영역: guide, skills

<!-- markdownlint-disable-next-line MD024 -->
### 폐기 사유

- 없음 (첫 실행이므로 모든 채택 소스가 신규)

<!-- markdownlint-disable-next-line MD024 -->
### 개선 적용

- 대상: `docs/guides/contract-design-guide.md`
- 변경: 외부 관찰 가능성 섹션 추가, 안티패턴 2개 추가 (구현 누수, NFR 누락), 모호성 분류 체계 추가, 진단 체크리스트 2개 항목 추가, GWT 적용 기준 명확화
- 대상: `harness/skills/sprint-contract/SKILL.md`
- 변경: Gotchas 3개 추가 (구현 누수, GWT 필수화, NFR), 자기진단 체크리스트 2개 항목 추가 (implementation_leakage, nfr_coverage)
- 버전: v0.3.3 → v0.3.4

<!-- markdownlint-disable-next-line MD024 -->
### PR

- 커밋으로 직접 적용 (첫 실행, QA 충돌 없음)

---

## 2026-03-30

**트리거:** manual (전체)

<!-- markdownlint-disable-next-line MD024 -->
### 조사한 소스

| # | 제목 | URL | 유형 | 신뢰도 | 결과 |
| --- | ------ | ----- | ------ | -------- | ------ |
| 1 | Survey on Evaluation of LLM-based Agents | <https://arxiv.org/abs/2503.16416> | peer-reviewed `[preprint]` | 높음 | 채택 (참고) |
| 2 | Beyond Task Completion: Assessment Framework for Agentic AI | <https://arxiv.org/abs/2512.12791> | peer-reviewed `[preprint]` | 높음 | 채택 (참고) |
| 3 | Agentic AI Coding: Best Practice Patterns for Speed with Quality | <https://codescene.com/blog/agentic-ai-coding-best-practice-patterns-for-speed-with-quality> | blog | 중간 | 채택 |
| 4 | agentic-code: Quality Gates Framework | <https://github.com/shinpr/agentic-code> | community | 중간 | 채택 |
| 5 | Best Practices for Claude Code | <https://code.claude.com/docs/en/best-practices> | 공식 | 높음 | 채택 |
| 6 | Evaluation and Benchmarking of LLM Agents: A Survey | <https://arxiv.org/abs/2507.21504> | peer-reviewed `[preprint]` | 높음 | 폐기 |

<!-- markdownlint-disable-next-line MD024 -->
### 채택한 인사이트

- **검증 가능한 성공 기준:** Claude Code 공식 best practices에서 "Give Claude a way to verify its work"가 단일 최고 레버리지 행동으로 제시됨 — 적용 영역: guide
- **Multi-Level Code Safeguards:** CodeScene이 3단계 검증(생성 중 → pre-commit → PR)을 권장. 단일 시점 검증보다 효과적 — 적용 영역: skill (sprint-contract)
- **Isolated Review:** agentic-code 프레임워크에서 "LLMs cannot reliably review their own outputs within the same context" 확인. Generator의 self-review를 독립 검증으로 취급하면 안 됨 — 적용 영역: agent (qa-evaluator)

<!-- markdownlint-disable-next-line MD024 -->
### 폐기 사유

- **소스 6 (arxiv:2507.21504):** 2025년 7월 발행이나 내용이 소스 1과 대부분 중복. 추가 인사이트 없음

<!-- markdownlint-disable-next-line MD024 -->
### PR

- (이 세션에서 PR 생성 예정)

---

## 2026-11-08

**트리거:** manual (대상 한정 — 신규 스킬 `harness/skills/perf-compare`, 브랜치 `feat/perf-compare`)
**모드:** 리서치 전용 (글로벌 피드백 0 건)

<!-- markdownlint-disable-next-line MD024 -->
### 조사한 소스

| # | 제목 | URL | 유형 | 신뢰도 | 결과 |
| --- | ------ | ----- | ------ | -------- | ------ |
| 1 | Conducting Repeatable Experiments in Highly Variable Cloud Computing Environments (Abedi, Brecht · ICPE 2017) | <https://research.spec.org/icpe_proceedings/2017/proceedings/p287.pdf> | peer-reviewed `[dated: 2017-04]` | 높음 | 채택 |
| 2 | Duet Benchmarking: Improving Measurement Accuracy in the Cloud (Bulej et al.) | <https://arxiv.org/abs/2001.05811> | `[preprint]` `[dated: 2020-01]` | 중간 | 채택 |
| 3 | Virtual Machine Warmup Blows Hot and Cold (Barrett et al. · OOPSLA 2017) | <https://arxiv.org/abs/1602.00602> | peer-reviewed `[dated: 2017-10]` | 높음 | 채택 |
| 4 | SciPy `mannwhitneyu` 문서 1.18 | <https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.mannwhitneyu.html> | 공식 | 높음 | 채택 |
| 5 | Rigorous Benchmarking in Reasonable Time (Kalibera, Jones · ISMM 2013) | <https://kar.kent.ac.uk/id/document/3127886> | peer-reviewed | 높음 | 보류 — 원문 미대조 (GATE 2 미실행) |

<!-- markdownlint-disable-next-line MD024 -->
### 채택한 인사이트

- **RMIT:** 원문 "the randomized multiple interleaved trials methodology randomly reorders alternatives for each round" · "scenarios do exist where periodic changes in the cloud computing environment adversely affect the multiple interleaved trials technique" — 측정 순서 기본값을 `randomized` 로, 고정 번갈아 재기(`interleaved`)에 `주의:` — 적용 영역: skill + script
- **Duet:** 원문 "executing the measured artifacts in parallel and evaluating their relative performance together, rather than individually" · "improvements in accuracy ranging from 2.3x to 12.5x (5.03x on average) … from 23.8x to 82.4x (37.4x on average)" — 순서 `duet` 추가 (비율만 쓴다) — 적용 영역: skill + script
- **정상 상태 미도달:** 원문 "small, deterministic, widely studied microbenchmarks often fail to reach a steady state of peak performance" · "at most 43.5% of <VM, benchmark> pairs consistently reach a steady state of peak performance" — 예열 뒤 4 개 이상 한 방향이면 `주의:` — 적용 영역: script + eval
- **동순위:** 원문 "No correction is made for ties" · "If there are ties and either samples is small (fewer than ~10 observations), consider passing an instance of PermutationMethod" — 기존 중간 순위 순열 검정 유지, 문서 예제(U1 17 · p 0.1111)를 알려진 답 테스트로 고정 — 적용 영역: eval

### /insights 마찰 대조

N/A — 리서치 기반 예방적 개선 (실측 동기는 viseo365 TC-056 의 3:3 표본 · 몰아 재기 · 프레임 0 건)

### 검증 증거

- `python3 -m unittest discover -s harness/evals/perf-compare` → `Ran 36 tests … OK`
- 틀린 사본: 동순위 무시 사본 `FAILED (failures=1)` · 추세 감지 끈 사본 `FAILED (failures=2)`
- `scripts/validate-plugin.py` 전체 → `Exit: 0`

<!-- markdownlint-disable-next-line MD024 -->
### PR

- 미생성 — 사용자 지시로 커밋 · 푸시 보류 (`feat/perf-compare` 작업 트리)

### 2026-11-08 (2) — 한 스킬로 통합 · 스택 문서 추가

**결정:** 스택별 어댑터 스킬(`flutter-perf-probe` 등)을 키트마다 두지 않고 `perf-compare` 하나에 `references/stacks/` 를 둔다. 같은 원칙이 키트마다 복사되면 형제 스킬 비대칭(§8.8)이 생기기 때문이다.

| # | 제목 | URL | 유형 | 결과 |
| --- | ------ | ----- | ------ | ------ |
| 1 | Claude Code 플러그인 의존성 | <https://code.claude.com/docs/en/plugins/dependencies.md> | 공식 | 채택 (구조 판단 근거) |
| 2 | 마켓플레이스 안 심볼릭 링크 공유 | <https://code.claude.com/docs/en/plugins/host-marketplace.md> | 공식 | 보류 — git 호스팅에서만 교차 플러그인 링크 유지, 로컬 경로 설치에서는 건너뜀 |
| 3 | criterion CSV 출력 · 명령줄 옵션 | <https://bheisler.github.io/criterion.rs/book/user_guide/csv_output.html> | 공식 | 채택 — JSON 은 내부 구현, `raw.csv` 열 정의 사용 |
| 4 | hyperfine README | <https://github.com/sharkdp/hyperfine> | 공식 | 채택 |
| 5 | Lighthouse 변동성 · CLI | <https://github.com/GoogleChrome/lighthouse/blob/main/docs/variability.md> | 공식 | 채택 — 5 회 중앙값 |
| 6 | INP · TBT | <https://web.dev/articles/inp> | 공식 | 채택 |
| 7 | k6 열린 · 닫힌 모델 · constant-arrival-rate · handleSummary | <https://grafana.com/docs/k6/latest/using-k6/scenarios/concepts/open-vs-closed/> | 공식 | 채택 — `dropped_iterations` 는 원문 미확인이라 뺌 |
| 8 | Vite CLI · wrk README | <https://vite.dev/guide/cli> | 공식 | 채택 |

- **DEFERRED to phase-1 (guide-kaizen):** `skill-design-guide.md` §8.9 의 "킷은 따로 설치되어 harness 파일을 읽지 못한다" 는 런타임 파일 읽기로는 여전히 맞지만, 설치 묶음은 `plugin.json` 의 `dependencies` 로 선언할 수 있다 ("Besides `claude plugin install`, these operations also install any missing declared dependency."). 형제 규약 숫자 복제 방식을 재검토할 근거다
- 검증: 알려진 답 — criterion `raw.csv` 파서 세 줄 사본 → 400.0 (기대 400) · `validate-plugin.py` 전체 `Exit: 0` · 단위 테스트 36 개 OK

### 2026-11-08 (3) — perf-kit 으로 분리 · 스택 킷 의존성

- `perf-compare` 를 harness 에서 떼어 훅 없는 `perf-kit` 으로 옮겼다. harness 를 의존성으로 걸면 harness 훅 7 개가 함께 켜지기 때문이다
- `flutter-toolkit` · `rust-kit` · `react-kit` · `backend-kit` 의 `plugin.json` 에 `"dependencies": ["perf-kit"]`. 레포 태그 형식(`킷/vX.Y.Z`)이 공식 버전 범위 해석 형식(`이름--v버전`)과 달라 버전 범위는 걸지 않았다
- 검증: `claude plugin validate` 5 개 플러그인 · 마켓플레이스 통과, 양성 대조로 `dependencies: [123]` · `"perf-kit"`(문자열) 사본이 각각 `Validation failed` · `validate-plugin.py` 15 개 킷 `Exit: 0`
- 남은 일: 카이젠 오케스트레이터에 perf-kit 단계가 없다 — 이후 `perf-compare` 개선은 수동 카이젠으로 돈다

## 2026-12-20

**트리거:** manual — 사용자 요청 「QA 를 카이젠이 필요하지 않냐」 (대상: `harness/agents/qa-evaluator.md` 의 마무리 단계 · 피드백 검증, 가지 `chore/evaluator-kaizen-1220`)
**모드:** 피드백 분석 + 리서치 (2026-11-08 ~ 12-20 평가자 피드백 720 건)

### 피드백에서 센 것 (2026-12-20)

- 판정: APPROVE 619(86%) · REJECT 99 · BLOCKED 2. 최근 10 건은 9:1 — 문턱을 낮추는 개선은 하지 않는다
- 형식 밖 값: `outcome` 56 건 · `l3_coverage` 30 건 · `cross_diagnosis_by` 17 건. 통과인데 통과 수가 전체보다 적은 315 건 중 사유 칸으로 수가 맞는 것은 19 건
- `cross_diagnosis_by: pending-parent` 로 남은 것 634 건(88%). `repeat_count` · `regression_link` 는 0 건
- 자기진단 체크리스트가 참인 것 31 건(4%) — `contract_misinterpret` 14 · `evidence_missing` 8 · `l3_unreached` 7 · `perspective_gap` 6
- 평가자가 남긴 처방 993 개는 대부분 계약 쪽이다(측정 방식 불일치 358 · 판별력 미기재 125 · 검증 경로 미기재 109 · 측정 환경 오염 87 · 범위 미명시 81) — 계약 카이젠 입력으로 넘긴다

<!-- markdownlint-disable-next-line MD024 -->
### 조사한 소스

Codex 리서치 2 회 — 1 차 `gpt-6-luna`, 재검토 `gpt-6.1-sol` (재검토가 셸 `curl` 로 원문을 다시 가져와 인용을 대조했다).

| # | 제목 | URL | 유형 | 신뢰도 | 결과 |
| --- | ------ | ----- | ------ | -------- | ------ |
| 1 | Demystifying evals for AI agents (Anthropic) | <https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents> | 공식 `[dated: 2026-01-09]` | 높음 | 채택 |
| 2 | Effective harnesses for long-running agents (Anthropic) | <https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents> | 공식 `[dated: 2025-11-26]` | 높음 | 채택 |
| 3 | Evaluate agent workflows (OpenAI) | <https://developers.openai.com/api/docs/guides/agent-evals> | 공식 | 높음 | 채택 (마무리 확인) · 보류 (증거 다시 쓰기 근거로는 범위가 다름) |
| 4 | Why SWE-bench Verified no longer measures frontier coding capabilities (OpenAI) | <https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/> | 공식 `[dated: 2026-02-23]` | 높음 | 보류 — 다음 묶음(구현 결함 아닌 거부) 근거 |
| 5 | Gradle Build Cache | <https://docs.gradle.org/current/userguide/build_cache.html> | 공식 | 높음 | 보류 — 다음 묶음(지난 증거 다시 쓰기 조건) 근거 |
| 6 | Large Language Models are Inconsistent and Biased Evaluators | <https://arxiv.org/abs/2405.01724> | `[preprint]` `[dated: 2024-05]` | 중간 | 기각 — 요약 평가(SummEval) 대상이라 코드 계약 평가 근거로 부족 |

<!-- markdownlint-disable-next-line MD024 -->
### 채택한 인사이트

- **마무리는 바깥 상태로 확인:** 원문 "grade what the agent produced" · "deterministic graders where possible" (소스 1), "mark a feature as complete without proper testing" (소스 2) — 평가자가 「다 했다」 고 적는 대신 스크립트가 결과 파일 · 완료 표시 · 피드백 저장을 본다 — 적용 영역: script + agent
- **통과 수가 전체와 다르다고 바로 오류로 보지 않는다:** 재검토 권장 — 필수 · 해당 없음 구분과 사유를 본다 — 통과 수 + 사유 칸 세 개의 합이 전체와 같은지로 검증 — 적용 영역: script + schema
- **효과 크기 근거 없음:** 마무리 확인 · 값 검증이 평가 품질을 얼마나 올리는지 잰 공개 실험은 찾지 못했다. 다음 카이젠에서 같은 720 건 기준 수(형식 밖 값 · 교차 진단 대기 비율)를 다시 세어 비교한다

<!-- markdownlint-disable-next-line MD024 -->
### /insights 마찰 대조

- 「스킬 호출 증거」 (하지 않은 것을 했다고 보고) — 마무리 확인 스크립트의 끝 줄을 평가자 보고에 그대로 옮기게 했다
- 데이터 풀 파일(`.harness/.meta/kaizen-data-pool.md`)은 없었다 — 이번 세션에서 직접 센 QA 기록(30 일 126 시간 · 1,357 회)을 대신 썼다

<!-- markdownlint-disable-next-line MD024 -->
### 검증 증거

- 계약 `evaluator-kaizen-1220` (조건 22) — 계약 검토 1 회(지적 6 건 반영) → 구현 평가 1 회차 APPROVE (통과 19 · 해당 없음 3)
- `bash harness/evals/kaizen/feedback-system/finish-check-test.sh` → `finish-check-test: pass=31 fail=0` (평가 때 26 — 교차 진단 뒤 5 줄 보강)
- 검사 자리 22 곳을 하나씩 무력화한 사본 → 시험이 22 곳 모두 잡음
- 교차 진단(부모가 띄움): 판정을 뒤집을 근거 없음. 시험이 못 잡는 변형 5 개를 찾았다(다른 계약의 피드백을 이 계약 것으로 셈 · 다른 스킬의 피드백 · `skill` 낱말 검사 · 여러 건 중 첫 건만 읽음 · `contract_path` 없는 피드백) — 앞의 넷은 시험 5 줄을 더해 잡고, 마지막은 바꿔도 결과가 같아 가를 수 없다
- 새 값 검사를 실제 기록 720 건에 → 걸림 360 건 (통과 수 맞춤 296 · `outcome` 56 · `l3_coverage` 30 · `cross_diagnosis_by` 17), 따로 센 답과 일치
- `python3 scripts/run-kaizen-assertions.py` → `Total: 14 passed, 0 failed` · `scripts/validate-plugin.py harness` → `Exit: 0`

### 다음 묶음으로 넘긴 것 (2026-12-20)

- 측정 한 번에 돌리기(검사 목록)를 기본으로 — 평가자가 시험 · 빌드를 기다리는 시간이 평가 시간의 37%
- 재평가 때 지난 증거 다시 쓰기의 조건 — 같은 커밋만으로는 부족하고 입력(소스 · 시험 · 설정 · 명령 · 도구 판)이 같아야 한다 (소스 5)
- 평가 전 절차 사전 확인 — 구현 평가 거부 71 건 중 41 건이 구현 결함이 아니었다
- 계약 카이젠 — 처방 993 개와 계약 검토 거부 분류가 입력

## 2026-12-20 (둘째 묶음)

**트리거:** manual — 사용자 요청 「남은거 ㄱ」 (첫 묶음이 넘긴 평가 전 절차 사전 확인 · 지난 증거 다시 쓰기 조건, 가지 `chore/evaluator-kaizen-1220b`)
**모드:** 거부 기록 분석 (새 리서치 없음 — 첫 묶음의 소스 5 를 채택으로 올림)

### 거부 기록에서 센 것 (2026-12-20 둘째 묶음)

- 구현 평가 거부 71 건: 구현 결함 없음 41 건 · 절차 위반이 든 것 30 건(낱말로 세면 개정 동의 18 · 증거 없음 17 · 범위 밖 8 · 커밋 안 됨 6)
- 계약 검토 거부 163 건의 지적 1,092 개: 측정이 조건 문장을 다 안 잼 347(32%) · 구현 전 이미 통과하거나 통과할 수 없음 181 · 모호 173 · 요구 누락 125 ·
  측정 명령이 안 돎 114 · 조건끼리 어긋남 75 · 수치나 이름 틀림 55 · 형식 22 — 계약 카이젠 입력
- 실제 개정 파일 466 개에 개정 확인을 돌린 수: 「정해진 낱말이 있어야 한다」 로 재면 74 개가 걸리고 대부분 글로 풀어 쓴 정당한 동의였다 → 「동의 줄이 없거나 미확인 표시」 로 좁혀 38 개

<!-- markdownlint-disable-next-line MD024 -->
### 채택한 인사이트

- **결과를 만든 입력이 모두 같을 때만 다시 쓴다:** Gradle Build Cache (<https://docs.gradle.org/current/userguide/build_cache.html>, 첫 묶음 소스 5) — 재평가가 계약 · 개정 ·
  바뀐 파일만 보던 것에 측정 스크립트 내용 지문을 더했다 — 적용 영역: script + reference
- **평가자를 띄우기 전에 싼 검사부터:** 절차 결함은 스크립트가 0.44 초에 잡는다(끝난 계약에 실측) — 적용 영역: script + skill
- **보류:** 평가자가 분기마다 변형을 직접 만들어 넣어 보기 — 평가 한 회의 비용이 늘어 이번에는 하지 않았다

<!-- markdownlint-disable-next-line MD024 -->
### 검증 증거

- 계약 `evaluator-kaizen-1220b` (조건 22) — 계약 검토 1 회(지적 5 건 반영) → 구현 평가 1 회차 APPROVE (통과 19 · 해당 없음 3)
- `bash harness/evals/measure/qa-precheck-test.sh` → `qa-precheck-test: pass=58 fail=0`
- 확인 자리 28 곳을 하나씩 무력화한 사본 → 시험이 28 곳 모두 잡음 (계약 검토 전 23 곳 — 못 돌림 네 경우가 종료 코드만 보던 것을 보강)
- 새 스크립트를 이 계약 자신에 → `qa-precheck: ok=8 missing=0 invalid=0 skip=1` 종료 코드 0
- 교차 진단(부모가 띄움): 오판 · 공허한 통과 없음. 조용히 꺼지는 입력 넷을 찾았다(아래 넘긴 것)
- `python3 scripts/run-kaizen-assertions.py` → `Total: 14 passed, 0 failed` · `scripts/validate-plugin.py harness` → `Exit: 0`

### 다음 묶음으로 넘긴 것 (2026-12-20 둘째 묶음)

- `qa-precheck.sh`: 기준 커밋 구간이 비면 `OK scope` 를 낸다 · 봉인 시각(`locked_at`)은 있는데 지문 줄이 없으면 `SKIP` · 범위 절은 있는데 블록 첫 줄을 못 읽으면 `SKIP`
- `qa-reeval-scope.sh`: 공통 측정 파일을 못 읽으면 지문 비교를 건너뛰고 지난 증거를 다시 쓴다
- 평가자 안내문 Step 1.3 의 `[미검증]` 표기에 접미가 없다
- 측정 한 번에 돌리기(검사 목록)를 계약의 기본으로 — 계약 카이젠에서

## 2026-12-20 (계약 카이젠)

새 외부 조사는 하지 않았다. 근거는 이 저장소의 계약 검토 거부 기록과 앞 묶음 교차 진단이다. 효과 크기는 주장하지 않는다.

### 계약 검토 거부 사유에서 센 것 (2026-12-20 계약 카이젠)

| 갈래 | 건수 | 기계로 잡을 수 있나 |
| --- | --- | --- |
| 측정이 조건을 다 재지 못함 | 354 | 일부 — 정규식 한계 약 53 · 이름만 봄 약 39. 뜻 차이 약 140 은 사람 판단 |
| 대조 없음 · 구현 전 이미 통과 · 공허한 0 | 184 | 대조 없음 약 70 · 빈 입력 통과 약 70 · 구현 전 통과 약 35 |
| 모호한 문장 | 176 | 아니오 |
| 빠진 조건 | 125 | 아니오 |
| 환경 · 흔들림 | 118 | 아니오 |
| 조건끼리 어긋남 | 76 | 아니오 |
| 계약 문장 · 숫자가 실측과 어긋남 | 55 | 아니오 |

이번에는 「대조 없음」 하나만 잡았다. 글로만 있던 규칙이라 훅 한 판정으로 옮길 수 있었다.

### 새 판정을 실제 계약에 돌린 것 (2026-12-20 계약 카이젠)

- 11-20 뒤 계약 566 개 가운데 416 개 · 조건 1,141 개가 걸린다
- 셸 비교 꼴을 더하기 전 판(407 개 · 1,047 개)으로 표본 12 개를 읽으니 진짜 7 · 헛잡힘 3 · 불명 2 였다. 헛잡힘이 있어 막지 않고 경고만 한다
- 다른 프로젝트의 끝난 계약 하나(조건 20)를 손으로 세어 답 다섯을 정하고 훅 출력과 맞췄다. 계약 검토와 구현 평가의 평가자가 각각 따로 세어 같은 다섯이 나왔다
- 계약 검토가 봉인 전에 찾은 것: 「0 이 아니다 · 0 초과」 를 헛잡음, 셸 비교(`-eq 0`)를 놓침 — 둘 다 고치고 시험으로 잠갔다
- 못 잡는 꼴: `영(0)` 처럼 숫자 꼴이 아닌 표현, 대조 낱말만 적고 실제로 재지 않은 측정

### 다음 묶음으로 넘긴 것 (2026-12-20 계약 카이젠)

- 절차 확인이 CRLF 줄 끝 · 물결 울타리 계약의 범위 블록을 못 읽는다(위반으로 나온다)
- 빈 입력 통과(약 70) · 구현 전 통과(약 35)를 기계로 찾는 방법 — 기준 사본에서 측정을 미리 돌려 보는 길이 후보다
- 검사 목록을 계약의 기본으로 두는 것 — 검사 도구가 없는 기계가 있어 선택 사항으로 둔다
