SET NAMES utf8mb4;
-- 한 절씩 쌓기 출발(문제 13-1): FROM·JOIN·WHERE까지만.
-- 아직 접속 한 번이 한 행입니다. 행 수와 플레이어 수만 봅니다.
USE game;

-- 예측: 1행 / 실제: 1행 (923, 15)
SELECT COUNT(*) AS login_rows,
       COUNT(DISTINCT p.player_id) AS player_count
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20;
