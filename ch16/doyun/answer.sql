SET NAMES utf8mb4;
-- 도윤(게임) 최종 쿼리: 신규 플레이어의 7일 재접속률
-- 과제 문장·출력 명세는 doyun/README.md
USE game;

-- 예측: 6행 / 실제: 6행
WITH new_players AS (
  -- 11월 24일부터 가입한 사람은 7일째가 데이터 끝(11월 30일) 뒤라 뺌
  SELECT player_id, platform, DATE(joined_at) AS join_day
  FROM players
  WHERE joined_at >= '2026-10-01'
    AND joined_at < '2026-11-24'
),
returned AS (
  -- 가입 다음 날 0시부터 7일째 24시 전까지 접속을 시작한 사람
  SELECT DISTINCT n.player_id
  FROM new_players AS n
  JOIN logins AS l ON l.player_id = n.player_id
  WHERE l.login_at >= DATE_ADD(n.join_day, INTERVAL 1 DAY)
    AND l.login_at < DATE_ADD(n.join_day, INTERVAL 8 DAY)
)
SELECT DATE_FORMAT(n.join_day, '%Y-%m') AS join_month,
       n.platform,
       COUNT(*) AS new_players,
       COUNT(r.player_id) AS returned_players,
       ROUND(100 * COUNT(r.player_id) / COUNT(*), 1) AS return_rate
FROM new_players AS n
LEFT JOIN returned AS r ON r.player_id = n.player_id
GROUP BY join_month, n.platform
ORDER BY join_month, n.platform;
