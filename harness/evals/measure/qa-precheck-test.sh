#!/usr/bin/env bash
# 평가 전 절차 확인(qa-precheck.sh)과 재평가 범위의 측정 스크립트 전제(qa-reeval-scope.sh)를 손으로 답을 아는 입력에 돌린다.
# QA_PRECHECK_SCRIPTS 로 스크립트 폴더를 바꿀 수 있다 — 검사 자리를 무력화한 사본으로 음성 대조를 돌릴 때 쓴다.
# 끝 줄: qa-precheck-test: pass=N fail=N.  종료 코드: 0 전부 통과 · 1 실패 있음 · 2 못 돌림

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(cd "$here/../../.." && pwd)
scripts=${QA_PRECHECK_SCRIPTS:-$root/harness/scripts}
pre=$scripts/qa-precheck.sh
scope=$scripts/qa-reeval-scope.sh
[ -f "$pre" ] && [ -f "$scope" ] && [ -f "$scripts/measure-common.sh" ] || { echo "대상 스크립트가 없다: $scripts" >&2; exit 2; }
# 사본 폴더는 제 위치에서 규약 문서를 못 찾으므로 경로를 넘긴다
[ -n "${QA_PRECHECK_SCRIPTS:-}" ] && export MEASURE_SCHEMA=$root/harness/references/contract-schema.md

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
work=$(mktemp -d "${TMPDIR:-/tmp}/qa-precheck-test.XXXXXX") || exit 2
work=$(cd "$work" && pwd -P)
trap 'rm -rf "$work"' EXIT
pass=0; fails=0

ok() { echo "PASS $1"; pass=$((pass + 1)); }
ng() { echo "FAIL $1 — $2"; fails=$((fails + 1)); }
run() { out=$(bash "$pre" "$@" 2>&1); rc=$?; }                   # run <인자…> → $out · $rc
line() { printf '%s\n' "$out" | grep -E "^[A-Z]+ $1( |\$)" | head -1; }  # line <이름> → 그 확인의 줄
want() {  # want <번호> <이름> <기대 첫 낱말> [줄에 들어 있어야 할 글자]
  local l; l=$(line "$2")
  case $l in
    "$3 $2"*) if [ -z "${4:-}" ] || printf '%s' "$l" | grep -qF -- "$4"; then ok "$1"; else ng "$1" "「$4」 없음: $l"; fi ;;
    *) ng "$1" "기대 $3 $2 / 실제 ${l:-줄 없음}" ;;
  esac
}
first() { printf '%s\n' "$out" | head -1 | cut -d' ' -f"$1"; }                   # first <칸 범위> → 출력 첫 줄의 앞 낱말
eq() { if [ "$2" = "$3" ]; then ok "$1"; else ng "$1" "기대 $2 / 실제 $3"; fi; }
fence() { printf '```%s\n' "${1:-}"; }

# shellcheck source=/dev/null
. "$scripts/measure-common.sh" || { echo "공용 측정 파일을 못 읽었다" >&2; exit 2; }

seal() {  # seal <계약> — 지금 조건 · 측정 줄로 두 지문을 다시 적는다
  local d m
  d=$(contract_digest "$1"); m=$(measurement_digest "$1")
  sed -i.bak -e "s/^conditions_digest:.*/conditions_digest: sha256:$d/" -e "s/^measurement_digest:.*/measurement_digest: sha256:$m/" "$1" && rm -f "$1.bak"
}

write_contract() {  # write_contract <파일> [범위 블록을 둘 절 제목]
  {
    printf '%s\n' '---' 'feature: "t"' 'slug: t' 'conditions: 2' 'status: active' \
      'conditions_digest: sha256:0' 'measurement_digest: sha256:0' '---' '' "## ${2:-범위 경계}" ''
    fence text; printf '%s\n' '# sprint-scope' 'src/' 'docs/*.md' 'tool'; fence; echo
    printf '%s\n' '## Logic' '' '- [ ] LG-01: 가 [exact]' '      측정: bash .harness/.meta/t/measure.sh LG-01' \
      '- [ ] LG-02: 나 [exact]' '      측정: grep -c x src/a.txt'
  } > "$1"
  seal "$1"
}

