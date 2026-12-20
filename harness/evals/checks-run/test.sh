#!/usr/bin/env bash
# checks-run.sh 시험 — 가짜 tig 로 갈래마다 출력과 종료 코드를 잰다. tig 가 없는 CI 에서도 돈다.
# 사용법: test.sh [<checks-run.sh 경로>]
set -u
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
SUT=${1:-$HERE/../../scripts/checks-run.sh}
[ -f "$SUT" ] || { echo "STOP 대상 스크립트가 없다: $SUT"; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "STOP python3 가 없다"; exit 2; }
W=$(mktemp -d "${TMPDIR:-/tmp}/checks-run-test.XXXXXX") || exit 2
trap 'rm -rf "$W"' EXIT
pass=0; fail=0
h16() { python3 -c "import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest()[:16])" "${1}"; }

# 가짜 tig: FAKE_MODE 에 따라 정해 둔 줄을 낸다. 받은 인자와 실행 폴더를 FAKE_LOG 에 적는다.
cat > "$W/tig" <<'FAKE'
#!/usr/bin/env bash
echo "args=$* cwd=$(pwd -P)" >> "$FAKE_LOG"
case "${FAKE_MODE:-ok}" in
  ok)   echo '{"id":"스크립트-01","status":"passed","duration_ms":12,"log":"/l/1","recorded":true}'
        echo '{"id":"오류-01.a","status":"reused","saved_ms":300,"log":"/l/2"}'
        echo '{"status":"summary","total":2,"passed":1,"reused":1,"failed":0,"duration_ms":15}'; exit 0 ;;
  bad)  echo '{"id":"스크립트-01","status":"passed","duration_ms":12,"log":"/l/1","recorded":true}'
        echo '{"id":"오류-01.a","status":"failed","reason":"exit","exit_code":1,"duration_ms":3,"log":"/l/2","err_log":"/l/2e","stdout_tail":"","stderr_tail":""}'
        echo '{"status":"summary","total":2,"passed":1,"reused":0,"failed":1,"duration_ms":15}'; exit 1 ;;
  cut)  echo '{"id":"스크립트-01","status":"passed","duration_ms":12,"log":"/l/1","recorded":true}'; exit 0 ;;
  fmt)  echo 'tig: 검사 목록 형식 오류' >&2; exit 64 ;;
esac
FAKE
chmod +x "$W/tig"

mk() {  # mk <이름> — 계약 폴더와 목록을 만들고 계약 경로를 낸다. 지문은 실제 목록에서 잰다
  local d="$W/${1}/.harness"; mkdir -p "$d/.meta/s"
  printf '%s\n' '{"checks":[{"id":"스크립트-01","run":["true"]},{"id":"오류-01.a","run":["true"]}]}' > "$d/.meta/s/checks.json"
  local h; h=$(h16 "$d/.meta/s/checks.json")
  { echo '---'; echo 'slug: s'; echo '---'; echo; echo '## 배경'; echo
    echo '- 검사 목록 .meta/s/checks.json sha256:0000000000000000 (서술 줄 — 들여쓰지 않아 가리킴이 아니다)'; echo
    echo '## Script'; echo
    echo '- [ ] 스크립트-01: 첫 조건 [exact]'
    echo "  측정: 검사 목록 .meta/s/checks.json sha256:$h 의 같은 번호 줄"
    echo '## Error'; echo
    echo '- [ ] 오류-01: 둘째 조건 [exact]'
    echo "  측정: 검사 목록 .meta/s/checks.json sha256:$h 의 \`오류-01.a\` 줄"
  } > "$d/sprint-contract-s.md"
  echo "$d/sprint-contract-s.md"
}
t() {  # t <이름> <기대 종료 코드> <기대 글자(확장 정규식)> -- <명령…>
  local name="${1}" want="${2}" pat="${3}"; shift 4
  local out rc; out=$("$@" 2>&1); rc=$?
  if [ "$rc" = "$want" ] && printf '%s\n' "$out" | grep -qE -- "$pat"; then
    pass=$((pass+1)); echo "PASS $name"
  else
    fail=$((fail+1)); echo "FAIL $name — rc=$rc (기대 $want), 기대 글자 /$pat/"; printf '%s\n' "$out" | sed 's/^/    /'
  fi
}
export FAKE_LOG="$W/fake.log"; : > "$FAKE_LOG"
P="$W/proj"; mkdir -p "$P"

