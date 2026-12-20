#!/usr/bin/env bash
# checks-run.sh — 계약이 가리키는 검사 목록을 tig verify 로 한 번에 돌려 조건 번호마다 한 줄을 낸다.
#
# 사용법: checks-run.sh <계약 파일> [<프로젝트 폴더>]
#   계약의 조건 아래 들여쓴 측정 줄에서 `검사 목록 <경로> sha256:<16자>` 를 찾는다 (경로는 계약 폴더 기준).
#   들여쓴 측정 줄은 계약 봉인(measurement_digest)에 들어가므로, 봉인 뒤 목록 파일을 바꾸면 지문이 어긋난다.
#   프로젝트 폴더(기본: 지금 폴더)에서 `tig verify <목록>` 을 한 번 돌린다. TIG_BIN 으로 실행 파일을 바꿀 수 있다.
#
# 출력: 검사마다 `PASS <번호>` · `REUSED <번호>` · `FAIL <번호> reason=… exit_code=… log=…`, 끝에 `checks-run: …` 한 줄.
# 종료 코드 (harness/evals/gate-exit-codes.md):
#   0 전부 통과 · 1 실패가 있거나 목록이 봉인 뒤 바뀜(CHECKS_CHANGED) · 목록 번호가 계약 조건에 없음(CHECKS_UNKNOWN_ID)
#   2 못 돌림 — 인자 오류(USAGE) · 목록 파일 없음(CHECKS_MISSING) · 목록이 JSON 이 아님(CHECKS_BADJSON)
#     · 가리킴이 둘 이상(CHECKS_AMBIGUOUS) · tig 없음(NOTIG) · python3 없음(NOPYTHON)
#     · tig 가 형식 오류 등으로 끝남(TIG_ERROR) · 결과 줄 수가 목록과 다름(TIG_PARTIAL)
#   3 계약에 검사 목록이 없다(NOCHECKS)
# 2 · 3 은 통과가 아니다 — 평가자는 계약 본문의 측정대로 직접 잰다.
set -u

CF=${1:-}
PROJ=${2:-$PWD}
TIG=${TIG_BIN:-tig}
die() { echo "${2}"; exit "${1}"; }   # die <종료 코드> <한 줄>

if [ -z "$CF" ] || [ ! -r "$CF" ]; then
  die 2 "USAGE checks-run.sh <계약 파일> [<프로젝트 폴더>] — 계약을 읽을 수 없다: [$CF]"
fi
if [ ! -d "$PROJ" ]; then
  die 2 "USAGE 프로젝트 폴더가 없다: [$PROJ]"
fi
command -v python3 >/dev/null 2>&1 || die 2 "NOPYTHON python3 가 없다"

CF_DIR=$(cd "$(dirname "$CF")" && pwd -P)

# (1) 계약에서 가리킴과 조건 번호를 읽는다
REF=$(CF="$CF" python3 - <<'PY'
import os, re
ref = re.compile(r'검사 목록 (\S+) sha256:([0-9a-f]{16})(?![0-9a-f])')
cond = re.compile(r'^- \[[ x]\] ((?:[A-Z]{2,}|[^ -~]+)-[0-9]{2})')
pairs, ids = [], []
with open(os.environ['CF'], encoding='utf-8') as f:
    for line in f:
        m = cond.match(line)
        if m:
            ids.append(m.group(1))
        elif line[:1] in (' ', '\t'):
            for p in ref.findall(line):
                if p not in pairs:
                    pairs.append(p)
print('PAIRS %d' % len(pairs))
for p, h in pairs:
    print('PAIR %s %s' % (h, p))
print('IDS ' + ' '.join(ids))
PY
) || die 2 "USAGE 계약을 읽다 실패했다: $CF"

NPAIR=$(printf '%s\n' "$REF" | sed -n 's/^PAIRS //p')
if [ "$NPAIR" = 0 ]; then
  die 3 "NOCHECKS 계약의 측정 줄에 검사 목록이 없다 — 본문 측정대로 잰다"
fi
if [ "$NPAIR" != 1 ]; then
  die 2 "CHECKS_AMBIGUOUS 검사 목록 가리킴이 $NPAIR 가지다 — 계약 하나에 목록 하나만 둔다: $(printf '%s\n' "$REF" | sed -n 's/^PAIR //p' | tr '\n' ';')"