# 바탕 — 구현 저장소(repo) 와 계약 폴더(store/proj, git 저장소 store 안)
tpl=$work/tpl
mkdir -p "$tpl/repo/src" "$tpl/repo/docs/sub" "$tpl/repo/tool" "$tpl/repo/other" "$tpl/store/proj/.meta/t"
echo a > "$tpl/repo/src/a.txt"; echo d > "$tpl/repo/docs/x.md"; echo s > "$tpl/repo/docs/sub/y.md"
echo t > "$tpl/repo/tool/t.sh"; echo o > "$tpl/repo/other/o.txt"
git -C "$tpl/repo" init -q && git -C "$tpl/repo" add -A && git -C "$tpl/repo" commit -qm base
echo a2 >> "$tpl/repo/src/a.txt"; git -C "$tpl/repo" commit -qam impl
echo 'echo ok' > "$tpl/store/proj/.meta/t/measure.sh"
write_contract "$tpl/store/proj/sprint-contract-t.md"
git -C "$tpl/store" init -q && git -C "$tpl/store" add -A && git -C "$tpl/store" commit -qm seal

n=0
fresh() { n=$((n + 1)); w=$work/w$n; cp -R "$tpl" "$w"; R=$w/repo; C=$w/store/proj/sprint-contract-t.md; P=$w/store/proj; B=$(git -C "$R" rev-parse HEAD~1); }

# 1. 정상 — 전부 OK, 개정 없음만 SKIP
fresh; run "$C" "$R" --base "$B"
eq 01-종료 0 "$rc"
eq 01-끝줄 "qa-precheck: ok=8 missing=0 invalid=0 skip=1" "$(printf '%s\n' "$out" | tail -1)"
want 01-개정없음 amendment SKIP

# 2. 봉인 · 측정 줄 · 조건 수 · 상태
fresh; sed -i.bak 's/LG-01: 가/LG-01: 가나/' "$C"; run "$C" "$R"; want 02-조건문구 seal INVALID recorded=; eq 02-종료 1 "$rc"
fresh; sed -i.bak 's/grep -c x/grep -c y/' "$C"; run "$C" "$R"; want 03-측정줄 measure INVALID; want 03-봉인은그대로 seal OK
fresh; sed -i.bak 's/^conditions: 2/conditions: 3/' "$C"; run "$C" "$R"; want 04-조건수 count INVALID "frontmatter=3 actual=2"
fresh; sed -i.bak 's/^status: active/status: done/' "$C"; run "$C" "$R"; want 05-상태 status INVALID status=done; eq 05-종료 1 "$rc"
fresh; sed -i.bak -e '/^conditions_digest:/d' -e '/^measurement_digest:/d' "$C"; run "$C" "$R"
want 06-봉인없음 seal SKIP; want 06-측정지문없음 measure SKIP; eq 06-종료 0 "$rc"

# 3. 커밋 안 된 변경
fresh; echo z >> "$R/src/a.txt"; run "$C" "$R"; want 07-고친파일 commit MISSING "n=1 src/a.txt"; eq 07-종료 1 "$rc"
fresh; echo n > "$R/src/new.txt"; run "$C" "$R"; want 08-새파일 commit MISSING src/new.txt
fresh; echo z >> "$R/other/o.txt"; run "$C" "$R"; want 09-범위밖변경은안셈 commit OK; eq 09-종료 0 "$rc"
fresh; echo z >> "$R/docs/sub/y.md"; echo z >> "$R/tool/t.sh"; run "$C" "$R"; want 10-글롭과폴더이름 commit MISSING "n=2"

# 4. 범위 밖 커밋
fresh; echo z >> "$R/other/o.txt"; git -C "$R" commit -qam out; run "$C" "$R" --base "$B"
want 11-범위밖커밋 scope INVALID "outside=1 other/o.txt"; eq 11-종료 1 "$rc"
fresh; run "$C" "$R"; eq 12-base없으면범위줄없음 "" "$(line scope)"
fresh; git -C "$R" mv src/a.txt other/moved.txt; git -C "$R" commit -qm mv; run "$C" "$R" --base "$B"
want 13-옮긴파일 scope INVALID other/moved.txt

# 5. 범위 목록 — 아예 없으면(옛 계약) 건너뛰고, 표시는 있는데 못 읽으면(다른 절 · 첫 줄 오타) 위반이다
noblock() { sed -i.bak '/^# sprint-scope$/d' "$1" && rm -f "$1.bak"; }
fresh; write_contract "$C" "배경"; run "$C" "$R" --base "$B"; want 14-다른절블록 commit INVALID; want 14-범위도위반 scope INVALID; eq 14-종료 1 "$rc"
fresh; echo z >> "$R/src/a.txt"; noblock "$C"; run "$C" "$R" --base "$B"; want 15-블록없으면안막음 commit SKIP; want 15-범위도건너뜀 scope SKIP
fresh; sed -i.bak 's/^# sprint-scope$/# sprint_scope/' "$C"; run "$C" "$R"; want 15b-첫줄오타 commit INVALID

