# 6장. 서브쿼리·WITH·집합 연산: 쿼리 안의 쿼리

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch06.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1242 (21000): Subquery returns more than 1 row` | 안쪽이 여러 행을 돌려줌 | 안쪽만 따로 실행해 행 수를 본다. 여러 값이 맞으면 `IN`, 값 하나가 맞으면 안쪽 조건을 좁히거나 집계 |
| `ERROR 1248 (42000): Every derived table must have its own alias` | 인라인 뷰 닫는 괄호 뒤에 별칭이 없음 | `) ol`처럼 별칭 |
| `ERROR 1222 (21000): The used SELECT statements have a different number of columns` | 위아래 SELECT의 열 개수가 다름 | 열 개수를 맞춘다 |
