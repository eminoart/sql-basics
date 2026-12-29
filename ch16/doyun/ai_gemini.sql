SET NAMES utf8mb4;
-- 16장 도윤(게임) 요청서에 Gemini가 준 쿼리입니다.
-- 요청: prompts/doyun-prompt.txt
-- 응답 원문: ai_response.md (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/doyun.tsv와 대 봅니다.
USE game;

-- 채점: 통과
-- 예측: 6행 / 실제: 6행
SELECT
    DATE_FORMAT(p.joined_at, '%Y-%m') AS join_month,
    p.platform,
    COUNT(*) AS new_players,
    COUNT(CASE WHEN r.player_id IS NOT NULL THEN 1 END) AS returned_players,
    ROUND(
        COUNT(CASE WHEN r.player_id IS NOT NULL THEN 1 END) / COUNT(*) * 100.0,
        1
    ) AS return_rate
FROM players p
LEFT JOIN (
    -- 1일째 0시 ~ 8일째 0시 미만 사이에 접속 이력이 있는 플레이어 목록
    SELECT DISTINCT p_sub.player_id
    FROM players p_sub
    JOIN logins l
      ON l.player_id = p_sub.player_id
     AND l.login_at >= DATE(p_sub.joined_at) + INTERVAL 1 DAY
     AND l.login_at <  DATE(p_sub.joined_at) + INTERVAL 8 DAY
    WHERE p_sub.joined_at >= '2026-10-01 00:00:00'
      AND p_sub.joined_at <  '2026-11-24 00:00:00'
) r ON p.player_id = r.player_id
WHERE p.joined_at >= '2026-10-01 00:00:00'
  AND p.joined_at <  '2026-11-24 00:00:00'
GROUP BY
    DATE_FORMAT(p.joined_at, '%Y-%m'),
    p.platform
ORDER BY
    join_month ASC,
    platform ASC;
