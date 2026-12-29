SET NAMES utf8mb4;
-- 6단계 중간: 11월 범위를 이상~미만으로 적고, 끝 다섯 줄만 봅니다.
USE game;

-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY login_at DESC
LIMIT 5;
