# 제품 모양 찾기 — 출처별 받는 법

특정 제품에 맞춘 받침(그리드 상자 홈 · 거치대)을 그리기 전에 제품 이름으로 실제 모양 · 치수를 찾는 법이다.
차례는 `SKILL.md` 의 `### 1-1. 제품 모양 찾기` 를 따른다. 이 문서는 출처마다 명령 · 막히는 자리 · 크롬으로 받는 법을 적는다.
2026-12-11 서랍 그리드 세션에서 다섯 제품으로 직접 해 본 결과다.

## 셸이 되는 곳과 막히는 곳

검색은 셸 `curl` 로 된다. 파일 내려받기와 일부 페이지는 Cloudflare(봇 차단 서비스)에 막혀 사용자 크롬(`mcp__claude-in-chrome__*`)으로 받는다.
화면 없는 브라우저(Playwright headless)도 같은 자리에서 막혔다 — 크롬 확장은 사용자 로그인 · 쿠키가 있는 진짜 크롬이라 통과한다.

| 자리 | 셸에서 | 크롬으로 |
| --- | --- | --- |
| MakerWorld 검색 | 된다 — HTTP 200 | 필요 없음 |
| MakerWorld 모델 페이지 · 파일 | `Just a moment...` 와 HTTP 403 | 모델 페이지의 내려받기 버튼을 누른다 → `~/Downloads` |
| Printables 검색 | 된다 — 주소 끝 빗금 `graphql/` 필수, 없으면 301 빈 응답 | 필요 없음 |
| Printables 파일 | `getDownloadLink` 가 `turnstile_verification_failed` | 모델 페이지 Files 의 내려받기 버튼 |
| fccid.io 외관 사진 PDF | fccid.io 가 HTTP 403 | 페이지 안 fetch 뒤 `a.download` 링크 클릭 (아래) |
| 제조사 설명서 PDF | 대개 된다 | 막히면 크롬에서 PDF 를 연 뒤 같은 방법 |
| GrabCAD | 로그인 필요 | 로그인한 크롬에서 Download files |

## 1. 제조사 설명서 치수 도면

1. 「<제품 이름> user guide pdf」 · 「<모델 번호> dimensions」 로 찾는다. 판매점 · 제조사 지원 페이지에 사용 설명서 PDF 가 있는 경우가 많다.
2. 받은 PDF 에서 치수 쪽을 찾는다. `pdftotext -layout <파일>.pdf - | grep -n -i 'dimension'` 으로 쪽을 좁히고,
   `pdftoppm -f <쪽> -l <쪽> -r 200 -png <파일>.pdf <이름>` 으로 그림을 뽑아 읽는다.
3. 도면의 픽셀 길이를 공식 치수(가로 · 세로 · 높이)로 나눠 축척을 맞추고, 바닥 윤곽 · 다리 자리 · 튀어나온 곳을 mm 로 옮긴다.

## 2. FCC 외관 사진

미국에서 파는 무선 기기는 FCC ID 가 있고, 등록 서류 가운데 External Photos 에 자 위에 놓고 찍은 사진이 있다.

1. 제품 바닥 · 상자 · 설명서의 FCC ID 를 찾는다(예: `2AFKNPF2203`). 모르면 「<제품 이름> FCC ID」 로 찾는다.
2. `https://fccid.io/<FCC ID>` 에서 External Photos 문서를 찾는다. 셸 curl 은 HTTP 403 이라 크롬으로 받는다.
3. 크롬에서 그 문서 페이지를 연 뒤 `mcp__claude-in-chrome__javascript_tool` 로 아래를 돌린다 — 같은 출처에서 받은 파일을 내려받기 링크로 저장한다.

   ```javascript
   const url = document.querySelector('a[href$=".pdf"]').href;   // 페이지에 걸린 PDF 링크. 여럿이면 External Photos 것을 고른다
   const blob = await (await fetch(url)).blob();
   const a = document.createElement('a');
   a.href = URL.createObjectURL(blob);
   a.download = 'external-photos.pdf';
   document.body.appendChild(a); a.click(); a.remove();
   ```

4. `~/Downloads/external-photos.pdf` 를 `pdftoppm` 으로 쪽마다 그림으로 뽑고, 사진 속 자 눈금으로 축척을 맞춘다.
   무선 모듈만 등록된 제품(예: PS5 본체)은 본체 사진이 없다 — 다음 출처로 간다.