# 6. 측정 스크립트
fresh; rm "$P/.meta/t/measure.sh"; run "$C" "$R"; want 16-스크립트없음 measure_file MISSING .meta/t/measure.sh; eq 16-종료 1 "$rc"
fresh; sed -i.bak 's#bash .harness/.meta/t/measure.sh LG-01#grep -c a src/a.txt#' "$C"; seal "$C"; run "$C" "$R"
want 17-가리키는것없음 measure_file SKIP; eq 17-지문없음 "MEASURE_INPUTS=none" "$(printf '%s\n' "$out" | grep '^MEASURE_INPUTS=')"

# 7. 개정
am() { cat > "$P/sprint-amendments-t.md"; }
fresh; am <<'EOF'
## A-01 — 넓힘
- amend_direction: relaxing
- consent: anchored — 사용자 답 「허락」
EOF
run "$C" "$R"; want 18-동의있는느슨한개정 amendment OK
fresh; am <<'EOF'
## A-01 — 넓힘
- amend_direction: relaxing
EOF
run "$C" "$R"; want 19-동의없는느슨한개정 amendment INVALID A-01; eq 19-종료 1 "$rc"
fresh; am <<'EOF'
## A-01 — 넓힘
- amend_direction: unchanged
- amend_direction_oracle: relaxing measured_removed=1
- consent: unanchored
EOF
run "$C" "$R"; want 20-측정쪽느슨함과약한동의 amendment INVALID A-01
fresh; am <<'EOF'
## A-01 — 좁힘
- amend_direction: narrowing
EOF
run "$C" "$R"; want 21-좁히는개정은동의불필요 amendment OK
fresh; am <<'EOF'
## A-01 — 넓힘
**amend_direction_oracle**: `relaxing measured_removed=5`

## 사용자 동의 — A-01 (2026-09-26)
- 사용자가 허락했다
EOF
run "$C" "$R"; want 22-따로적은동의절 amendment OK
fresh; am <<'EOF'
## A-01 — 넓힘
**amend_direction_oracle**: `relaxing measured_removed=5`
EOF
run "$C" "$R"; want 22b-굵은글씨로적은방향 amendment INVALID A-01
fresh; am <<'EOF'
## A-01 — 넓힘
- amend_direction: relaxing
- consent: anchored

## A-02 — 또 넓힘
- amend_direction: relaxing
EOF
run "$C" "$R"; want 23-둘째만걸림 amendment INVALID A-02
eq 23-첫째는안걸림 0 "$(line amendment | grep -c 'A-01')"
fresh; am <<'EOF'
## A-01 — 넓힘
- amend_direction: relaxing
- consent: pending
EOF
run "$C" "$R"; want 24-동의대기 amendment INVALID A-01

# 8. 앞 회차 리포트
fresh; echo 'Verdict: REJECT' > "$P/sprint-feedback-t.md"; run "$C" "$R"; want 25-커밋안된리포트 prev_report MISSING; eq 25-종료 1 "$rc"
fresh; echo 'Verdict: REJECT' > "$P/sprint-feedback-t.md"; git -C "$w/store" add -A; git -C "$w/store" commit -qm r; run "$C" "$R"
want 26-커밋된리포트 prev_report OK; eq 26-종료 0 "$rc"
fresh; echo 'Verdict: REJECT' > "$P/sprint-feedback-t.md"; rm -rf "$w/store/.git"; run "$C" "$R"; want 27-git아닌계약폴더 prev_report SKIP

# 9. 계약 폴더가 구현 저장소 안에 있을 때 — .harness 아래는 범위 밖으로 세지 않는다
fresh; mkdir -p "$R/.harness/.meta/t"; cp "$C" "$R/.harness/sprint-contract-t.md"; cp "$P/.meta/t/measure.sh" "$R/.harness/.meta/t/"
git -C "$R" add -A; git -C "$R" commit -qm contract; run "$R/.harness/sprint-contract-t.md" "$R" --base "$B"
want 28-저장소안계약폴더 scope OK; eq 28-종료 0 "$rc"

# 9b. 구간이 비면 통과가 아니다 · 통과면 바뀐 파일 수를 찍는다
fresh; run "$C" "$R" --base "$(git -C "$R" rev-parse HEAD)"; want 28b-빈구간 scope MISSING n=0; eq 28b-종료 1 "$rc"
fresh; run "$C" "$R" --base "$B"; want 28c-파일수 scope OK n=1

