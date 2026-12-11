-- 17장 AI 개선안 원문(글자 그대로, 고치지 않음)
-- Google Gemini gemini-3.8-flash, 받은 날 2026-12-11 (UTC 04:39)
-- 요청서: prompts/doyun-explain-prompt.txt, 응답 전문: ai_response.md
-- 확인(같은 답인가, 정말 덜 읽나)은 ai_review.sql에서 한다.

USE game;

-- 고친 쿼리
WITH ranked_events AS (
    SELECT p.player_id, e.event_at, e.event_type,
           RANK() OVER (PARTITION BY p.player_id ORDER BY e.event_at DESC) AS rnk
    FROM players p
    JOIN events e ON e.player_id = p.player_id
    WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked_events
WHERE rnk = 1
ORDER BY player_id;
