#!/usr/bin/env bash
# 마무리 확인 스크립트(harness/scripts/qa-finish-check.sh) 시험.
# 빠진 단계마다 그 이름이 출력에 나오고 종료 코드가 1 인지, 다 됐을 때만 0 인지 본다.
# 종료 코드 의미는 harness/evals/gate-exit-codes.md 를 따른다.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# FINISH_CHECK_SCRIPTS 를 주면 그 폴더의 스크립트를 잰다 (한 줄 바꾼 사본으로 이 시험이 실제로 잡는지 볼 때 쓴다)
HS="${FINISH_CHECK_SCRIPTS:-${SCRIPT_DIR}/../../../scripts}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/finish-check-test.XXXXXX")"
WORK="$(cd "${WORK}" && pwd -P)"
trap 'rm -rf "${WORK}"' EXIT
export HOME="${WORK}/home"
mkdir -p "${HOME}"
unset HARNESS_CONTRACT HARNESS_CONTRACT_ROOT HARNESS_SPRINT_SLUG

pass=0; fail=0
expect() {  # expect <라벨> <기대 종료 코드> <출력에 있어야 할 글자> <명령…>
  local label=$1 want_rc=$2 want=$3; shift 3
  local out rc
  out=$("$@" 2>&1); rc=$?
  if [ "$rc" = "$want_rc" ] && [[ "$out" == *"$want"* ]]; then
    echo "PASS: $label (rc=$rc · '$want')"; pass=$((pass + 1))
  else
    echo "FAIL: $label — 기대 rc=$want_rc · '$want', 실제 rc=$rc"; printf '      %s\n' "${out//$'\n'/$'\n'      }"; fail=$((fail + 1))
  fi
}
new_project() {  # new_project <이름> <status> — 계약 경로를 출력
  local d="${WORK}/$1/.harness"
  mkdir -p "$d"
  printf -- '---\nfeature: "시험"\nslug: demo\nstatus: %s\n---\n\n## Script\n- [ ] 스크립트-01: 시험 조건\n' "$2" \
    > "$d/sprint-contract-demo.md"
  echo "$d/sprint-contract-demo.md"
}
report() {  # report <계약> <판정 줄> — 결과 파일을 1 분 전 시각으로 만든다
  local r="${1/sprint-contract-/sprint-feedback-}"
  printf '# QA\n\n%s\nEvaluated: 2026-12-20 10:00\n' "$2" > "$r"
  touch -t "$(date -v-1M '+%Y%m%d%H%M.%S' 2>/dev/null || date -d '1 minute ago' '+%Y%m%d%H%M.%S')" "$r"
}
save() {  # save <계약> <verdict> <cross> [outcome] — 저장된 경로를 출력
  local draft="${WORK}/draft-$RANDOM.yaml"
  cat > "$draft" <<YAML
schema_version: 1
timestamp: "2026-12-20T10:00:00+09:00"
skill: qa-evaluator
skill_version: "0.0.0"
outcome: ${4:-completed}
evaluation:
  verdict: $2
  conditions_total: 1
  conditions_passed: $([ "$2" = APPROVE ] && echo 1 || echo 0)
  l3_coverage: 1.0
  reject_reasons: []
diagnosis:
  checklist:
    l3_unreached: false
    bias_detected: false
    evidence_missing: false
    contract_misinterpret: false
    perspective_gap: false
  cross_diagnosis_by: $3
  cross_diagnosis_notes: "시험"
  improvement_suggestions: []
YAML
  (cd "$(dirname "$(dirname "$1")")" && HARNESS_CONTRACT="$1" bash "${HS}/save-feedback.sh" evaluator "$draft" 2>/dev/null)
}
run() { bash "${HS}/qa-finish-check.sh" "$@"; }
ago() {  # ago <초> <파일> — 파일 시각을 그만큼 전으로
  touch -t "$(date -v-"$1"S '+%Y%m%d%H%M.%S' 2>/dev/null || date -d "$1 seconds ago" '+%Y%m%d%H%M.%S')" "$2"
}

