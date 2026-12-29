-- 14장 AI 검수: 두 AI가 짠 쿼리를 글자 그대로 옮기고, 기준 풀이·줄이지 않은 풀이를 붙였습니다(ai_response.md).
USE game;

-- ■ OpenAI — 실제: 111행
WITH daily_logins AS (
    SELECT DISTINCT
        player_id,
        DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at <  '2026-12-01'
),
numbered_days AS (
    SELECT
        player_id,
        login_date,
        ROW_NUMBER() OVER (
            PARTITION BY player_id
            ORDER BY login_date
        ) AS rn
    FROM daily_logins
),
qualifying_players AS (
    SELECT DISTINCT player_id
    FROM numbered_days
    GROUP BY player_id, DATE_SUB(login_date, INTERVAL rn DAY)
    HAVING COUNT(*) >= 3
)
SELECT p.player_id, p.nickname
FROM players AS p
JOIN qualifying_players AS q ON q.player_id = p.player_id
ORDER BY p.player_id;

-- ■ Gemini — 실제: 111행
WITH daily_logins AS (
    -- 1. 2026년 11월에 로그인한 플레이어별 고유 접속 날짜 추출 (하루 중복 로그인 제거)
    SELECT DISTINCT
        player_id,
        DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01 00:00:00'
      AND login_at <  '2026-12-01 00:00:00'
),
consecutive_check AS (
    -- 2. LEAD 함수를 이용해 정렬 기준 2행 뒤의 날짜(date_plus_2)를 가져옴
    SELECT
        player_id,
        login_date,
        LEAD(login_date, 2) OVER (
            PARTITION BY player_id 
            ORDER BY login_date
        ) AS date_plus_2
    FROM daily_logins
),
target_players AS (
    -- 3. 현재 날짜에 2일을 더한 날짜가 date_plus_2와 같다면 3일 연속 접속임
    SELECT DISTINCT
        player_id
    FROM consecutive_check
    WHERE date_plus_2 = DATE_ADD(login_date, INTERVAL 2 DAY)
)
-- 4. 플레이어 테이블과 조인하여 최종 정보 조회
SELECT 
    p.player_id,
    p.nickname,
    p.platform,
    p.level,
    p.joined_at
FROM players p
JOIN target_players tp ON p.player_id = tp.player_id
ORDER BY p.player_id;

-- ■ 기준: 날짜별로 줄인 뒤 날짜 − 순번 — 대상 플레이어 수
-- 실제: 1행(111)
WITH d AS (SELECT DISTINCT player_id, DATE(login_at) AS dt FROM logins WHERE login_at >= '2026-11-01' AND login_at < '2026-12-01'),
n AS (SELECT player_id, dt, DATE_SUB(dt, INTERVAL ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY dt) DAY) AS g FROM d)
SELECT COUNT(DISTINCT player_id) AS players FROM (SELECT player_id FROM n GROUP BY player_id, g HAVING COUNT(*) >= 3) t;

-- ■ 줄이지 않으면 — 실제: 1행(144)
WITH d AS (SELECT player_id, DATE(login_at) AS dt FROM logins WHERE login_at >= '2026-11-01' AND login_at < '2026-12-01'),
n AS (SELECT player_id, DATE_SUB(dt, INTERVAL ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY dt) DAY) AS g FROM d)
SELECT COUNT(DISTINCT player_id) FROM (SELECT player_id FROM n GROUP BY player_id, g HAVING COUNT(*) >= 3) t;