# 9c. 봉인 시각은 있는데 지문 줄이 없으면 지워진 것이다 (시각도 없으면 옛 계약 — 위 06)
fresh; sed -i.bak -e '/^conditions_digest:/d' -e 's/^status: active$/status: active\nlocked_at: "2026-12-20 10:00"/' "$C" && rm -f "$C.bak"
run "$C" "$R"; want 28d-지문줄지움 seal INVALID locked_at; eq 28d-종료 1 "$rc"

# 10. 못 돌림
run; eq 29-인자없음 "2 USAGE" "$rc $(first 1)"
fresh; run "$w/none.md" "$R"; eq 30-계약없음 "2 UNREADABLE contract" "$rc $(first 1-2)"
fresh; run "$C" "$w"; eq 31-git아님 "2 UNREADABLE repo" "$rc $(first 1-2)"
fresh; run "$C" "$R" --base nosuchrev; eq 32-없는기준커밋 "2 UNREADABLE base" "$rc $(first 1-2)"

# 11. 측정 스크립트 지문 — 내용이 바뀌면 달라지고, 무관한 파일이 바뀌면 그대로
fresh; run "$C" "$R"; mi1=$(printf '%s\n' "$out" | sed -n 's/^MEASURE_INPUTS=//p')
echo x > "$P/.meta/t/log.txt"; run "$C" "$R"; mi2=$(printf '%s\n' "$out" | sed -n 's/^MEASURE_INPUTS=//p')
echo 'echo changed' > "$P/.meta/t/measure.sh"; run "$C" "$R"; mi3=$(printf '%s\n' "$out" | sed -n 's/^MEASURE_INPUTS=//p')
eq 33-지문꼴 16 "${#mi1}"; eq 34-무관한파일 "$mi1" "$mi2"
if [ "$mi1" != "$mi3" ]; then ok 35-스크립트바뀜; else ng 35-스크립트바뀜 "지문이 그대로다 $mi1"; fi

# 12. 재평가 범위 — 측정 스크립트가 바뀌면 지난 증거를 다시 쓰지 않는다
report() {  # report <지문 칸 값 | 빈 값이면 칸 없음>
  {
    printf '%s\n' '# Sprint Feedback' 'Verdict: REJECT' 'Iteration: 1' "Evaluated-Head: $(git -C "$R" rev-parse HEAD)" 'Amendments-Sha256: none'
    [ -n "$1" ] && echo "Measure-Inputs-Sha256: $1"
    printf '%s\n' '' '## Contract Fingerprint' "- sha256: $(shasum -a 256 "$C" | cut -d' ' -f1)" '' '## Results' '- [x] LG-01 PASS — 가' '- [ ] LG-02 FAIL — 나'
  } > "$P/sprint-feedback-t.md"
}
reuse() { bash "$scope" "$P/sprint-feedback-t.md" "$R" "$C" 2>&1 | grep '^REUSE='; }
fresh; run "$C" "$R"; mi=$(printf '%s\n' "$out" | sed -n 's/^MEASURE_INPUTS=//p')
report "$mi"; eq 36-입력같음 "REUSE=yes reason=ok" "$(reuse)"
eq 37-지금지문줄 "MEASURE_INPUTS=$mi" "$(bash "$scope" "$P/sprint-feedback-t.md" "$R" "$C" 2>&1 | grep '^MEASURE_INPUTS=')"
echo 'echo changed' > "$P/.meta/t/measure.sh"; eq 38-측정스크립트바뀜 "REUSE=no reason=measure-inputs-changed" "$(reuse)"
report ""; eq 39-옛리포트는안견줌 "REUSE=yes reason=ok" "$(reuse)"

# 13. 공용 측정 파일을 못 읽으면 지문을 모른다 — 직전 리포트에 칸이 있으면 다시 쓰지 않는다
lone=$work/lone; mkdir -p "$lone"; cp "$scope" "$lone/"
reuse_lone() { bash "$lone/$(basename "$scope")" "$P/sprint-feedback-t.md" "$R" "$C" 2>&1 | grep '^REUSE='; }
fresh; report 0123456789abcdef; eq 40-지문모름 "REUSE=no reason=measure-inputs-unknown" "$(reuse_lone)"
report ""; eq 41-지문모름옛리포트 "REUSE=yes reason=ok" "$(reuse_lone)"

echo "qa-precheck-test: pass=$pass fail=$fails"
[ "$fails" -eq 0 ]