CF=$(mk ok)
t 통과-합계      0 '^checks-run: total=2 passed=1 reused=1 failed=0 ' -- env TIG_BIN="$W/tig" FAKE_MODE=ok bash "$SUT" "$CF" "$P"
t 통과-줄        0 '^PASS 스크립트-01 duration_ms=12$' -- env TIG_BIN="$W/tig" FAKE_MODE=ok bash "$SUT" "$CF" "$P"
t 다시씀-줄      0 '^REUSED 오류-01\.a saved_ms=300$' -- env TIG_BIN="$W/tig" FAKE_MODE=ok bash "$SUT" "$CF" "$P"
: > "$FAKE_LOG"; env TIG_BIN="$W/tig" FAKE_MODE=ok bash "$SUT" "$CF" "$P" >/dev/null 2>&1
t 한번-실행      0 '^1$' -- sh -c 'grep -c . "$FAKE_LOG"'
t 프로젝트-폴더  0 "args=verify .*/ok/\.harness/\.meta/s/checks\.json cwd=$(cd "$P" && pwd -P)\$" -- cat "$FAKE_LOG"
t 실패-줄        1 '^FAIL 오류-01\.a reason=exit exit_code=1 log=/l/2$' -- env TIG_BIN="$W/tig" FAKE_MODE=bad bash "$SUT" "$CF" "$P"
t 실패-합계      1 '^checks-run: total=2 passed=1 reused=0 failed=1 ' -- env TIG_BIN="$W/tig" FAKE_MODE=bad bash "$SUT" "$CF" "$P"
t 잘린-결과      2 '^TIG_PARTIAL ' -- env TIG_BIN="$W/tig" FAKE_MODE=cut bash "$SUT" "$CF" "$P"
t 형식-오류      2 '^TIG_ERROR exit=64 ' -- env TIG_BIN="$W/tig" FAKE_MODE=fmt bash "$SUT" "$CF" "$P"
t tig-없음       2 '^NOTIG ' -- env TIG_BIN="$W/없는-tig" bash "$SUT" "$CF" "$P"
t 계약-없음      2 '^USAGE checks-run.sh ' -- env TIG_BIN="$W/tig" bash "$SUT" "$W/없는-계약.md" "$P"
t 폴더-없음      2 '^USAGE 프로젝트 폴더' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$W/없는-폴더"

CF=$(mk changed); echo ' ' >> "$W/changed/.harness/.meta/s/checks.json"; : > "$FAKE_LOG"
t 목록-바뀜      1 '^CHECKS_CHANGED recorded=[0-9a-f]{16} actual=[0-9a-f]{16} ' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"
t 바뀌면-안돌림  1 '^0$' -- sh -c 'grep -c . "$FAKE_LOG"'

CF=$(mk none); grep -v '^  측정' "$CF" > "$CF.t" && mv "$CF.t" "$CF"
t 목록-없는-계약 3 '^NOCHECKS ' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"

CF=$(mk missing); rm "$W/missing/.harness/.meta/s/checks.json"
t 목록-파일-없음 2 '^CHECKS_MISSING ' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"

CF=$(mk two); echo '  측정: 검사 목록 .meta/s/other.json sha256:1111111111111111 의 줄' >> "$CF"
t 가리킴-둘      2 '^CHECKS_AMBIGUOUS ' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"

CF=$(mk badjson); L="$W/badjson/.harness/.meta/s/checks.json"; echo '{"checks": [' > "$L"
H=$(h16 "$L"); sed -E "s/sha256:[0-9a-f]{16} 의/sha256:$H 의/" "$CF" > "$CF.t" && mv "$CF.t" "$CF"
t 목록-JSON-아님 2 '^CHECKS_BADJSON ' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"

CF=$(mk unknown); L="$W/unknown/.harness/.meta/s/checks.json"
printf '%s\n' '{"checks":[{"id":"스크립트-01","run":["true"]},{"id":"없는-09","run":["true"]}]}' > "$L"
H=$(h16 "$L"); sed -E "s/sha256:[0-9a-f]{16} 의/sha256:$H 의/" "$CF" > "$CF.t" && mv "$CF.t" "$CF"; : > "$FAKE_LOG"
t 모르는-번호    1 '^CHECKS_UNKNOWN_ID 없는-09$' -- env TIG_BIN="$W/tig" bash "$SUT" "$CF" "$P"

# 진짜 tig 가 있으면 한 번 실제로 돌려 본다 (없으면 건너뛰고 그 사실을 적는다)
if command -v tig >/dev/null 2>&1 && tig stats >/dev/null 2>&1; then
  CF=$(mk real); L="$W/real/.harness/.meta/s/checks.json"
  printf '%s\n' '{"checks":[{"id":"스크립트-01","run":["sh","-c","echo hi"],"expect":{"stdout_is":"hi"}},{"id":"오류-01.a","run":["sh","-c","exit 3"],"expect":{"exit":3}}]}' > "$L"
  H=$(h16 "$L"); sed -E "s/sha256:[0-9a-f]{16} 의/sha256:$H 의/" "$CF" > "$CF.t" && mv "$CF.t" "$CF"
  t 진짜-tig       0 '^checks-run: total=2 passed=2 reused=0 failed=0 ' -- env TIG_HOME="$W/tighome" bash "$SUT" "$CF" "$P"
  printf '%s\n' '{"checks":[{"id":"스크립트-01","run":["sh","-c","echo no"],"expect":{"stdout_is":"hi"}},{"id":"오류-01.a","run":["sh","-c","exit 3"],"expect":{"exit":3}}]}' > "$L"
  H=$(h16 "$L"); sed -E "s/sha256:[0-9a-f]{16} 의/sha256:$H 의/" "$CF" > "$CF.t" && mv "$CF.t" "$CF"
  t 진짜-tig-실패  1 '^FAIL 스크립트-01 reason=stdout ' -- env TIG_HOME="$W/tighome" bash "$SUT" "$CF" "$P"
else
  echo "SKIP 진짜-tig (tig 가 없다 — 가짜 tig 시험만 돌았다)"
fi

echo "checks-run-test: pass=$pass fail=$fail"
[ "$fail" = 0 ] && [ "$pass" -ge 19 ]
