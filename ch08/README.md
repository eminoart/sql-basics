# 8장. SQLD 지도와 Oracle 첫 실행: 한 쿼리, 두 방언

실습 장소: dbfiddle.uk 또는 FreeSQL(Oracle) + 내 PC의 MySQL 8.4

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch08_oracle.sql`
- `dialects.md`
- `dialects_mysql.sql`
- `dialects_oracle.sql`
- `exam_traps.sql`
- `oracle_setup.sql`
- `oracle_setup_dbfiddle.sql`
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ORA-01861: literal does not match format string` | 날짜 열을 `'2026-11-01'` 글자와 비교. 세션 날짜 형식이 DD-MON-RR | `DATE '2026-11-01'` |
| `ORA-03049` (LIMIT 줄) | MySQL의 LIMIT은 Oracle에 없음 | `FETCH FIRST n ROWS ONLY` |
| `ORA-00904: "IFNULL": invalid identifier` | MySQL 함수 이름(IFNULL·NOW·DATE_FORMAT·CHAR_LENGTH) | NVL·SYSDATE·TO_CHAR·LENGTH |
| `ORA-03048` (AS 자리) | `FROM orders AS o`처럼 표·인라인 뷰 별칭 앞 AS | AS를 뺀다(열 별칭 AS는 됨) |
| FreeSQL에서 CREATE TABLE이 `ORA-01031: insufficient privileges` + Sign in 창 | 로그인하지 않음 | 로그인 뒤 다시 실행, 또는 dbfiddle |
