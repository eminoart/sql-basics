SET NAMES utf8mb4;
-- 6단계 중간: 시(HOUR)로 시간대 라벨을 붙입니다.
-- 새벽 0~6시 전, 낮 6~18시 전, 저녁 18~22시 전, 밤 22시부터
USE game;

-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE(login_at) AS login_day,
       CASE
         WHEN HOUR(login_at) < 6 THEN '새벽'
         WHEN HOUR(login_at) < 18 THEN '낮'
         WHEN HOUR(login_at) < 22 THEN '저녁'
         ELSE '밤'
       END AS time_band
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY login_at DESC
LIMIT 5;
