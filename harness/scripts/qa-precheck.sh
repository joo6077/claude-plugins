#!/usr/bin/env bash
# 평가 전 절차 확인 — qa-evaluator 를 띄우기 전에, 평가자가 아니어도 알 수 있는 절차 결함을 먼저 잡는다.
#
# 왜: 구현 평가 거부 71 건 중 41 건은 구현 결함이 없었다(2026-12-20 실측). 그중 절차 위반(커밋 안 됨 ·
# 범위 밖 파일 · 동의 없는 느슨한 개정 · 봉인 어긋남)은 평가자 한 회(수 분 ~ 수십 분)를 쓰고 나서야 드러났다.
# 이 스크립트는 그것을 몇 초 안에 낸다. 판단이 필요한 것(조건이 맞는지 · N/A 사유가 사실인지)은 재지 않는다.
#
# 쓰는 법: qa-precheck.sh <계약 파일> <구현 저장소> [--base <커밋>]
#   --base 를 주면 <커밋>..HEAD 에서 바뀐 경로를 계약 범위 목록과 맞댄다.
#
# 출력: 확인마다 한 줄 — OK|MISSING|INVALID|SKIP <이름> [설명]
#   seal · measure   봉인 · 측정 줄 지문 (없으면 SKIP — 옛 계약)
#   count            frontmatter conditions 와 실제 조건 줄 수
#   status           frontmatter status 가 active 인가
#   commit           범위 목록 안 경로에 커밋 안 된 변경 · 추적 안 된 새 파일이 없는가
#   scope            (--base) 바뀐 경로가 모두 범위 목록 안인가
#   measure_file     계약이 가리키는 .meta/ 아래 측정 스크립트(.sh · .py)가 있는가
#   amendment        느슨해지는 개정마다 consent: 줄이 있고 unanchored · pending 이 아닌가
#   prev_report      앞 회차 리포트가 커밋돼 있는가
#   MEASURE_INPUTS=<지문 16 자 | none>   계약이 가리키는 측정 스크립트 내용의 지문 (세지 않는다)
#   끝 줄: qa-precheck: ok=N missing=N invalid=N skip=N
# 종료 코드: 0 = MISSING · INVALID 없음, 1 = 하나 이상 있음, 2 = 못 돌림(인자 · 파일 · 규약 문서)
set -u

usage() { echo "USAGE qa-precheck.sh <계약 파일> <구현 저장소> [--base <커밋>]" >&2; exit 2; }
[ $# -ge 2 ] || usage
CONTRACT=$1; REPO=$2; shift 2
BASE=""
while [ $# -gt 0 ]; do
  case $1 in
    --base) [ $# -ge 2 ] || usage; BASE=$2; shift 2 ;;
    *) usage ;;
  esac
done

[ -r "$CONTRACT" ] || { echo "UNREADABLE contract $CONTRACT" >&2; exit 2; }
TOP=$(git -C "$REPO" rev-parse --show-toplevel 2>/dev/null) || { echo "UNREADABLE repo $REPO" >&2; exit 2; }
if [ -n "$BASE" ] && ! git -C "$TOP" rev-parse --verify -q "$BASE^{commit}" >/dev/null; then
  echo "UNREADABLE base $BASE" >&2; exit 2
fi

SELF_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=/dev/null
. "$SELF_DIR/measure-common.sh" || { echo "UNREADABLE schema" >&2; exit 2; }

CDIR=$(cd "$(dirname "$CONTRACT")" && pwd -P)
CNAME=$(basename "$CONTRACT")
CONTRACT="$CDIR/$CNAME"

ok=0; missing=0; invalid=0; skip=0
say() {  # say <OK|MISSING|INVALID|SKIP> <이름> [설명]
  case $1 in OK) ok=$((ok + 1)) ;; MISSING) missing=$((missing + 1)) ;; INVALID) invalid=$((invalid + 1)) ;; SKIP) skip=$((skip + 1)) ;; esac
  echo "$*"
}

# ── 봉인 · 측정 줄 ──
out=$(verify_seal "$CONTRACT")
case $out in
  SEAL_OK*) say OK seal ;;
  SEAL_ABSENT*)
    # 봉인 시각은 있는데 지문 줄이 없으면 옛 계약이 아니라 지워진 것이다
    if [ -n "$(fm_get "$CONTRACT" locked_at)" ]; then say INVALID seal "locked_at 은 있는데 conditions_digest 가 없다"
    else say SKIP seal "conditions_digest 없음"; fi ;;
  *) say INVALID seal "${out#SEAL_BROKEN }" ;;
esac
out=$(verify_measurement "$CONTRACT")
case $out in
  MEASURE_OK*) say OK measure ;;
  MEASURE_ABSENT*) say SKIP measure "measurement_digest 없음" ;;
  *) say INVALID measure "${out#MEASURE_BROKEN }" ;;
