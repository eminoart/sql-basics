SET NAMES utf8mb4;
-- 함정 보기(문제 14-16 제출 1): 접속 행마다 순번을 매기면
-- 같은 날 두 번째 접속에서 순번만 늘어납니다. 그러면 떨어진 날끼리
-- streak_key가 같아져 한 묶음이 됩니다. 첫 묶음이 11월 1~28일에
-- 걸친 접속 16행이라, 제출 1은 449번을 16일 연속으로 셉니다.
USE game;

-- 예측: ?행 / 실제: 6행
WITH grouped AS (
    SELECT DATE(login_at) AS login_date,
           DATE_SUB(DATE(login_at), INTERVAL ROW_NUMBER() OVER (
               ORDER BY login_at) DAY) AS streak_key
    FROM logins
    WHERE player_id = 449
      AND login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
)
SELECT streak_key,
       MIN(login_date) AS first_day,
       MAX(login_date) AS last_day,
       COUNT(*) AS login_rows
FROM grouped
GROUP BY streak_key
ORDER BY first_day;
