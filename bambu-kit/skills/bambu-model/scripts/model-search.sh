#!/usr/bin/env bash
# 낱말 하나로 MakerWorld · Printables 에 올라온 모델을 함께 찾아 좋아요 많은 순으로 낸다.
# 사용: bash model-search.sh "<검색 낱말>"   (MODEL_SEARCH_LIMIT=<사이트당 개수>, 기본 20)
# 출력(표준 출력): 사이트<탭>번호<탭>좋아요<탭>제목<탭>주소 — 한 결과 한 줄. 제목 안 탭 · 줄바꿈은 빈칸으로 바꾼다
# 막힌 사이트는 표준 오류에 `BLOCKED <사이트> <이유>` 한 줄로 알리고, 다른 사이트 결과는 그대로 낸다
# 종료 코드: 0 두 곳 다 받음 · 3 한 곳만 막힘 · 2 두 곳 다 막힘 또는 인자 없음
# 모델 한 개 상세(설명 · 프로파일 · 댓글)는 /bambu-print-profile 의 「JSON 주소」 절로 받는다. 파일 내려받기는 셸에서 막혀
# 크롬으로 한다 — references/product-shape-sources.md
set -uo pipefail

if [ "$#" -lt 1 ] || [ -z "${1}" ]; then
  echo "사용법: bash model-search.sh \"<검색 낱말>\"" >&2
  exit 2
fi
query="$*"
limit=${MODEL_SEARCH_LIMIT:-20}
work=$(mktemp -d "${TMPDIR:-/tmp}/model-search.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT

encoded=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$query")
body=$(python3 -c 'import sys, json
q = "{searchPrints2(query:%s,limit:%d,ordering:makes_count){items{id name likesCount}}}" % (json.dumps(sys.argv[1]), int(sys.argv[2]))
print(json.dumps({"query": q}))' "$query" "$limit")

# MakerWorld 검색은 셸 curl 로 열린다 (2026-12-11 실측 HTTP 200). 모델 페이지는 Cloudflare 로 막힌다
curl -sS -o "$work/makerworld.json" -w '%{http_code}' \
  "https://makerworld.com/api/v1/search-service/select/design2?limit=$limit&keyword=$encoded" \
  > "$work/makerworld.code" 2> "$work/makerworld.err"
# Printables 는 주소 끝 빗금이 있어야 한다 — 없으면 301 빈 응답 (2026-12-11 실측)
curl -sS -o "$work/printables.json" -w '%{http_code}' -X POST "https://api.printables.com/graphql/" \
  -H 'content-type: application/json' --data "$body" \
  > "$work/printables.code" 2> "$work/printables.err"

python3 - "$work" <<'PY'
import json, os, sys

work = sys.argv[1]


def read(name):
    path = os.path.join(work, name)
    try:
        with open(path, encoding="utf-8", errors="replace") as handle:
            return handle.read()
    except OSError:
        return ""


def clean(text):
    return " ".join(str(text).replace("\t", " ").replace("\r", " ").replace("\n", " ").split())


def load(site):
    code = read(f"{site}.code").strip() or "000"
    error = clean(read(f"{site}.err"))
    raw = read(f"{site}.json")
    if error:
        return None, f"curl {error}"
    if code != "200":
        return None, f"HTTP {code}"
    try:
        return json.loads(raw), ""
    except ValueError:
        head = clean(raw)[:60]
        return None, f"JSON 아님 ({head})"


rows, blocked = [], []

data, why = load("makerworld")
if data is None or not isinstance(data.get("hits"), list):
    blocked.append(("makerworld", why or "hits 없음"))
else:
    for hit in data["hits"]:
        model = hit.get("id")
        rows.append(("makerworld", str(model), int(hit.get("likeCount") or 0), clean(hit.get("title", "")),
                     f"https://makerworld.com/en/models/{model}"))

data, why = load("printables")
items = None
if data is not None:
    items = ((data.get("data") or {}).get("searchPrints2") or {}).get("items")
if not isinstance(items, list):
    blocked.append(("printables", why or "searchPrints2.items 없음"))
else:
    for item in items:
        model = item.get("id")
        rows.append(("printables", str(model), int(item.get("likesCount") or 0), clean(item.get("name", "")),
                     f"https://www.printables.com/model/{model}"))

rows.sort(key=lambda row: (-row[2], row[0], row[1]))
for row in rows:
    print("\t".join(str(cell) for cell in row))
for site, why in blocked:
    print(f"BLOCKED {site} {why}", file=sys.stderr)
sys.exit({0: 0, 1: 3}.get(len(blocked), 2))
PY