echo "=== qa-finish-check Test ==="

expect "인자 없음" 2 "USAGE" run
expect "없는 계약" 2 "UNREADABLE" run "${WORK}/none.md"

C=$(new_project p1 active)
expect "결과 파일 없음" 1 "MISSING report" run "$C"

report "$C" "판정: 통과"
expect "판정 줄 없음" 1 "MISSING verdict" run "$C"

report "$C" "Verdict: APPROVE"
expect "통과인데 완료 표시 없음" 1 "MISSING status" run "$C"
expect "통과인데 피드백 없음" 1 "MISSING feedback" run "$C"

C=$(new_project p2 "done"); report "$C" "Verdict: APPROVE"
S=$(save "$C" APPROVE pending-parent)
[ -f "$S" ] || { echo "FAIL: 시험 준비 — 피드백을 저장하지 못했다"; exit 2; }
expect "다 됨 · 교차 진단 대기" 0 "PENDING cross_diagnosis" run "$C"
expect "다 됨 · 끝 확인에서 교차 진단 대기는 빠진 것" 1 "MISSING cross_diagnosis" run "$C" --final
sed -i.bak 's/cross_diagnosis_by: pending-parent/cross_diagnosis_by: sprint-contract/' "$S" && rm -f "$S.bak"
expect "다 됨 · 끝 확인" 0 "missing=0 invalid=0 pending=0" run "$C" --final

touch -t 202001010000 "$S"
expect "결과 파일보다 오래된 피드백" 1 "MISSING feedback" run "$C"

C=$(new_project p3 "done"); report "$C" "Verdict: APPROVE"
S=$(save "$C" APPROVE none); sed -i.bak 's/^outcome: completed/outcome: success/' "$S" && rm -f "$S.bak"
expect "형식 밖 피드백" 1 "INVALID feedback" run "$C"

C=$(new_project p7 "done"); report "$C" "Verdict: APPROVE"
S=$(save "$C" APPROVE none); cp "$S" "${S%.yaml}-b.yaml"; printf 'evaluation: [깨짐: {{\n' >> "${S%.yaml}-b.yaml"
expect "정상 피드백 옆에 깨진 피드백" 1 "INVALID feedback_unreadable" run "$C"

# 같은 폴더의 다른 계약 · 다른 스킬 피드백을 이 계약 것으로 세지 않는다 (교차 진단 2026-12-20 이 찾은 빈틈)
C=$(new_project p8 "done"); report "$C" "Verdict: APPROVE"
OTHER="${C%demo.md}other.md"; cp "$C" "$OTHER"
save "$OTHER" APPROVE none >/dev/null
expect "다른 계약의 피드백만 있음" 1 "MISSING feedback" run "$C"
S=$(save "$C" APPROVE none); sed -i.bak 's/^skill: qa-evaluator/skill: sprint-contract/' "$S" && rm -f "$S.bak"
expect "다른 스킬의 피드백만 있음" 1 "MISSING feedback" run "$C"

# 여러 건이면 가장 새 것을 본다 — 두 건의 시각을 맞바꾸면 결과도 바뀌어야 한다
C=$(new_project p9 "done"); report "$C" "Verdict: APPROVE"
BAD=$(save "$C" APPROVE none); sed -i.bak 's/^outcome: completed/outcome: success/' "$BAD" && rm -f "$BAD.bak"
GOOD2=$(save "$C" APPROVE none)
ago 30 "$BAD"; ago 0 "$GOOD2"
expect "옛 것은 형식 밖 · 새 것은 정상" 0 "OK feedback" run "$C" --final
ago 0 "$BAD"; ago 30 "$GOOD2"
expect "옛 것은 정상 · 새 것은 형식 밖" 1 "INVALID feedback" run "$C" --final

C=$(new_project p4 "done"); report "$C" "Verdict: REJECT"
expect "거부인데 완료 표시" 1 "INVALID status" run "$C"

