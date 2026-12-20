#!/usr/bin/env bash
# qa-finish-check.sh — 평가가 끝난 뒤 마무리 단계가 실제로 됐는지 계약 하나를 두고 확인한다.
#
# 왜: 결과 파일 저장 · 통과 시 완료 표시 · 피드백 저장은 평가자 안내문(references/qa-evaluator/finish.md
#     Step 5 ~ 9)에 글로만 있었다. 2026-11-08 ~ 12-20 피드백 720 건 가운데 634 건이 교차 진단을
#     「부모에게 넘김」 으로 남긴 채였고, 판정만 내고 결과 파일 · 완료 표시 · 피드백 저장을 건너뛴 평가도 있었다.
#
# 쓰는 법: bash qa-finish-check.sh <계약 파일> [--final]
#   --final  교차 진단까지 끝난 뒤 부른다. 교차 진단 값이 pending-parent 로 남아 있으면 빠진 것으로 센다.
# 출력: 확인마다 한 줄 — `OK <이름> …` · `MISSING <이름> …` · `INVALID <이름> …` · `PENDING <이름> …`,
#       끝에 `qa-finish-check: ok=N missing=N invalid=N pending=N`.
# 종료 코드 (harness/evals/gate-exit-codes.md): 0 = 빠진 것 없음, 1 = 빠졌거나 형식이 틀린 것이 있다,
#       2 = 확인하지 못했다(인자 · 계약을 못 읽음 · python3 yaml 없음).
# 피드백 폴더는 feedback-path.sh 가 정한다. 시험에서는 HOME 을 임시 폴더로 돌린다.
set -uo pipefail

usage() { echo "USAGE qa-finish-check.sh <계약 파일> [--final]" >&2; exit 2; }
CONTRACT=""; FINAL=0
for a in "$@"; do
  case "$a" in
    --final) FINAL=1 ;;
    -*) usage ;;
    *) [ -z "$CONTRACT" ] || usage; CONTRACT=$a ;;
  esac
done
[ -n "$CONTRACT" ] || usage
[ -r "$CONTRACT" ] || { echo "UNREADABLE 계약 파일을 읽을 수 없다: $CONTRACT" >&2; exit 2; }
# verify-feedback.sh 와 같은 차례로 yaml 모듈이 있는 파이썬을 찾는다 (python3 이 Windows Store 스텁일 수 있다)
PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import yaml' >/dev/null 2>&1; then PY=$c; break; fi
done
[ -n "$PY" ] || { echo "NOPYTHON python3 yaml 이 없어 피드백을 읽을 수 없다" >&2; exit 2; }

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DIR=$(cd "$(dirname "$CONTRACT")" && pwd -P)
NAME=$(basename "$CONTRACT")
REPORT="$DIR/${NAME/#sprint-contract/sprint-feedback}"
FEEDBACK_DIR="$(bash "$HERE/feedback-path.sh")/evaluator"

ok=0; missing=0; invalid=0; pending=0
say() {  # say <종류> <글>
  echo "$1 $2"
  case "$1" in
    OK) ok=$((ok + 1)) ;; MISSING) missing=$((missing + 1)) ;;
    INVALID) invalid=$((invalid + 1)) ;; PENDING) pending=$((pending + 1)) ;;
  esac
}
fm_status() {  # 맨 앞 머리말 블록의 status 값 (따옴표 · 줄 끝 주석을 벗긴다)
  awk 'NR==1 && /^---[[:space:]]*$/ { fm=1; next }
       fm && /^---[[:space:]]*$/ { exit }
       fm && /^status:/ { v=$0; sub(/^status:[[:space:]]*/, "", v); sub(/[[:space:]]+#.*$/, "", v)
                          gsub(/^["\047]|["\047]$/, "", v); sub(/[[:space:]]+$/, "", v); print v; exit }' "$1"
}

# 1. 결과 파일과 판정 줄
VERDICT=""
if [ ! -f "$REPORT" ]; then
  say MISSING "report 결과 파일이 없다: $REPORT"
else
  VERDICT=$(awk '/^Verdict:/ { print $2; exit }' "$REPORT")
  case "$VERDICT" in
    APPROVE|REJECT|BLOCKED) say OK "report $REPORT verdict=$VERDICT" ;;
    "") say MISSING "verdict 결과 파일에 Verdict: 줄이 없다: $REPORT" ;;
    *) say INVALID "verdict 값 [$VERDICT] — APPROVE · REJECT · BLOCKED 중 하나여야 한다" ;;
  esac
