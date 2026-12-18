#!/bin/bash
# 시험 묶어 재기 — 시험 파일마다 한 번만 돌리고, 지목한 시험 이름마다 판정을 한 줄씩 낸다.
# 규칙은 harness/references/contract-schema.md §측정 관례 > 시험 묶어 재기 에 있다. 여기서는 그 규칙을 실행만 한다.
#
# 쓰는 법: qa-test-batch.sh --out <기록 폴더> [--cmd '<실행기>'] [--fail-mark '<실패 표시>'] [-n '<시험 이름>']... <시험 파일>...
#   --cmd        파일 하나를 붙여 돌릴 명령. 기본: pubspec.yaml 이 있고 fvm 이 있으면 `fvm flutter test --reporter expanded`,
#                fvm 이 없으면 `flutter test --reporter expanded`. 그 밖의 실행기는 이름별 결과를 찍는 형식으로 직접 준다
#   --fail-mark  실패한 시험 줄에 붙는 글자. 기본 `[E]` (Flutter expanded 형식)
#   -n           판정할 시험 이름 (글자 그대로 찾되, 바로 뒤가 글자 · 숫자 · _ 인 자리는 다른 이름으로 본다). 여러 번 준다
#   --no-reuse   남은 기록이 있어도 다시 돌린다
#
# 기록 다시 쓰기 (2026-12-18): 파일마다 «코드 상태 지문 + 명령 + 파일 경로» 로 열쇠를 만들고, 통과한(rc=0) 실행을
#   <공통 git 폴더>/harness-test-records/<열쇠>.log 에 남긴다. 같은 열쇠의 기록이 있으면 돌리지 않고 그 기록으로 판정한다.
#   구현 쪽이 이 스크립트로 돌려 둔 시험을 평가자가 다시 돌리지 않게 하려는 것이다 — 코드가 한 글자라도 다르면 지문이 바뀐다.
#   지문 = HEAD + 커밋 안 한 차이(git diff HEAD --binary) + git 이 무시하지 않는 추적 안 된 파일(경로 · 내용).
#   시험 실행이 스스로 다시 쓰는 GeneratedPluginRegistrant.* 만 지문에서 뺀다. qa-reeval-scope.sh 는 *.g.dart · *.freezed.dart
#   도 빼지만 여기서는 넣는다 — 생성 코드가 바뀌면 시험 결과도 바뀔 수 있다.
#   실패한 실행은 남기지 않는다(다시 돌려 볼 수 있게). 끝나기 전에 끊긴 실행도 남지 않는다 — 끝난 뒤에만 기록을 옮긴다.
#
# 출력 (화면에는 이것만):
#   FILE <파일> rc=<종료 코드> last=<마지막 진행 줄> log=<기록 경로> [reused=<다시 쓴 기록 경로>]
#   NAME <이름> PASS lines=<줄 수>          — 이름 줄이 있고 그 줄 중 실패 표시가 0 개
#   NAME <이름> FAIL lines=<줄 수> failed=<실패 줄 수>
#   NAME <이름> MISSING                     — 어느 기록에도 그 이름이 0 번 (파일 통째 실행이 통과해도 FAIL 로 읽는다)
#   SUMMARY files=<수> file_fail=<rc≠0 파일 수> names=<수> pass=<수> fail=<수> missing=<수> reused=<다시 쓴 파일 수>
# 종료 코드: 실패 파일 · FAIL · MISSING 이 하나라도 있으면 1, 인자 오류면 2, 아니면 0.

set -u
OUT=""; CMD=""; MARK='[E]'; NAMES=(); FILES=(); REUSE=1
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT=${2:-}; shift 2 ;;
    --cmd) CMD=${2:-}; shift 2 ;;
    --fail-mark) MARK=${2:-}; shift 2 ;;
    -n) NAMES+=("${2:-}"); shift 2 ;;
    --no-reuse) REUSE=0; shift ;;
    -h|--help) sed -n '2,29p' "$0"; exit 0 ;;
    *) FILES+=("$1"); shift ;;
  esac
