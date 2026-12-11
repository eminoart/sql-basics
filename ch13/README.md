# 13장. 코딩테스트 풀이 루틴: 문제 읽기부터 출력 형식까지

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `expected/` — 정답 출력(내 결과와 비교)
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch13.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `checklist.md`
- `problems.md`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1305 (42000) at line 1: FUNCTION game.TO_CHAR does not exist` | 플랫폼 DBMS를 MySQL로 둔 채 Oracle 문법 | DBMS 선택 확인, MySQL은 `DATE_FORMAT` |
| `ERROR 1064 (42000) … near 'FETCH FIRST 7 ROWS ONLY' at line 6` | MySQL 8.4에는 `FETCH FIRST`가 없음 | `LIMIT` |
| `ERROR 1055 (42000) … nonaggregated column 'shop.c.customer_id' which is not functionally dependent on columns in GROUP BY clause; this is incompatible with sql_mode=only_full_group_by` | 4장 ONLY_FULL_GROUP_BY | 한 행의 단위가 되는 열(번호)로 묶기 |
