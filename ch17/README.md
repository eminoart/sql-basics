# 17장. AI와 튜닝: 실행 계획을 읽고 인덱스로 느린 쿼리 고치기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `ai_gemini_explain.sql`
- `ai_gemini_slow.sql`
- `ai_openai_explain.sql`
- `ai_openai_slow.sql`
- `ai_response.md` — 책에 실린 AI 답 원문
- `ai_review.sql` — AI 쿼리 검증 실행 파일
- `ch17.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `cleanup.sql`
- `make_events.sql`
- `tuning_log.md`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1061 (42000): Duplicate key name 'idx_events_at'` | 앞에서 만든 인덱스가 아직 있다 | `cleanup.sql`을 먼저 실행하고 다시 |
| `ERROR 1091 (42000): Can't DROP 'idx_events_at'; check that column/key exists` | 이미 지웠다 | 무시해도 된다. 남은 인덱스는 끝 SELECT로 확인 |
| `ERROR 1146 (42S02): Table 'game.events' doesn't exist` | 0장 데이터에 events는 없다 | `make_events.sql` 먼저 |