## 3. GrabCAD 제품 CAD

`https://grabcad.com/library?query=<제품 이름>` 에서 찾는다. 제조사 공식 모델이 있으면 가장 정확하다.
내려받기는 로그인이 필요해 사용자 크롬에서 Download files 를 누른다. STEP 이면 CadQuery 로 바로 읽어 바닥 단면을 뜬다.

## 4. 이미 올라온 맞춤 모델 (MakerWorld · Printables · Thingiverse)

공식 자료가 없을 때 다른 사람이 실물에 맞춰 만든 받침 · 거치대를 받아, 제품이 앉는 면을 잰다.
보통은 `scripts/model-search.sh "<제품 이름>"` 하나로 두 사이트를 함께 찾는다. 창구를 직접 부를 때는 아래 블록을 쓴다 — 검색 낱말은 환경변수 `Q` 로 받는다.

MakerWorld 검색 (결과는 `hits[].id · title · likeCount`):

```bash
# 낱말: 환경변수 Q
curl -sS "https://makerworld.com/api/v1/search-service/select/design2?limit=20&keyword=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$Q")"
```

Printables 검색 (결과는 `data.searchPrints2.items[].id · name · likesCount`, 주소 끝 빗금 필수):

```bash
# 낱말: 환경변수 Q
curl -sS -X POST "https://api.printables.com/graphql/" -H 'content-type: application/json' \
  --data "$(python3 -c 'import sys, json; print(json.dumps({"query": "{searchPrints2(query:%s,limit:20,ordering:makes_count){items{id name likesCount}}}" % json.dumps(sys.argv[1])}))' "$Q")"
```

- 정렬은 `makes_count` 를 쓴다 — `-likes_count` 는 거부된다.
- 모델 하나의 설명 · 프로파일 · 댓글은 `/bambu-print-profile` 의 「JSON 주소」 절로 받는다. 다시 짜지 않는다.
- 파일은 크롬에서 모델 페이지를 열고 내려받기 버튼을 누른다(`mcp__claude-in-chrome__find` 로 버튼을 찾아 클릭). `~/Downloads` 에 STL · 3mf 가 생긴다.
- Thingiverse 는 공식 창구가 토큰을 요구한다. 토큰이 없으면 크롬에서 `https://www.thingiverse.com/search?q=<낱말>` 을 열어 본다.
- 받은 모델에서 제품이 앉는 면(홈 바닥 · 다리 자리 · 케이블 길)을 단면으로 재서 쓴다. 남의 모델 모양을 그대로 베끼지 않는다.

## 5. 사용자에게 사진 부탁

앞 출처에서 바닥 모양을 못 얻으면 사용자에게 부탁한다 — 자를 제품 옆에 대고 바로 위에서 찍은 바닥 사진,
케이블 · 플러그가 있으면 꽂은 채 옆에서 찍은 사진. 위에서 비스듬히 찍으면 원근 때문에 치수가 틀어진다.

## 2026-12-11 실측 5 제품

| 제품 | 출처 | 얻은 것 |
| --- | --- | --- |
| 소니 PS5 슬림 디지털 (가로 눕힘) | MakerWorld 3302193 가로 받침 (크롬 내려받기) | 바닥 홈 모양. 공식 크기 358×80×216 은 소니 안전 안내서 PDF 13 쪽. FCC 는 무선 모듈만이라 본체 사진 없음 |
| 소니 듀얼센스 충전 거치대 CFI-ZDS1 | Printables 467335 벽걸이 V2 (크롬 내려받기) | 거치대 바닥 · 뒤 DC 단자 자리. 공식 크기 52×62×159 · 180 g |
| 뷰소닉 X2-4K Pro 프로젝터 | 제조사 설명서 PDF 60 쪽 Projector Dimensions | 위 355×251 · 렌즈 돌출 · 앞 높이 121 · 다리 2 개 |
| MFM PF2203 3in1 맥세이프 충전기 (= Spigen ArcField) | FCC 2AFKNPF2203 External Photos (크롬 fetch) | 자 위 사진 7 장 · 뒤 USB-C 자리 |
| 래디어스 원통 | 사용자 실측 R60 | 지름 120 원 |
