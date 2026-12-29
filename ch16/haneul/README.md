# 하늘의 과제: 푸른시 구별 민원 처리 기간과 미처리 비율

데이터: `civic`의 `complaints`·`regions`, 2026년 1월 1일~11월 30일 접수
전체 / 도구: MySQL 8.4, gpt-6.2-sol·gemini-3.8-flash

포트폴리오 한 장(`../portfolio-template.md`)이 링크하는 전체 기록의 예입니다. 끝의
7절은 같은 쿼리를 Oracle로 바꿔 달라고 한 기록입니다.

## 1. 질문

통계를 공개·보고하기 전에 숫자를 검증하는 자리입니다.

> 구마다 민원 수, 미처리 민원 수, 미처리 비율, 처리된 민원의 평균
> 처리 기간을 구한다.

정의와 출력 명세

- 미처리 = `processed_date`가 NULL이거나 빈 문자열(`''`).
  `processed_date`는 글자 열(VARCHAR(10))입니다.
- 처리 기간 = 접수 날짜와 처리 날짜의 날짜 차(일). 같은 날 처리는
  0일. 평균에는 처리된 민원만.
- 구는 동(`region_id`) → 구(`parent_id`)로 찾는다. `region_id`가 NULL
  이면 '지역 미상' 한 행.
- 열: `gu_name`, `complaints`, `unprocessed`, `unprocessed_rate`(%),
  `avg_days`(일). 비율·평균은 소수 첫째 자리 반올림.
- 정렬: 구의 `region_id`, '지역 미상'은 맨 끝 / 결과: 5행

법이 정한 처리 기간 계산법(공휴일 등)은 이 과제의 정의가 아닙니다
(`research/ch16.md` 4-3, 조문 미확인).

## 2. 요청서

`../prompts/haneul-prompt.txt`

## 3. AI 초안

(gpt-6.2-sol·gemini-3.8-flash, 2026-12-11) 받은 그대로:
`ai_openai.sql`, `ai_gemini.sql`. 원문은 `../ai_response.md`.

- OpenAI: 구 목록(regions의 구 4곳 + '지역 미상')을 먼저 만들고
  집계를 `<=>`(NULL끼리도 같다고 보는 MySQL 비교)로 이었습니다.
  처리일은 `STR_TO_DATE(NULLIF(processed_date, ''), '%Y-%m-%d')`.
- Gemini: 동 → 구로 `LEFT JOIN` 두 번, `COALESCE(gu.region_name,
  '지역 미상')`. 처리일 글자를 그대로 `DATEDIFF`에 넣었습니다.
- 둘 다 미처리를 `IS NULL OR = ''`로 셌습니다. MySQL에 없는
  함수(MEDIAN 등)는 나오지 않았습니다.

- 실행: 두 쿼리 모두 오류·경고 없음.
- 채점기(`../test/grade.py`, 기준 `../expected/haneul.tsv`): 두 쿼리 모두
  **통과** — 열 이름·순서, 행 수, 정렬, 값이 정답 출력과 모두 같습니다.

## 4. 검증 다섯 가지

쿼리는 `verify.sql`. 처리일 글자가
날짜로 어떻게 읽히는지 보는 단계는
`../_steps/14-haneul-cleaned/haneul/step.sql`.

| 검증 | 무엇에 대 봤나 | 기준(실행 값) | AI 초안(두 모델) | 판정 |
|---|---|---|---|---|
| ① 행 수 | 구 수 + 지역 미상 | 4 + 1 = 5행 | 같음 | 맞음 |
| ② 기준 숫자 | `complaints`·`unprocessed` 합(2·4장 기준표) | 2,400 · 221 | 같음 | 맞음 |
| ② 기준 숫자 | 미처리 = 상태가 완료 아닌 민원 | 접수 118 + 처리중 103 | 같음 | 맞음 |
| ③ 경계값 | 날짜 차(DATEDIFF)와 24시간 단위(TIMESTAMPDIFF) | 평균 6.1일 · 5.1일 | 같음 | 맞음 |
| ③ 경계값 | 접수한 날 처리(0일) | 209건 | 같음 | 맞음 |
| ④ NULL | 처리일 NULL과 빈 문자열 | 183 · 38 | 같음 | 맞음 |
| ④ NULL | 지역 NULL(INNER JOIN이면 빠짐) | 269건, 이어지는 줄 2,131 | 같음 | 맞음 |
| ⑤ 중복 | 동 → 구로 두 번 이은 뒤 행 수 | 2,400 그대로 | 같음 | 맞음 |
| 그 밖 | MySQL에 없는 함수(MEDIAN 등) | MySQL 함수만 | 나오지 않음 | 맞음 |
| 그 밖 | 방언: Oracle로 바꾼 쿼리(7절) | 작은 판 MySQL 결과 5행 | 두 모델 모두 5행, 값 같음 | 맞음 |

