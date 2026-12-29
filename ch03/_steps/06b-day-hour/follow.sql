SET NAMES utf8mb4;
-- 6단계 중간: 접속 시각에서 날짜와 시를 꺼냅니다.
USE game;

-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE(login_at) AS login_day,
       HOUR(login_at) AS login_hour
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY login_at DESC
LIMIT 5;