esac

# ── 조건 수 · 상태 ──
declared=$(fm_get "$CONTRACT" conditions)
actual=$(LC_ALL=C grep -cE '^- \[[ x]\] ([A-Z]{2,}|[^ -~]+)-[0-9]{2}' "$CONTRACT")
if [ "$declared" = "$actual" ]; then say OK count "conditions=$actual"
else say INVALID count "frontmatter=${declared:-없음} actual=$actual"; fi

st=$(fm_get "$CONTRACT" status)
if [ "$st" = active ]; then say OK status
else say INVALID status "status=${st:-없음} (active 여야 평가한다)"; fi

# ── 범위 목록 ── 규약: harness/references/contract-schema.md §범위 목록 블록 (commit-guard.sh 와 같은 읽기)
SCOPE=$(awk '
  /^[[:space:]]*(```|~~~)/ { if (fence) { fence = 0; blk = 0 } else { fence = 1; first = 1; blk = (sect && $0 ~ /^```text[[:space:]]*$/) } next }
  fence && first { first = 0; if ($0 != "# sprint-scope") blk = 0; next }
  fence && blk && NF && $0 !~ /^#/ { sub(/[[:space:]]+$/, ""); print; next }
  fence { next }
  /^## / { sect = (index($0, "## 범위 경계") == 1) }
' "$CONTRACT" | LC_ALL=C sort -u)

