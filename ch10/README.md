# 10장. Oracle로 익히는 SQL 활용: 그룹 함수·계층형 질의·PIVOT·정규 표현식

실습 장소: 내 PC의 MySQL 8.4 + dbfiddle.uk 또는 FreeSQL(Oracle)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch10_mysql.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `ch10_oracle.sql`
- `ch10_oracle_dbfiddle.sql`
- `exam_traps.sql`
- `mistakes_mysql.sql`
- `mistakes_oracle.sql`
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1146 (42S02): Table 'civic.nums' doesn't exist` | 재귀 WITH에 `RECURSIVE`를 빠뜨림 | `WITH RECURSIVE nums (n) AS (…)` |
| `ERROR 3636 (HY000): Recursive query aborted after 1001 iterations. Try increasing @@cte_max_recursion_depth to a larger value.` | 재귀 쪽 SELECT에 멈춤 조건(`WHERE n < 23`)이 없음 | 멈춤 조건을 넣는다(한도를 올리는 건 답이 아님) |
| `ERROR 1406 (22001): Data too long for column 'path' at row 1` | 경로 열 너비를 첫 SELECT의 짧은 값이 정함 | 첫 SELECT에서 `CAST(… AS CHAR(100))` |
| `ORA-02000: missing AS keyword` | MySQL의 `WITH RECURSIVE`를 Oracle에 그대로 | `RECURSIVE`를 뺀다 |
| `ORA-32039: missing column alias list in recursive WITH clause element NUMS` | Oracle 재귀 WITH에 열 목록이 없음 | `WITH nums (n) AS (…)` |
| `ERROR 3889 (HY000): Secondary engine operation failed. …` | MySQL에 `GROUP BY CUBE (…)`. 문법은 통과하지만 CUBE는 HeatWave 보조 엔진에서만 실행돼 일반 서버에서는 보조 엔진이 없다는 이 오류 | ROLLUP + 빠진 소계를 UNION ALL |
