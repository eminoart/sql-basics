# 5장. JOIN: 테이블을 잇고 행 수를 세어 보기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch05.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1052 (23000): Column 'customer_id' in field list is ambiguous` | 두 표에 다 있는 열을 접두어 없이 씀 | `o.customer_id`처럼 별칭 접두어. 표가 둘 이상이면 모든 열에 붙인다 |
| `ERROR 1066 (42000): Not unique table/alias: 'regions'` | 같은 표를 두 번 쓰면서 별칭을 주지 않음 | `regions d`, `regions g`처럼 역할 별칭 |
| `ERROR 1054 (42S22): Unknown column 'c.customer_id' in 'on clause'` | 쉼표보다 JOIN이 먼저 묶여 ON에서 앞 표를 못 봄 | 쉼표 조인을 쓰지 않고 모두 `INNER JOIN … ON` |
