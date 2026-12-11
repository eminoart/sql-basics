# 2장. WHERE와 정렬: 원하는 행만 거르고, NULL이라는 '모름' 다루기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch02.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1054 (42S22): Unknown column '완료' in 'where clause'` | 문자 값에 작은따옴표를 빠뜨림 → 열 이름으로 읽음 | `'완료'` |
| `ERROR 1064 (42000): You have an error in your SQL syntax; … near 'ORDER BY total_amount DESC' at line 1` | `LIMIT 5 ORDER BY …`처럼 순서를 바꿔 씀 | `ORDER BY` 다음 `LIMIT` |
| `ERROR 1064 (42000): … near ''VIP'' at line 1` | `grade IS 'VIP'` (IS는 NULL에만) | `grade = 'VIP'` |
