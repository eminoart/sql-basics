# 3장. 함수와 CASE: 글자·숫자·날짜를 다듬고 나누기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch03.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `functions.sql`
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1064 (42000): … near 'FROM orders WHERE order_date = '2026-11-30'' at line 1` | CASE를 `END`로 닫지 않음. 오류 위치가 `FROM`으로 찍혀 CASE가 원인인지 알아보기 어렵다 | `ELSE …` 다음 줄에 `END AS 별칭` |
| `ERROR 1630 (42000): FUNCTION shop.SUBSTRING does not exist. …` | 함수 이름과 괄호 사이 공백(`SUBSTRING (`) | 붙여 쓴다 `SUBSTRING(` |
| `ERROR 1582 (42000): Incorrect parameter count in the call to native function 'DATEDIFF'` | 다른 DBMS 습관으로 `DATEDIFF(DAY, a, b)`처럼 단위를 넣음 | MySQL은 `DATEDIFF(끝, 시작)` 인수 둘, 날 수만 |
| `ERROR 1064 (42000): … near 'DAYS) AS deadline …' at line 1` | `INTERVAL 7 DAYS`(복수형) | `INTERVAL 7 DAY` |