C=$(new_project p5 active); report "$C" "Verdict: REJECT"
save "$C" REJECT none >/dev/null
expect "거부 · 다 됨" 0 "missing=0 invalid=0" run "$C" --final

C=$(new_project p6 active); report "$C" "Verdict: MAYBE"
expect "모르는 판정 낱말" 1 "INVALID verdict" run "$C"

# --- 피드백 값 검사 (verify-feedback.sh) — 칸은 다 있는데 값이 형식 밖인 경우 ---
vf() { bash "${HS}/verify-feedback.sh" "$@"; }
mutate() {  # mutate <sed 식> — 통과하는 저장본을 새로 만들어 한 줄만 바꾼 경로를 출력
  local c s
  c=$(new_project "v$RANDOM" "done"); report "$c" "Verdict: APPROVE"
  s=$(save "$c" APPROVE none)
  sed -i.bak "$1" "$s" && rm -f "$s.bak"
  echo "$s"
}
expect "값 검사 · 고치지 않은 저장본" 0 "PASS" vf "$(mutate 's/^$//')"
expect "값 검사 · outcome 낱말" 1 "FAIL: outcome 값 [approved]" vf "$(mutate 's/^outcome: completed/outcome: approved/')"
expect "값 검사 · 스킬 낱말" 1 "FAIL: skill 값 [reviewer]" vf "$(mutate 's/^skill: qa-evaluator/skill: reviewer/')"
expect "값 검사 · 판정 낱말" 1 "FAIL: evaluation.verdict 값 [PASS]" vf "$(mutate 's/verdict: APPROVE/verdict: PASS/')"
expect "값 검사 · 교차 진단 낱말" 1 "FAIL: diagnosis.cross_diagnosis_by 값 [parent]" vf "$(mutate 's/cross_diagnosis_by: none/cross_diagnosis_by: parent/')"
expect "값 검사 · 도달 비율 범위" 1 "FAIL: evaluation.l3_coverage 값 [95]" vf "$(mutate 's/l3_coverage: 1.0/l3_coverage: 95/')"
expect "값 검사 · 통과 수가 전체보다 큼" 1 "보다 크다" vf "$(mutate 's/conditions_passed: 1/conditions_passed: 2/')"
expect "값 검사 · 통과인데 수가 모자람" 1 "전체 3 과 다르다" vf "$(mutate 's/conditions_total: 1/conditions_total: 3/')"
expect "값 검사 · 모자란 수에 사유 칸" 0 "PASS" vf "$(mutate 's/conditions_total: 1/conditions_total: 3\n  conditions_na: 1\n  env_gaps: 1/')"
expect "값 검사 · 체크리스트 참거짓" 1 "FAIL: diagnosis.checklist.bias_detected 값 [maybe]" vf "$(mutate 's/bias_detected: false/bias_detected: maybe/')"

# --- 값을 못 보는 환경 — yaml 모듈 없는 python 만 있을 때. 못 본 것을 통과로 내지 않는다 ---
FAKE="${WORK}/fakebin"; mkdir -p "$FAKE"
printf '#!/bin/sh\nexit 1\n' > "$FAKE/python3"; cp "$FAKE/python3" "$FAKE/python"
printf '#!/bin/sh\necho ok\n' > "$FAKE/yq"
chmod +x "$FAKE/python3" "$FAKE/python" "$FAKE/yq"
GOOD=$(mutate 's/^$//')
expect "yaml 없음 · 마무리 확인은 못 잼" 2 "NOPYTHON" env PATH="$FAKE:$PATH" bash "${HS}/qa-finish-check.sh" "$C"
expect "yaml 없음 · 값 검사 못 함을 알림" 0 "WARN: 값 검사 생략" env PATH="$FAKE:$PATH" bash "${HS}/verify-feedback.sh" "$GOOD"

echo "finish-check-test: pass=$pass fail=$fail"
[ "$fail" -eq 0 ]
