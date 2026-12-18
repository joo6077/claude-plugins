#!/bin/bash
# 시험 묶어 재기 — 시험 파일마다 한 번만 돌리고, 지목한 시험 이름마다 판정을 한 줄씩 낸다.
# 규칙은 harness/references/contract-schema.md §측정 관례 > 시험 묶어 재기 에 있다. 여기서는 그 규칙을 실행만 한다.
#
# 쓰는 법: qa-test-batch.sh --out <기록 폴더> [--cmd '<실행기>'] [--fail-mark '<실패 표시>'] [-n '<시험 이름>']... <시험 파일>...
#         qa-test-batch.sh --fingerprint-out <파일>                                   — 지문만 재서 파일에 쓴다
#         qa-test-batch.sh --import-json <JSON> --fingerprint <지문> [--cmd '<실행기>'] — 남이 돌린 결과를 기록으로 옮긴다
#   --cmd        파일 하나를 붙여 돌릴 명령. 기본: pubspec.yaml 이 있고 fvm 이 있으면 `fvm flutter test --reporter expanded`,
#                fvm 이 없으면 `flutter test --reporter expanded`. 그 밖의 실행기는 이름별 결과를 찍는 형식으로 직접 준다
#   --fail-mark  실패한 시험 줄에 붙는 글자. 기본 `[E]` (Flutter expanded 형식)
#   -n           판정할 시험 이름 (글자 그대로 찾되, 바로 뒤가 글자 · 숫자 · _ 인 자리는 다른 이름으로 본다). 여러 번 준다
#   --no-reuse   남은 기록이 있어도 다시 돌린다
#   --fingerprint-out  지금 코드 상태 지문을 이 파일에 쓰고 끝낸다. 여러 파일을 한 번에 돌리기 «전에» 부른다
#   --import-json      `flutter test --file-reporter json:<경로>` 로 만든 JSON. 파일마다 시험이 모두 통과(실패 · 오류 0,
#                      시작한 시험이 다 끝남, 맨 끝 done 있음)한 파일만 평소와 같은 열쇠 · 같은 꼴로 기록한다.
#                      --cmd 는 평가자가 그 파일을 돌릴 명령과 글자까지 같아야 열쇠가 맞는다(기본값은 평소와 같다)
#   --fingerprint      --fingerprint-out 으로 실행 전에 재 둔 지문. 가져오는 지금의 지문과 다르면(실행 중 코드가 바뀜)
#                      아무것도 기록하지 않는다. 지문 파일 · JSON 은 저장소 밖(임시 폴더)에 둔다 — 안에 두면 지문이 바뀐다
#
# 기록 다시 쓰기 (2026-12-18): 파일마다 «코드 상태 지문 + 명령 + 파일 경로» 로 열쇠를 만들고, 통과한(rc=0) 실행을
#   <공통 git 폴더>/harness-test-records/<열쇠>.log 에 남긴다. 같은 열쇠의 기록이 있으면 돌리지 않고 그 기록으로 판정한다.
#   구현 쪽이 이 스크립트로 돌려 둔 시험(또는 --import-json 으로 옮긴 시험)을 평가자가 다시 돌리지 않게 하려는 것이다 —
#   코드가 한 글자라도 다르면 지문이 바뀐다.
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
# 가져오기 출력:
#   IMPORTED <파일> record=<기록 경로>
#   SKIPPED <파일> reason=<failed|incomplete|no-tests|tree-changed|no-git>
#   SUMMARY imported=<수> skipped=<수>
# 종료 코드: 실패 파일 · FAIL · MISSING 이 하나라도 있으면 1, 인자 오류면 2, 아니면 0. 지문 · 가져오기는 인자 오류만 2.

set -u
OUT=""; CMD=""; MARK='[E]'; NAMES=(); FILES=(); REUSE=1; FP_OUT=""; IMPORT=""; FP_GIVEN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT=${2:-}; shift 2 ;;
    --cmd) CMD=${2:-}; shift 2 ;;
    --fail-mark) MARK=${2:-}; shift 2 ;;
    -n) NAMES+=("${2:-}"); shift 2 ;;
    --no-reuse) REUSE=0; shift ;;
    --fingerprint-out) FP_OUT=${2:-}; shift 2 ;;
    --import-json) IMPORT=${2:-}; shift 2 ;;
    --fingerprint) FP_GIVEN=${2:-}; shift 2 ;;
    -h|--help) sed -n '2,42p' "$0"; exit 0 ;;
    *) FILES+=("$1"); shift ;;
  esac