in_scope() {  # in_scope <경로> — 범위 목록 한 줄에라도 맞으면 0
  local p=$1 pat
  while IFS= read -r pat; do
    [ -n "$pat" ] || continue
    # shellcheck disable=SC2254  # 범위 목록 줄은 글롭 패턴이라 따옴표 없이 맞춘다
    case $pat in
      */) case $p in "$pat"*) return 0 ;; esac ;;
      *) case $p in $pat | "$pat"/*) return 0 ;; esac ;;
    esac
  done <<<"$SCOPE"
  return 1
}

# 계약 폴더가 구현 저장소 안에 있으면 그 .harness/ 아래는 범위 밖으로 세지 않는다
HREL=""
case $CDIR in "$TOP"/*) HREL=${CDIR#"$TOP"/}/ ;; esac

# 블록 표시(첫 줄)는 있는데 못 읽었으면 블록이 없는 옛 계약이 아니라 오타 · 엉뚱한 절이다
NEAR=$(awk '
  /^[[:space:]]*(```|~~~)/ { if (fence) fence = 0; else { fence = 1; first = 1 } next }
  fence && first { first = 0; if (tolower($0) ~ /^#[[:space:]]*sprint[-_ ]?scope/) n++ }
  END { print n + 0 }' "$CONTRACT")

if [ -z "$SCOPE" ] && [ "$NEAR" -gt 0 ]; then
  say INVALID commit "범위 블록 표시는 있는데 읽지 못했다 — 절 제목 「## 범위 경계」 · 첫 줄 「# sprint-scope」 · 여는 줄 text 를 확인"
  [ -n "$BASE" ] && say INVALID scope "범위 블록을 읽지 못했다"
elif [ -z "$SCOPE" ]; then
  say SKIP commit "범위 목록 블록 없음"
  [ -n "$BASE" ] && say SKIP scope "범위 목록 블록 없음"
else
  dirty=$(git -C "$TOP" -c core.quotePath=false status --porcelain --no-renames -uall 2>/dev/null | cut -c4- | while IFS= read -r p; do
    [ -n "$HREL" ] && case $p in "$HREL"*) continue ;; esac
    in_scope "$p" && printf '%s\n' "$p"
  done)
  if [ -z "$dirty" ]; then say OK commit
  else say MISSING commit "n=$(printf '%s\n' "$dirty" | grep -c .) $(printf '%s\n' "$dirty" | head -5 | tr '\n' ' ')"; fi

  if [ -n "$BASE" ]; then
    ranged=$(git -C "$TOP" -c core.quotePath=false diff --no-renames --name-only "$BASE"..HEAD 2>/dev/null | while IFS= read -r p; do
      [ -n "$p" ] || continue
      [ -n "$HREL" ] && case $p in "$HREL"*) continue ;; esac
      printf '%s\n' "$p"
    done)
    outside=$(printf '%s\n' "$ranged" | while IFS= read -r p; do
      [ -n "$p" ] || continue
      in_scope "$p" || printf '%s\n' "$p"
    done)
    # 구간이 비면 잴 것이 없다 — 통과로 치지 않는다
    if [ -z "$ranged" ]; then say MISSING scope "n=0 — $BASE..HEAD 에 바뀐 파일이 없다"
    elif [ -z "$outside" ]; then say OK scope "n=$(printf '%s\n' "$ranged" | grep -c .)"
    else say INVALID scope "outside=$(printf '%s\n' "$outside" | grep -c .) $(printf '%s\n' "$outside" | head -5 | tr '\n' ' ')"; fi
  fi
fi

# ── 계약이 가리키는 측정 스크립트 ── .harness/.meta/… 또는 .meta/… 로 적힌 .sh · .py 만 본다.
# 측정이 만들어 낼 기록 · 결과 파일은 평가 전에 없어도 되므로 세지 않는다
refs=$(measure_inputs "$CONTRACT")
if [ -z "$refs" ]; then say SKIP measure_file "가리키는 스크립트 없음"
else
  gone=$(printf '%s\n' "$refs" | while IFS= read -r r; do [ -f "$CDIR/$r" ] || printf '%s\n' "$r"; done)
  if [ -z "$gone" ]; then say OK measure_file "n=$(printf '%s\n' "$refs" | grep -c .)"
  else say MISSING measure_file "$(printf '%s\n' "$gone" | tr '\n' ' ')"; fi
fi

# ── 개정 ── 느슨해지는 개정(amend_direction 또는 amend_direction_oracle 이 relaxing)은 같은 절에
# consent: 줄이 있어야 하고 그 값이 unanchored · pending 이면 통과 근거가 못 된다 (contract-schema §Amendment 사이드카).
# 동의 근거가 맞는지는 평가자가 읽는다 — 실제 개정 파일은 consent 값을 글로 풀어 쓴 것이 많아 낱말까지 맞추지 않는다
AMEND="$CDIR/$(printf '%s' "$CNAME" | sed 's/^sprint-contract/sprint-amendments/')"
if [ ! -f "$AMEND" ]; then say SKIP amendment "개정 파일 없음"
else
  # 절 안에 동의 줄이 없어도, 그 절 번호를 든 동의 줄 · 제목(예: 「## 사용자 동의 — A-01」)이 파일 어디든 있으면 동의가 적힌 것으로 본다
  bad=$(awk '
    function flush() { if (sec != "" && relax && (!cons || weak)) { order[++n] = sec; why[sec] = (weak ? "weak" : "none") } relax = 0; cons = 0; weak = 0 }
    /^## / { flush(); sec = $0; sub(/^## +/, "", sec); sub(/[[:space:]].*$/, "", sec) }
    { line = $0; gsub(/[*`]/, "", line); sub(/^[[:space:]]*[-+][[:space:]]*/, "", line) }
    /^## / { if (line ~ /(consent|동의)/) other[++m] = line; next }
    line ~ /^amend_direction(_oracle)?:[[:space:]]*relaxing/ { relax = 1 }
    line ~ /^consent:/ { cons = 1; if (line ~ /^consent:[[:space:]]*(unanchored|pending)/) weak = 1 }
    line ~ /(consent|동의)/ { other[++m] = line }
    END {
      flush()
      for (i = 1; i <= n; i++) {
        s = order[i]; hit = 0
        if (why[s] == "none") for (j = 1; j <= m; j++) if (index(other[j], s) > 0 && other[j] !~ /(unanchored|pending)/) { hit = 1; break }
        if (!hit) print s
      }
    }
  ' "$AMEND")
  if [ -z "$bad" ]; then say OK amendment
  else say INVALID amendment "동의 없는 느슨한 개정: $(printf '%s\n' "$bad" | tr '\n' ' ')"; fi
fi

# ── 앞 회차 리포트 ── 회차마다 같은 경로에 덮어쓰므로 커밋 안 된 채 남으면 이번 판으로 잘못 읽힌다
REPORT="$CDIR/$(printf '%s' "$CNAME" | sed 's/^sprint-contract/sprint-feedback/')"
if [ ! -f "$REPORT" ]; then say OK prev_report "리포트 없음 (첫 회차)"
elif ! git -C "$CDIR" rev-parse --git-dir >/dev/null 2>&1; then say SKIP prev_report "계약 폴더가 git 저장소가 아님"
elif [ -n "$(git -C "$CDIR" status --porcelain -- "$(basename "$REPORT")" 2>/dev/null)" ]; then
  say MISSING prev_report "$(basename "$REPORT") 가 커밋되지 않았다"
else say OK prev_report; fi

# 리포트의 Measure-Inputs-Sha256 칸에 옮길 값 — 다음 회차 재평가가 측정 스크립트가 그대로인지 이 값으로 본다 (reeval.md)
echo "MEASURE_INPUTS=$(measure_inputs_digest "$CONTRACT")"
echo "qa-precheck: ok=$ok missing=$missing invalid=$invalid skip=$skip"
[ $((missing + invalid)) -eq 0 ]
