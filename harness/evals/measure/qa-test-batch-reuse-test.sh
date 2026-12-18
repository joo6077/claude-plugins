#!/usr/bin/env bash
# harness/scripts/qa-test-batch.sh 의 기록 다시 쓰기를 임시 git 저장소에서 잰다.
# 가짜 실행기가 불릴 때마다 횟수 파일에 한 줄을 더하므로, 다시 썼는지(횟수 그대로) 다시 돌렸는지(횟수 +1)를 센다.
# 다섯 경우: 같은 코드 → 다시 씀 · 추적 파일 고침 → 다시 돎 · 추적 안 된 새 파일 → 다시 돎 · --no-reuse → 다시 돎 ·
# 끝 줄 rc 가 없는(끊긴) 기록 → 다시 돎. 실패한 실행은 기록하지 않는 것도 잰다.
# 가져오기(--import-json): 통과 파일은 기록돼 평가자 실행이 다시 씀 · 실패 파일은 안 기록 · 끝나지 않은 JSON 은 안 기록 ·
# 실행 중 코드가 바뀌면(실행 전 지문 ≠ 지금 지문) 아무것도 안 기록. QA_TEST_BATCH 로 대상 스크립트를 바꿀 수 있다.

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(cd "$here/../../.." && pwd)
target=${QA_TEST_BATCH:-$root/harness/scripts/qa-test-batch.sh}
[ -f "$target" ] || { echo "대상 스크립트가 없다: $target" >&2; exit 2; }