done
if [ -n "$IMPORT" ]; then
  [ -f "$IMPORT" ] && [ -n "$FP_GIVEN" ] || { echo "qa-test-batch: --import-json 에는 있는 파일과 --fingerprint 가 필요하다" >&2; exit 2; }
elif [ -z "$FP_OUT" ]; then
  [ -n "$OUT" ] && [ ${#FILES[@]} -gt 0 ] || { echo "qa-test-batch: --out 과 시험 파일 1 개 이상이 필요하다" >&2; exit 2; }
fi
if [ -z "$CMD" ] && [ -z "$FP_OUT" ]; then
  if [ -f pubspec.yaml ] && command -v fvm >/dev/null 2>&1; then CMD='fvm flutter test --reporter expanded'
  elif [ -f pubspec.yaml ]; then CMD='flutter test --reporter expanded'
  else echo "qa-test-batch: 실행기를 정할 수 없다 — --cmd 를 준다" >&2; exit 2; fi
fi
[ -z "$OUT" ] || mkdir -p "$OUT" || exit 2

sha() { shasum -a 256 | cut -d' ' -f1; }
# 저장소 뿌리 기준 경로. 실제 경로로 푼다 — git 이 주는 뿌리도 실제 경로다
relpath() { local d; d=$(cd "$(dirname "$1")" 2>/dev/null && pwd -P) || return 1; d="$d/$(basename "$1")"; printf '%s' "${d#"$TOP"/}"; }
# 코드 상태 지문 — git 저장소 밖이면 비우고 기록을 쓰지 않는다
FP=""; REC_DIR=""
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -n "$TOP" ] && HEAD=$(git -C "$TOP" rev-parse -q --verify HEAD); then
  DIFF=$(git -C "$TOP" diff HEAD --binary -- ':/' ':(exclude,glob)**/GeneratedPluginRegistrant.*' | sha)
  # 이 스크립트가 쓰는 자리(--out 폴더 · 가져올 JSON · 지문 파일)가 저장소 안이면 지문에서 뺀다 — 돌릴 때마다 지문이 바뀐다
  EXCL=()
  [ -n "$OUT" ] && EXCL+=("$(relpath "$OUT/.")")
  for x in "$IMPORT" "$FP_OUT"; do [ -n "$x" ] && EXCL+=("$(relpath "$x")"); done
  # 경로 목록과 내용 지문을 git 한 번으로 낸다 — 파일마다 shasum 을 부르면 추적 안 된 파일이 많은 저장소에서 수 초가 든다
  UNTR_LIST=$(git -C "$TOP" ls-files -o --exclude-standard | LC_ALL=C sort | while IFS= read -r u; do
    case "$(basename "$u")" in GeneratedPluginRegistrant.*) continue ;; esac
    for x in ${EXCL[@]+"${EXCL[@]}"}; do x=${x%/.}; case "$u" in "$x"|"$x"/*) continue 2 ;; esac; done
    printf '%s\n' "$u"
  done)
  UNTR=$( { printf '%s\n' "$UNTR_LIST"; [ -n "$UNTR_LIST" ] && printf '%s\n' "$UNTR_LIST" | (cd "$TOP" && git hash-object --stdin-paths 2>/dev/null); } | sha)
  FP="$HEAD-$DIFF-$UNTR"
  REC_DIR="$(cd "$TOP" && cd "$(git rev-parse --git-common-dir)" && pwd)/harness-test-records"
  mkdir -p "$REC_DIR" 2>/dev/null || REC_DIR=""
fi

# 기록 열쇠와 기록 꼴은 여기 한 곳에서만 정한다 — 실행 · 가져오기가 같이 쓴다
rec_path() { printf '%s/%s.log' "$REC_DIR" "$(printf '%s\n%s\n%s\n' "$1" "$CMD" "$2" | sha)"; }  # rec_path <지문> <파일>
write_rec() {  # write_rec <기록 경로> <파일> <지문> <출력 파일> <run|import> — 끝난 뒤에만 옮겨 끊긴 기록이 남지 않게
  { printf '# harness-test-record\ncmd: %s\nfile: %s\nfingerprint: %s\nsource: %s\nfinished: %s\n--- 출력 ---\n' \
      "$CMD" "$2" "$3" "$5" "$(date '+%Y-%m-%d %H:%M:%S')"; cat "$4"; echo "rc: 0"; } > "$1.tmp.$$" && mv "$1.tmp.$$" "$1"
}

if [ -n "$FP_OUT" ]; then
  [ -n "$FP" ] || { echo "qa-test-batch: git 저장소 밖이라 지문을 낼 수 없다" >&2; exit 2; }
  printf '%s\n' "$FP" > "$FP_OUT" || exit 2
  echo "FINGERPRINT $FP"; exit 0
fi

if [ -n "$IMPORT" ]; then
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/qa-test-import.XXXXXX") || exit 2
  trap 'rm -rf "$tmp"' EXIT
  # JSON 을 파일마다 expanded 꼴 줄(`00:04 +3: 이름`)로 바꾼다 — 이름 판정 · 끝 줄 읽기가 평소 기록과 같게 돈다
  python3 - "$IMPORT" "$tmp" > "$tmp/manifest" <<'JSONPY' || { echo "qa-test-batch: JSON 을 읽지 못했다" >&2; exit 2; }
import json, os, sys
src, out = sys.argv[1], sys.argv[2]
suites, tests, done = {}, {}, False
for line in open(src, encoding='utf-8'):
    line = line.strip()
    if not line.startswith('{'):
        continue
    e = json.loads(line)
    t = e.get('type')
    if t == 'suite':
        suites[e['suite']['id']] = {'path': e['suite'].get('path') or '', 'lines': [], 'p': 0, 's': 0,
                                    'bad': False, 'open': set(), 'n': 0, 'stamp': '00:00', 'cnt': '+0'}
    elif t == 'testStart':
        tt = e['test']
        tests[tt['id']] = tt
        s = suites.get(tt.get('suiteID'))
        if s is not None:
            s['open'].add(tt['id'])
    elif t in ('error', 'testDone'):
        tt = tests.get(e.get('testID'))
        s = suites.get(tt.get('suiteID')) if tt else None
        if s is None:
            continue
        if t == 'error':
            s['bad'] = True
            continue
        s['open'].discard(tt['id'])
        if e.get('result') != 'success':
            s['bad'] = True
        if e.get('hidden'):
            continue
        s['n'] += 1
        ms = int(e.get('time', 0))
        stamp = '%02d:%02d' % (ms // 60000, ms // 1000 % 60)
        if e.get('skipped'):
            s['s'] += 1
        else:
            s['p'] += 1
        cnt = '+%d' % s['p'] + (' ~%d' % s['s'] if s['s'] else '')
        s['lines'].append('%s %s: %s%s' % (stamp, cnt, tt.get('name', ''), ' (skipped)' if e.get('skipped') else ''))
        s['stamp'], s['cnt'] = stamp, cnt
    elif t == 'done':
        done = True
for i, s in sorted(suites.items()):
    path = os.path.realpath(s['path'])
    reason = 'incomplete' if not done or s['open'] else 'failed' if s['bad'] else 'no-tests' if s['n'] == 0 else ''
    if reason:
        print('SKIP\t%s\t%s' % (path, reason))
        continue
    log = os.path.join(out, '%d.log' % i)
    with open(log, 'w', encoding='utf-8') as f:
        f.write('\n'.join(s['lines'] + ['%s %s: All tests passed!' % (s['stamp'], s['cnt'])]) + '\n')
    print('OK\t%s\t%s' % (path, log))
JSONPY
  imported=0; skipped=0
  while IFS=$'\t' read -r kind path val; do
    rel=${path#"$TOP"/}
    if [ "$kind" = SKIP ]; then reason=$val
    elif [ -z "$REC_DIR" ]; then reason=no-git
    elif [ "$FP_GIVEN" != "$FP" ]; then reason=tree-changed
    else
      rec=$(rec_path "$FP" "$rel"); write_rec "$rec" "$rel" "$FP" "$val" import
      imported=$((imported + 1)); echo "IMPORTED $rel record=$rec"; continue
    fi
    skipped=$((skipped + 1)); echo "SKIPPED $rel reason=$reason"
  done < "$tmp/manifest"
  echo "SUMMARY imported=$imported skipped=$skipped"
  exit 0
fi

file_fail=0; reused=0; i=0
for f in "${FILES[@]}"; do
  i=$((i + 1))
  log="$OUT/$i-$(basename "$f").log"
  rec=""; hit=""
  if [ -n "$REC_DIR" ]; then
    rel=$(relpath "$f"); rec=$(rec_path "$FP" "$rel")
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
    if [ -n "$rec" ] && [ "$rc" -eq 0 ]; then write_rec "$rec" "$rel" "$FP" "$log" run; fi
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