fi

# 2. 통과면 계약이 완료 표시(status: done)여야 한다
STATUS=$(fm_status "$CONTRACT")
if [ "$VERDICT" = "APPROVE" ]; then
  if [ "$STATUS" = "done" ]; then say OK "status done"
  else say MISSING "status 판정은 APPROVE 인데 계약 status 가 [${STATUS:-없음}] 이다 — done 으로 바꾼다"; fi
elif [ -n "$VERDICT" ] && [ "$STATUS" = "done" ]; then
  say INVALID "status 판정이 $VERDICT 인데 계약 status 가 done 이다"
fi

# 3. 이 계약의 피드백이 결과 파일보다 뒤에 저장됐고 형식이 맞아야 한다
if [ -f "$REPORT" ]; then
  FOUND=$("$PY" - "$FEEDBACK_DIR" "$DIR/$NAME" "$REPORT" <<'PY'
import os
import sys

import yaml

folder, contract, report = sys.argv[1:4]
want = os.path.realpath(contract)
floor = os.path.getmtime(report)
best = None
broken = []
for root, _dirs, files in os.walk(folder):
    for n in files:
        p = os.path.join(root, n)
        if not n.endswith(".yaml") or os.path.getmtime(p) < floor:
            continue
        try:
            with open(p, encoding="utf-8") as f:
                d = yaml.safe_load(f)
        except Exception:
            # 못 읽는 파일을 조용히 넘기지 않는다 — 이 계약 경로가 적혀 있으면 이 계약의 깨진 피드백이다
            try:
                with open(p, encoding="utf-8", errors="replace") as f:
                    text = f.read()
            except OSError:
                text = ""
            if contract in text or want in text:
                broken.append(p)
            continue
        if not isinstance(d, dict) or d.get("skill") != "qa-evaluator" or not d.get("contract_path"):
            continue
        if os.path.realpath(str(d["contract_path"])) == want and (best is None or os.path.getmtime(p) > best[0]):
            by = (d.get("diagnosis") or {}).get("cross_diagnosis_by") if isinstance(d.get("diagnosis"), dict) else None
            best = (os.path.getmtime(p), p, str(by))
print(best[1] if best else "")
print(best[2] if best else "")
for p in broken:
    print(p)
PY
)
  SAVED=$(printf '%s\n' "$FOUND" | sed -n 1p)
  CROSS=$(printf '%s\n' "$FOUND" | sed -n 2p)
  BROKEN=$(printf '%s\n' "$FOUND" | sed -n '3,$p' | grep -c .)
  [ "$BROKEN" = 0 ] || say INVALID "feedback_unreadable 이 계약의 피드백 $BROKEN 건이 YAML 로 읽히지 않는다 — $(printf '%s\n' "$FOUND" | sed -n '3,$p' | tr '\n' ' ')"
  if [ -z "$SAVED" ]; then
    say MISSING "feedback 결과 파일보다 뒤에 저장된 이 계약의 피드백이 없다 ($FEEDBACK_DIR)"
  else
    CHECK=$(bash "$HERE/verify-feedback.sh" "$SAVED" 2>&1)
    if [ "$(printf '%s\n' "$CHECK" | sed -n 1p)" = "PASS" ]; then say OK "feedback $SAVED"
    else say INVALID "feedback $SAVED — $(printf '%s' "$CHECK" | tr '\n' ' ')"; fi
    if [ "$CROSS" = "pending-parent" ]; then
      if [ "$FINAL" = 1 ]; then say MISSING "cross_diagnosis 값이 pending-parent 로 남았다 — 교차 진단 뒤 sprint-contract 또는 none 으로 바꾼다"
      else say PENDING "cross_diagnosis 부모가 교차 진단을 띄운 뒤 값을 바꾸고 --final 로 다시 확인한다"; fi
    fi
  fi
fi

echo "qa-finish-check: ok=$ok missing=$missing invalid=$invalid pending=$pending"
[ $((missing + invalid)) -eq 0 ]
