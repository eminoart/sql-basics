-- 17장 AI 개선안 원문(글자 그대로, 고치지 않음)
-- OpenAI gpt-6.2-sol, 받은 날 2026-12-11 (UTC 04:39)
-- 요청서: prompts/doyun-explain-prompt.txt, 응답 전문: ai_response.md
-- 확인(같은 답인가, 정말 덜 읽나)은 ai_review.sql에서 한다.

USE game;

-- 고친 쿼리
SELECT p.player_id, e.event_at, e.event_type
FROM players AS p
JOIN LATERAL (
    SELECT x.event_at
    FROM events AS x
    WHERE x.player_id = p.player_id
    ORDER BY x.event_at DESC
    LIMIT 1
) AS latest ON TRUE
JOIN events AS e
    ON e.player_id = p.player_id
   AND e.event_at = latest.event_at
WHERE p.level >= 22
ORDER BY p.player_id;
