SET NAMES utf8mb4;
-- 연속 n일 중간(문제 14-16): 같은 streak_key끼리 묶으면 이어진
-- 날 한 묶음이 한 행이에요. 449번은 11월 23~30일 8일이 가장 길어요.
USE game;

-- 예측: 6행 / 실제: 6행
WITH login_days AS (
    SELECT DISTINCT player_id, DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
),
grouped AS (
    SELECT player_id,
           login_date,
           DATE_SUB(login_date, INTERVAL ROW_NUMBER() OVER (
               PARTITION BY player_id ORDER BY login_date) DAY)
             AS streak_key
    FROM login_days
)
SELECT streak_key,
       MIN(login_date) AS first_day,
       MAX(login_date) AS last_day,
       COUNT(*) AS streak_days
FROM grouped
WHERE player_id = 449
GROUP BY streak_key
ORDER BY first_day;
