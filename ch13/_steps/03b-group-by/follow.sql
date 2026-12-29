SET NAMES utf8mb4;
-- 한 절씩 쌓기 중간(문제 13-1): GROUP BY로 플레이어마다 한 행.
-- 마지막 접속 시각은 아직 시각 그대로, 정렬도 아직 없습니다.
USE game;

-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       MAX(l.login_at) AS last_login_at
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname;
