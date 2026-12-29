# 15장. AI에게 SQL 맡기기: 요청서를 쓰고 다섯 가지로 검증하기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `ai_gemini.sql`
- `ai_gemini_v2.sql`
- `ai_openai.sql`
- `ai_openai_v2.sql`
- `ai_response.md` — 책에 실린 AI 답 원문
- `fixed.sql`
- `mini.sql`
- `prompt_template.md`
- `verify.sql`
- `verify_log.md`
- `verify_v2.sql`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어봅니다.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1222 (21000) at line 1: The used SELECT statements have a different number of columns` | `UNION ALL`로 잇는 `SELECT`마다 열 수가 같아야 합니다(6장) | 줄마다 값이 네 개인지 세어 봅니다 |
| `ERROR 1054 (42S22) at line 1: Unknown column 'total_amount' in 'field list'` | WITH 표에 없는 열을 AI 쿼리가 부릅니다 | AI 쿼리에 나오는 열을 모두 첫 줄 `AS`로 만듭니다 |
| 오류 없이 `34546000`(작은 표 정답 75,000 자리에) | WITH가 빠져 진짜 `orders` 테이블을 읽습니다 | 커서를 문장 안에 두고 `WITH`부터 `;`까지 한 번에 실행 |
