#!/usr/bin/env bash
set -eo pipefail

# 피드백 파일이 존재하고 유효한지 검증한다.
#
# Usage: bash verify-feedback.sh <saved-yaml-path>
# Output: PASS 또는 FAIL (with reason)
# Exit: 0=PASS, 1=FAIL

SAVED_PATH="${1:?Usage: verify-feedback.sh <saved-yaml-path>}"

# 1. 파일 존재 확인
if [[ ! -f "$SAVED_PATH" ]]; then
  echo "FAIL: 파일이 존재하지 않음 — $SAVED_PATH"
  exit 1
fi

# 2. 파일 비어있지 않음
if [[ ! -s "$SAVED_PATH" ]]; then
  echo "FAIL: 파일이 비어있음 — $SAVED_PATH"
  exit 1
fi

# 3. YAML 로 읽히는지 + 필수 칸 + 값
# 값 검사(정해진 낱말 · 숫자 범위 · 수 맞춤)는 python3 + yaml 이 있을 때만 돈다. 없으면 yq 로 칸 유무만 보고
# 그 사실을 둘째 줄에 적는다 — 못 본 것을 본 것처럼 PASS 한 줄만 내지 않는다.
# python3 이 Windows Store 스텁일 수 있으므로 실제로 도는지 확인한다
PYTHON_CMD=""
for c in python3 python; do
  if command -v "$c" &>/dev/null && "$c" -c "import yaml" &>/dev/null; then PYTHON_CMD="$c"; break; fi
done

if [[ -n "$PYTHON_CMD" ]]; then
  "$PYTHON_CMD" - "$SAVED_PATH" <<'PY'
import sys
import yaml

try:
    with open(sys.argv[1], encoding="utf-8") as f:
        d = yaml.safe_load(f)
except Exception as e:  # 읽기 · 형식 오류
    print(f"FAIL: YAML 로 읽을 수 없음 — {type(e).__name__}")
    sys.exit(1)
if not isinstance(d, dict):
    print("FAIL: 맨 위가 키-값 꼴이 아님")
    sys.exit(1)

for k in ["schema_version", "skill", "timestamp", "skill_version", "project_hash", "project_name", "outcome", "diagnosis"]:
    if d.get(k) is None:
        print(f"FAIL: {k} 누락")
        sys.exit(1)

bad = []


def enum(name, value, allowed):
    if value not in allowed:
        bad.append(f"{name} 값 [{value}] — {' · '.join(allowed)} 중 하나여야 한다")


def is_int(v):
    return isinstance(v, int) and not isinstance(v, bool)


enum("outcome", d["outcome"], ["completed", "failed", "blocked"])
enum("skill", d["skill"], ["sprint-contract", "qa-evaluator"])
diag = d["diagnosis"] if isinstance(d["diagnosis"], dict) else {}
if not isinstance(d["diagnosis"], dict):
    bad.append("diagnosis 가 키-값 꼴이 아니다")
if "cross_diagnosis_by" in diag:
    enum("diagnosis.cross_diagnosis_by", diag["cross_diagnosis_by"], ["sprint-contract", "qa-evaluator", "pending-parent", "none"])

if d["skill"] == "qa-evaluator":
    ev = d.get("evaluation")
    if not isinstance(ev, dict):
        bad.append("evaluation 누락")
        ev = {}
    else:
        enum("evaluation.verdict", ev.get("verdict"), ["APPROVE", "REJECT", "BLOCKED"])
        total, passed = ev.get("conditions_total"), ev.get("conditions_passed")
        for name, v in (("conditions_total", total), ("conditions_passed", passed)):
            if not is_int(v) or v < 0:
                bad.append(f"evaluation.{name} 값 [{v}] — 0 이상 정수여야 한다")
        l3 = ev.get("l3_coverage")
        if isinstance(l3, bool) or not isinstance(l3, (int, float)) or not 0 <= l3 <= 1:
            bad.append(f"evaluation.l3_coverage 값 [{l3}] — 0 과 1 사이 숫자여야 한다")
        extra = {}
        for name in ("conditions_na", "env_gaps", "invalid_evidence"):
            v = ev.get(name, 0)
            if not is_int(v) or v < 0:
                bad.append(f"evaluation.{name} 값 [{v}] — 0 이상 정수여야 한다")
                v = 0
            extra[name] = v
        if is_int(total) and is_int(passed):
            if passed > total:
                bad.append(f"evaluation.conditions_passed {passed} 이 conditions_total {total} 보다 크다")
            elif ev.get("verdict") == "APPROVE" and passed + sum(extra.values()) != total:
                bad.append(
                    f"APPROVE 인데 통과 {passed} + 해당 없음 {extra['conditions_na']} + 환경 탓 {extra['env_gaps']}"
                    f" + 무효 증거 {extra['invalid_evidence']} 이 전체 {total} 과 다르다 —"
                    " evaluation.conditions_na · env_gaps · invalid_evidence 에 모자란 수의 사유를 적는다"
                )
    checklist = diag.get("checklist") if isinstance(diag.get("checklist"), dict) else {}
    for name in ("l3_unreached", "bias_detected", "evidence_missing", "contract_misinterpret", "perspective_gap"):
        if not isinstance(checklist.get(name), bool):
            bad.append(f"diagnosis.checklist.{name} 값 [{checklist.get(name)}] — true 또는 false 여야 한다")

if bad:
    for b in bad:
        print(f"FAIL: {b}")
    sys.exit(1)
print("PASS")
PY
  exit $?
fi

if command -v yq &>/dev/null; then
  for field in schema_version skill timestamp skill_version project_hash project_name outcome diagnosis; do
    VAL=$(yq ".$field" "$SAVED_PATH" 2>/dev/null)
    if [[ "$VAL" == "null" || -z "$VAL" ]]; then
      echo "FAIL: $field 누락"; exit 1
    fi
  done
  echo "PASS"
  echo "WARN: 값 검사 생략 — python3 yaml 없음 (칸 유무만 확인)"
  exit 0
fi

echo "FAIL: python3 yaml 또는 yq 필수 — 형식 검증 불가"
exit 1
