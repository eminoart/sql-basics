# 7장. 윈도우 함수: 행을 남긴 채 순위와 누적 구하기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch07.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교
- `mistakes.sql` — 자주 하는 실수 재현
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 3593 (HY000): You cannot use the window function 'rank' in this context.'` | WHERE는 윈도우 함수보다 먼저 실행된다 | WITH·인라인 뷰로 순위를 붙인 뒤 바깥 WHERE |
| `ERROR 1054 (42S22): Unknown column 'row_no' in 'where clause'` | 별칭은 SELECT에서 생겨 WHERE에서 아직 없다(4장 별칭 오류와 같은 번호) | 위와 같음 |
| `ERROR 1064 (42000): … near 'rank …' at line 2` | MySQL 8.0부터 예약어 | `rank_no`처럼 다른 이름. 따옴표(`'rank'`·백틱)로 감싸면 되지만 책은 쓰지 않는다(style 6-1) |