'AI 초안' 칸: 두 모델 쿼리 모두 정답 출력과 값까지 같아서(채점기
통과), 각 항목의 기준이 결과에 그대로 맞았습니다.

## 5. 최종 쿼리와 결과

AI 초안 두 개 모두 고칠 곳이 없었습니다. 아래는 이 책의 정답
`answer.sql`(출력 `../expected/haneul.tsv`)이고, AI 초안의 결과도 같습니다.

| gu_name | complaints | unprocessed | unprocessed_rate | avg_days |
|---|---|---|---|---|
| 햇빛구 | 568 | 59 | 10.4 | 6.1 |
| 강물구 | 572 | 52 | 9.1 | 5.8 |
| 솔숲구 | 544 | 49 | 9.0 | 6.6 |
| 바람구 | 447 | 39 | 8.7 | 5.8 |
| 지역 미상 | 269 | 22 | 8.2 | 5.7 |

## 6. 검증 한 줄

"미처리를 NULL만 보면 빈 문자열 38건이 빠지는 걸 확인하고, 미처리 합 221을 상태가 완료 아닌 민원 수와 맞췄어요. 지역을 모르는 269건은 따로 한 행으로 남겼어요."

## 7. Oracle로 바꾸기(방언)

요청서: `../prompts/haneul-oracle-prompt.txt`. 3절의 OpenAI MySQL
쿼리를 그대로 넣고 Oracle AI Database 26ai로 바꿔 달라고 했습니다
(gpt-6.2-sol·gemini-3.8-flash, 2026-12-11, 받은 그대로
`ai_openai_oracle.sql`·`ai_gemini_oracle.sql`).

대 본 방법: 전체 판은 Oracle에 없어서 작은 판으로 양쪽을 맞췄습니다.

1. MySQL: `data/mini/civic_mini.sql`(regions 29행·complaints 80행)을
   넣고 `mini_check.sql`(정답과 두 MySQL 초안) 실행 → 세 쿼리 모두
   같은 5행(`../expected/haneul_mini.tsv`).
2. Oracle: 같은 작은 판을 옮긴 `oracle_setup.sql`(빈 문자열는 처음부터
   NULL)을 dbfiddle Oracle 26ai에 넣고 `oracle_check.sql`(29행 / 80·
   처리일 61·주소 74·지역 NULL 6)과 두 Oracle 쿼리를 실행.
3. 대조.

| 구 | 민원 | 미처리 | 미처리 비율 | 평균 처리(일) |
|---|---|---|---|---|
| 햇빛구 | 22 | 3 | 13.6 | 5.5 |
| 강물구 | 16 | 4 | 25.0 | 4.7 |
| 솔숲구 | 18 | 6 | 33.3 | 6.9 |
| 바람구 | 18 | 3 | 16.7 | 3.9 |
| 지역 미상 | 6 | 3 | 50.0 | 5.0 |

- 결과: 두 Oracle 쿼리 모두 5행, 값이 MySQL과 같습니다.
- 보이는 모양만 다릅니다: Oracle은 `25.0`·`50.0`·`5.0`을 `25`·`50`·`5`로
  보입니다. Gemini 쿼리는 열 별칭에 따옴표가 없어 열 이름이 `GU_NAME`처럼
  대문자로 나왔습니다(OpenAI는 `"gu_name"`처럼 따옴표로 소문자 유지).
- 바뀐 곳(두 모델 같음): `DATEDIFF(STR_TO_DATE(…), DATE(…))` →
  `TO_DATE(…, 'YYYY-MM-DD') - TRUNC(received_at)`, `<=>` → `(= OR 둘
  다 IS NULL)`, `ORDER BY gu_id IS NULL, gu_id` → `ORDER BY gu_id ASC
  NULLS LAST`, `FROM dual` 더함, `processed_date = ''` 조건 뺌(Oracle은
  빈 문자열가 NULL). OpenAI는 평균을 소수 넷째 자리로 한 번 반올림한 뒤
  첫째 자리로 반올림했습니다. 이 작은 판에서는 결과가 같았습니다.