work=$(mktemp -d "${TMPDIR:-/tmp}/qa-batch-reuse.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT
fails=0
check() {  # check <이름> <기대> <실제>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else printf 'FAIL %s\n기대: %s\n실제: %s\n' "$1" "$2" "$3"; fails=$((fails + 1)); fi
}

repo=$work/repo; mkdir -p "$repo"
git -C "$repo" init -q && git -C "$repo" config user.email t@t && git -C "$repo" config user.name t
echo 'a' > "$repo/code.txt"; echo 'x' > "$repo/t_test.txt"
git -C "$repo" add . && git -C "$repo" commit -qm init
count=$work/count; : > "$count"
runner=$work/runner.sh
cat > "$runner" <<R
#!/usr/bin/env bash
echo run >> "$count"
echo "00:01 +1: 이름 하나"
[ -f "$work/fail-next" ] && { rm -f "$work/fail-next"; echo "00:01 +1 -1: 이름 하나 [E]"; exit 1; }
exit 0
R
chmod +x "$runner"
runs() { wc -l < "$count" | tr -d ' '; }
batch() { (cd "$repo" && bash "$target" --out "$work/out" --cmd "$runner" "$@" -n '이름 하나' t_test.txt); }

batch >/dev/null;                         check 첫실행-돎 1 "$(runs)"
out=$(batch);                             check 같은코드-다시씀 1 "$(runs)"
check 다시씀-표시 1 "$(printf '%s\n' "$out" | grep -c '^FILE .* reused=/')"
check 다시씀-이름판정 1 "$(printf '%s\n' "$out" | grep -c '^NAME 이름 하나 PASS')"
check 다시씀-요약 1 "$(printf '%s\n' "$out" | grep -c 'reused=1$')"
echo b > "$repo/code.txt"; batch >/dev/null; check 추적파일고침-다시돎 2 "$(runs)"
batch >/dev/null;                         check 고친뒤같은코드-다시씀 2 "$(runs)"
echo n > "$repo/new.txt"; batch >/dev/null; check 새파일-다시돎 3 "$(runs)"
batch --no-reuse >/dev/null;              check no-reuse-다시돎 4 "$(runs)"
# 끊긴 기록 — 끝 줄 rc 를 지운다
rec=$(find "$repo/.git/harness-test-records" -name '*.log' -newer "$repo/new.txt" | head -1)
sed -i.bak '$d' "$rec" && rm -f "$rec.bak"
batch >/dev/null;                         check 끊긴기록-다시돎 5 "$(runs)"
# 실패한 실행은 남기지 않는다
echo c > "$repo/code.txt"; touch "$work/fail-next"
batch >/dev/null;                         check 실패-돎 6 "$(runs)"
batch >/dev/null;                         check 실패뒤-다시돎 7 "$(runs)"

# --- 가져오기 ---
mkjson() {  # mkjson <파일> <done 넣기 1|0> — t_test.txt 는 통과, f_test.txt 는 실패
  {
    echo '{"type":"start","time":0}'
    echo "{\"suite\":{\"id\":0,\"platform\":\"vm\",\"path\":\"$repo/t_test.txt\"},\"type\":\"suite\",\"time\":0}"
    echo "{\"suite\":{\"id\":1,\"platform\":\"vm\",\"path\":\"$repo/f_test.txt\"},\"type\":\"suite\",\"time\":0}"
    echo "{\"test\":{\"id\":1,\"name\":\"loading $repo/t_test.txt\",\"suiteID\":0},\"type\":\"testStart\",\"time\":0}"
    echo '{"testID":1,"result":"success","skipped":false,"hidden":true,"type":"testDone","time":10}'
    echo '{"test":{"id":2,"name":"이름 하나","suiteID":0},"type":"testStart","time":11}'
    echo '{"testID":2,"result":"success","skipped":false,"hidden":false,"type":"testDone","time":1200}'
    echo '{"test":{"id":3,"name":"이름 하나","suiteID":1},"type":"testStart","time":11}'
    echo '{"testID":3,"error":"x","stackTrace":"","isFailure":true,"type":"error","time":20}'
    echo '{"testID":3,"result":"failure","skipped":false,"hidden":false,"type":"testDone","time":30}'
    [ "$2" = 1 ] && echo '{"success":false,"type":"done","time":1300}'
  } > "$1"
}
echo y > "$repo/f_test.txt"; git -C "$repo" add . && git -C "$repo" commit -qm f
fpf=$work/fp; json=$work/r.json
imp() { (cd "$repo" && bash "$target" --import-json "$json" --cmd "$runner" --fingerprint "$(cat "$fpf")"); }
(cd "$repo" && bash "$target" --fingerprint-out "$fpf") >/dev/null
mkjson "$json" 1; out=$(imp)
check 가져오기-통과파일-기록 1 "$(printf '%s\n' "$out" | grep -c '^IMPORTED t_test.txt record=/')"
check 가져오기-실패파일-안기록 1 "$(printf '%s\n' "$out" | grep -c '^SKIPPED f_test.txt reason=failed$')"
check 가져오기-요약 1 "$(printf '%s\n' "$out" | grep -c '^SUMMARY imported=1 skipped=1$')"
before=$(runs); out=$(batch)
check 가져온기록-평가자가-다시씀 "$before" "$(runs)"
check 가져온기록-이름판정 1 "$(printf '%s\n' "$out" | grep -c '^NAME 이름 하나 PASS')"
check 가져온기록-끝줄 1 "$(printf '%s\n' "$out" | grep -c 'last=00:01 +1: All tests passed!')"
before=$(runs); (cd "$repo" && bash "$target" --out "$work/out" --cmd "$runner" f_test.txt) >/dev/null
check 실패파일-평가자가-돎 $((before + 1)) "$(runs)"
# 끝나지 않은 JSON — done 이 없다
echo e > "$repo/code.txt"; (cd "$repo" && bash "$target" --fingerprint-out "$fpf") >/dev/null
mkjson "$json" 0; out=$(imp)
check 끝안난JSON-안기록 1 "$(printf '%s\n' "$out" | grep -c '^SKIPPED t_test.txt reason=incomplete$')"
# 실행 중 코드가 바뀜 — 실행 전 지문을 재고 나서 고친다
echo f > "$repo/code.txt"; (cd "$repo" && bash "$target" --fingerprint-out "$fpf") >/dev/null
echo g > "$repo/code.txt"; mkjson "$json" 1; out=$(imp)
check 코드바뀜-안기록 1 "$(printf '%s\n' "$out" | grep -c '^SKIPPED t_test.txt reason=tree-changed$')"
before=$(runs); batch >/dev/null
check 코드바뀜뒤-평가자가-돎 $((before + 1)) "$(runs)"
# 실행 뒤에 생긴 JSON 이 저장소 안이어도 가져올 때 지문에서 빠진다 (지문 파일은 저장소 밖에 둔다)
(cd "$repo" && bash "$target" --fingerprint-out "$fpf") >/dev/null
mkjson "$repo/in.json" 1
out=$(cd "$repo" && bash "$target" --import-json in.json --cmd "$runner" --fingerprint "$(cat "$fpf")")
check 저장소안-JSON 1 "$(printf '%s\n' "$out" | grep -c '^IMPORTED t_test.txt')"
check 지문없이-가져오기-거절 2 "$( (cd "$repo" && bash "$target" --import-json in.json >/dev/null 2>&1); echo $?)"

if [ "$fails" -eq 0 ]; then echo "ALL PASS"; else echo "FAILED $fails"; exit 1; fi
