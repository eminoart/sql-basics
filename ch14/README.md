# 14장. 유형별 실전 세트와 타이머 모의 코테: 여섯 카테고리에서 한 단계 위까지

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `expected/` — 정답 출력(내 결과와 비교)
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch14.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `mock.md`
- `problems.md`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1064 (42000) at line 1: You have an error in your SQL syntax; … near 'rank, …` | MySQL 8.4에서 `RANK`는 예약어 | `order_rank`처럼 다른 이름 |
| `ERROR 3593 (HY000) at line 1: You cannot use the window function 'rank' in this context.'` | 윈도우 함수는 `WHERE`보다 뒤에 계산됨(7장) | 인라인 뷰로 감싸 바깥 `WHERE` |
| `ERROR 1146 (42S02) at line 1: Table 'civic.nums' doesn't exist` | 자기 이름을 부르는 WITH에는 `RECURSIVE`가 있어야 함(10장) | `WITH RECURSIVE nums (n) AS (…)` |
