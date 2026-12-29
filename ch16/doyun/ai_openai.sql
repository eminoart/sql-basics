SET NAMES utf8mb4;
-- 16장 도윤(게임) 요청서에 OpenAI가 준 쿼리입니다.
-- 요청: prompts/doyun-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/doyun.tsv와 대 봅니다.
USE game;

-- 채점: 통과
-- 예측: 6행 / 실제: 6행
WITH cohort AS (
    SELECT
        player_id,
        DATE_FORMAT(joined_at, '%Y-%m') AS join_month,
        platform,
        DATE(joined_at) AS join_date
    FROM players
    WHERE joined_at >= '2026-10-01 00:00:00'
      AND joined_at <  '2026-11-24 00:00:00'
),
player_returns AS (
    SELECT
        c.join_month,
        c.platform,
        EXISTS (
            SELECT 1
            FROM logins AS l
            WHERE l.player_id = c.player_id
              AND l.login_at >= c.join_date + INTERVAL 1 DAY
              AND l.login_at <  c.join_date + INTERVAL 8 DAY
        ) AS did_return
    FROM cohort AS c
)
SELECT
    join_month,
    platform,
    COUNT(*) AS new_players,
    SUM(did_return) AS returned_players,
    ROUND(100.0 * SUM(did_return) / COUNT(*), 1) AS return_rate
FROM player_returns
GROUP BY join_month, platform
ORDER BY join_month ASC, platform ASC;
