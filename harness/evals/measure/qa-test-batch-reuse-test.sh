#!/usr/bin/env bash
# harness/scripts/qa-test-batch.sh 의 기록 다시 쓰기를 임시 git 저장소에서 잰다.
# 가짜 실행기가 불릴 때마다 횟수 파일에 한 줄을 더하므로, 다시 썼는지(횟수 그대로) 다시 돌렸는지(횟수 +1)를 센다.
# 다섯 경우: 같은 코드 → 다시 씀 · 추적 파일 고침 → 다시 돎 · 추적 안 된 새 파일 → 다시 돎 · --no-reuse → 다시 돎 ·
# 끝 줄 rc 가 없는(끊긴) 기록 → 다시 돎. 실패한 실행은 기록하지 않는 것도 잰다. QA_TEST_BATCH 로 대상 스크립트를 바꿀 수 있다.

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

if [ "$fails" -eq 0 ]; then echo "ALL PASS"; else echo "FAILED $fails"; exit 1; fi
