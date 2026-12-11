-- 17장 AI 개선안 원문(글자 그대로, 고치지 않음)
-- Google Gemini gemini-3.8-flash, 받은 날 2026-12-11 (UTC 04:39)
-- 요청서: prompts/doyun-slow-prompt.txt, 응답 전문: ai_response.md
-- 확인(같은 답인가, 정말 덜 읽나)은 ai_review.sql에서 한다.

USE game;

-- 고친 쿼리
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';

-- 제안한 인덱스
CREATE INDEX idx_events_perf ON events (event_type, event_at, amount);
