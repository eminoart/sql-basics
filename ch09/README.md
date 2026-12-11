# 9장. 데이터 모델링: 엔터티·관계·식별자·정규화

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch09.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `model_sheet.md`
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1146 (42S02): Table 'shop.order_sheet' doesn't exist` | `order_sheet`는 그 문장 안에서만 있는 이름(WITH). 테이블이 아니다 | `WITH`부터 `;`까지 한 문장으로 실행 |
| `ERROR 1064 (42000): … near 'split_customers AS ( …' at line 19` | 앞 단계를 닫는 `)` 뒤에 쉼표가 없음 | `),`로 단계를 잇는다. 마지막 단계 뒤에는 쉼표 없이 SELECT |
| `ERROR 3065 (HY000): Expression #1 of ORDER BY clause is not in SELECT list, references column 'order_sheet.order_date' which is not in SELECT list; this is incompatible with DISTINCT` | DISTINCT 뒤에는 고른 열로만 정렬할 수 있다 | 정렬 열을 SELECT에 넣거나 고른 열로 정렬 |