fi
REC=$(printf '%s\n' "$REF" | sed -n 's/^PAIR \([0-9a-f]*\) .*/\1/p')
REL=$(printf '%s\n' "$REF" | sed -n 's/^PAIR [0-9a-f]* //p')
case "$REL" in /*) LIST="$REL" ;; *) LIST="$CF_DIR/$REL" ;; esac
IDS=$(printf '%s\n' "$REF" | sed -n 's/^IDS //p')

if [ ! -r "$LIST" ]; then
  die 2 "CHECKS_MISSING 검사 목록 파일이 없다: $LIST"
fi

# (2) 지문 대조 + 목록 번호가 계약 조건 번호인지
PRE=$(LIST="$LIST" IDS="$IDS" python3 - <<'PY'
import hashlib, json, os
raw = open(os.environ['LIST'], 'rb').read()
print('ACT ' + hashlib.sha256(raw).hexdigest()[:16])
known = set(os.environ['IDS'].split())
try:
    checks = json.loads(raw.decode('utf-8')).get('checks', [])
    got = [str(c.get('id', '')) for c in checks]
except Exception as e:
    print('BADJSON %s' % str(e).replace('\n', ' '))
    got = []
print('N %d' % len(got))
for i in got:
    if i.split('.', 1)[0] not in known:
        print('UNKNOWN ' + i)
PY
)
ACT=$(printf '%s\n' "$PRE" | sed -n 's/^ACT //p')
if [ "$REC" != "$ACT" ]; then
  die 1 "CHECKS_CHANGED recorded=$REC actual=$ACT list=$LIST — 봉인 뒤 목록이 바뀌었다. 이 목록의 결과를 측정값으로 쓰지 않는다"
fi
if printf '%s\n' "$PRE" | grep -q '^BADJSON '; then
  die 2 "CHECKS_BADJSON 검사 목록이 JSON 이 아니다: $(printf '%s\n' "$PRE" | sed -n 's/^BADJSON //p')"
fi
UNK=$(printf '%s\n' "$PRE" | sed -n 's/^UNKNOWN //p')
if [ -n "$UNK" ]; then
  printf '%s\n' "$UNK" | sed 's/^/CHECKS_UNKNOWN_ID /'
  die 1 "checks-run: 목록 번호가 계약 조건 번호(또는 <조건 번호>.<이름>)가 아니다 — 조건 실패가 아니라 목록 잘못이다"
fi
NLIST=$(printf '%s\n' "$PRE" | sed -n 's/^N //p')

if ! command -v "$TIG" >/dev/null 2>&1; then
  die 2 "NOTIG tig 가 없다 ($TIG) — 본문 측정대로 잰다"
fi

# (3) 한 번 돌리고 줄마다 옮긴다
OUT=$(mktemp "${TMPDIR:-/tmp}/checks-run.XXXXXX") || die 2 "USAGE 임시 파일을 못 만든다"
trap 'rm -f "$OUT"' EXIT
( cd "$PROJ" && "$TIG" verify "$LIST" ) >"$OUT" 2>"$OUT.err"
RC=$?
OUT="$OUT" RC="$RC" NLIST="$NLIST" LIST="$LIST" ACT="$ACT" python3 - <<'PY'
import json, os, sys
rc, nlist = int(os.environ['RC']), int(os.environ['NLIST'])
rows, summary, junk = [], None, 0
for line in open(os.environ['OUT'], encoding='utf-8', errors='replace'):
    line = line.strip()
    if not line:
        continue
    try:
        o = json.loads(line)
    except Exception:
        junk += 1
        continue
    if o.get('status') == 'summary':
        summary = o
    elif 'id' in o:
        rows.append(o)
if rc not in (0, 1):
    err = open(os.environ['OUT'] + '.err', encoding='utf-8', errors='replace').read().strip()[-400:]
    print('TIG_ERROR exit=%d %s' % (rc, err.replace('\n', ' | ')))
    sys.exit(2)
p = r = f = 0
for o in rows:
    s = o.get('status')
    if s == 'passed':
        p += 1; print('PASS %s duration_ms=%s' % (o['id'], o.get('duration_ms')))
    elif s == 'reused':
        r += 1; print('REUSED %s saved_ms=%s' % (o['id'], o.get('saved_ms')))
    else:
        f += 1; print('FAIL %s reason=%s exit_code=%s log=%s' % (o['id'], o.get('reason'), o.get('exit_code'), o.get('log')))
tail = 'total=%d passed=%d reused=%d failed=%d list=%s sha256=%s' % (len(rows), p, r, f, os.environ['LIST'], os.environ['ACT'])
if summary is None or len(rows) != nlist or junk:
    print('TIG_PARTIAL 결과 줄 %d 개 · 목록 %d 개 · 합계 줄 %s · 못 읽은 줄 %d — 통과로 치지 않는다' % (len(rows), nlist, '있음' if summary else '없음', junk))
    print('checks-run: ' + tail)
    sys.exit(2)
print('checks-run: ' + tail)
if f or rc == 1:
    sys.exit(1)
sys.exit(0)
PY
RC2=$?
rm -f "$OUT.err"
exit $RC2
