# 1장. 테이블과 첫 쿼리: 한 행은 무엇인가

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `my_job/` — '내 직무로 바꿔 보기' 풀이
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch01.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `dialects.sql` — 「한 쿼리, 두 방언」 MySQL·Oracle 비교

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1046 (3D000): No database selected` | `USE shop;` 줄을 빼고 쿼리만 실행 | 파일 첫머리 `USE shop;`까지 실행(또는 Workbench에서 `shop`을 기본 스키마로) |
| `ERROR 1146 (42S02): Table 'shop.order_item' doesn't exist` | 테이블 이름 오타(끝 `s` 빠짐) | 왼쪽 스키마 트리의 테이블 이름과 맞춘다 |
| `ERROR 1054 (42S22): Unknown column 'qty' in 'field list'` | 없는 열 이름(`quantity`를 줄여 씀) | `SELECT * … LIMIT 5`로 열 이름을 먼저 본다 |
