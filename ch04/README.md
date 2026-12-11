# 4장. 집계와 GROUP BY: 여러 행을 한 줄로

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch04.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1111 (HY000): Invalid use of group function` | WHERE에 `COUNT(*)` 같은 집계 함수. WHERE는 묶기 전에 행을 거르므로 아직 셀 그룹이 없다 | 조건을 `GROUP BY` 뒤 `HAVING`으로 |
| `ERROR 1055 (42000): Expression #2 of SELECT list is not in GROUP BY clause and contains nonaggregated column 'shop.customers.name' …` | GROUP BY에 없는 열을 SELECT에 씀(8.4 기본 sql_mode에 ONLY_FULL_GROUP_BY) | 그 열을 GROUP BY에 넣거나 집계 함수로 감싼다. 모드를 끄지 않는다 |
| `ERROR 1054 (42S22): Unknown column 'total_sales' in 'where clause'` | SELECT에서 붙인 별칭을 WHERE에서 씀(WHERE가 SELECT보다 먼저) | 집계 조건이면 HAVING, 행 조건이면 원래 식 |