done
[ -n "$OUT" ] && [ ${#FILES[@]} -gt 0 ] || { echo "qa-test-batch: --out 과 시험 파일 1 개 이상이 필요하다" >&2; exit 2; }
if [ -z "$CMD" ]; then
  if [ -f pubspec.yaml ] && command -v fvm >/dev/null 2>&1; then CMD='fvm flutter test --reporter expanded'
  elif [ -f pubspec.yaml ]; then CMD='flutter test --reporter expanded'
  else echo "qa-test-batch: 실행기를 정할 수 없다 — --cmd 를 준다" >&2; exit 2; fi
fi
mkdir -p "$OUT" || exit 2

sha() { shasum -a 256 | cut -d' ' -f1; }
# 코드 상태 지문 — git 저장소 밖이면 비우고 기록을 쓰지 않는다
FP=""; REC_DIR=""
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -n "$TOP" ] && HEAD=$(git -C "$TOP" rev-parse -q --verify HEAD); then
  DIFF=$(git -C "$TOP" diff HEAD --binary -- ':/' ':(exclude,glob)**/GeneratedPluginRegistrant.*' | sha)
  # 이 스크립트의 기록 폴더(--out)가 저장소 안이면 그 안의 기록은 지문에서 뺀다 — 돌릴 때마다 지문이 바뀐다
  OUT_REL=$(cd "$OUT" && pwd); OUT_REL=${OUT_REL#"$TOP"/}
  # 경로 목록과 내용 지문을 git 한 번으로 낸다 — 파일마다 shasum 을 부르면 추적 안 된 파일이 많은 저장소에서 수 초가 든다
  UNTR_LIST=$(git -C "$TOP" ls-files -o --exclude-standard | LC_ALL=C sort | while IFS= read -r u; do
    case "$(basename "$u")" in GeneratedPluginRegistrant.*) continue ;; esac
    case "$u" in "$OUT_REL"/*) continue ;; esac
    printf '%s\n' "$u"
  done)
  UNTR=$( { printf '%s\n' "$UNTR_LIST"; [ -n "$UNTR_LIST" ] && printf '%s\n' "$UNTR_LIST" | (cd "$TOP" && git hash-object --stdin-paths 2>/dev/null); } | sha)
  FP="$HEAD-$DIFF-$UNTR"
  REC_DIR="$(cd "$TOP" && cd "$(git rev-parse --git-common-dir)" && pwd)/harness-test-records"
  mkdir -p "$REC_DIR" 2>/dev/null || REC_DIR=""
fi

file_fail=0; reused=0; i=0
for f in "${FILES[@]}"; do
  i=$((i + 1))
  log="$OUT/$i-$(basename "$f").log"
  rec=""; hit=""
  if [ -n "$REC_DIR" ]; then
    rel=$(cd "$(dirname "$f")" 2>/dev/null && printf '%s/%s' "$(pwd)" "$(basename "$f")")
    rel=${rel#"$TOP"/}
    rec="$REC_DIR/$(printf '%s\n%s\n%s\n' "$FP" "$CMD" "$rel" | sha).log"
    # 끝 줄 `rc: 0` 이 있는 기록만 다시 쓴다
    [ "$REUSE" = 1 ] && [ -f "$rec" ] && [ "$(tail -1 "$rec")" = "rc: 0" ] && hit=1
  fi
  if [ -n "$hit" ]; then
    rc=0; reused=$((reused + 1))
    LC_ALL=C awk 'NR==1, /^--- 출력 ---$/ { next } { print }' "$rec" | sed '$d' > "$log"
  else
    # shellcheck disable=SC2086  # CMD 는 낱말로 쪼개져야 하는 명령이다
    $CMD "$f" > "$log.raw" 2>&1
    rc=$?
    # 색 코드와 줄 되돌림을 지운다 — 남겨 두면 한글 이름이 든 기록을 grep 이 바이너리로 보고 0 을 낸다
    LC_ALL=C sed -e $'s/\x1b\\[[0-9;]*[A-Za-z]//g' -e $'s/\r/\\\n/g' "$log.raw" > "$log" && rm -f "$log.raw"
    if [ -n "$rec" ] && [ "$rc" -eq 0 ]; then
      { printf '# harness-test-record\ncmd: %s\nfile: %s\nfingerprint: %s\nfinished: %s\n--- 출력 ---\n' \
          "$CMD" "$rel" "$FP" "$(date '+%Y-%m-%d %H:%M:%S')"; cat "$log"; echo "rc: 0"; } > "$rec.tmp.$$" && mv "$rec.tmp.$$" "$rec"
    fi
  fi
  [ "$rc" -eq 0 ] || file_fail=$((file_fail + 1))
  # 끝 줄은 진행 줄(`00:04 +9: …`) 가운데 마지막 것 — 실패 뒤에는 오류 위치가 기록 끝에 붙는다
  last=$(LC_ALL=C grep -a -E '^[0-9]+:[0-9]+ \+' "$log" | tail -1 | cut -c1-120)
  [ -n "$last" ] || last=$(LC_ALL=C grep -a -v '^[[:space:]]*$' "$log" | tail -1 | cut -c1-120)
  if [ -n "$hit" ]; then echo "FILE $f rc=$rc last=$last log=$log reused=$rec"; else echo "FILE $f rc=$rc last=$last log=$log"; fi
done

pass=0; fail=0; missing=0
for n in ${NAMES[@]+"${NAMES[@]}"}; do
  # 이름 바로 뒤가 글자 · 숫자 · _ 면 다른 이름이다 — UI-01 을 찾을 때 UI-010 줄을 세지 않는다
  hits=$(cat "$OUT"/*.log | LC_ALL=C grep -a -E '^[0-9]+:[0-9]+ \+[0-9]+' | LC_ALL=C awk -v n="$n" '
    { s = $0; while ((i = index(s, n)) > 0) { c = substr(s, i + length(n), 1); if (c !~ /[A-Za-z0-9_]/) { print; next } s = substr(s, i + 1) } }')
  lines=$(printf '%s' "$hits" | grep -c .)
  if [ "$lines" -eq 0 ]; then missing=$((missing + 1)); echo "NAME $n MISSING"; continue; fi
  bad=$(printf '%s\n' "$hits" | LC_ALL=C grep -a -c -F -- "$MARK")
  if [ "$bad" -eq 0 ]; then pass=$((pass + 1)); echo "NAME $n PASS lines=$lines"
  else fail=$((fail + 1)); echo "NAME $n FAIL lines=$lines failed=$bad"; fi
done

echo "SUMMARY files=${#FILES[@]} file_fail=$file_fail names=${#NAMES[@]} pass=$pass fail=$fail missing=$missing reused=$reused"
[ "$file_fail" -eq 0 ] && [ "$fail" -eq 0 ] && [ "$missing" -eq 0 ]
