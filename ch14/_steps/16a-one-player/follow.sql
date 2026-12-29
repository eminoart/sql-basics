SET NAMES utf8mb4;
-- 연속 n일 출발(문제 14-16): 플레이어 한 명(449번)만 보며 쌓습니다.
-- 하루 한 행으로 줄인 날짜에 순번을 매기고, 날짜 - 순번을 봅니다.
-- 날짜가 하루씩 이어지는 동안 날짜 - 순번은 같은 값입니다.
USE game;

-- 예측: 22행 / 실제: 22행
WITH login_days AS (
    SELECT DISTINCT player_id, DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
)
SELECT login_date,
       ROW_NUMBER() OVER (ORDER BY login_date) AS day_no,
       DATE_SUB(login_date, INTERVAL ROW_NUMBER() OVER (
           ORDER BY login_date) DAY) AS streak_key
FROM login_days
WHERE player_id = 449
ORDER BY login_date;
