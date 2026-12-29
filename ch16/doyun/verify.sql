SET NAMES utf8mb4;
-- 도윤(게임) 검증 다섯 가지: answer.sql 결과를 무엇에 대 봤나
USE game;

-- ① 행 수: 가입 월 2(10·11월) × 플랫폼 3 = 6행
-- 예측: 3행 / 실제: 3행
SELECT platform, COUNT(*) AS players
FROM players
GROUP BY platform
ORDER BY platform;

-- ② 기준 숫자: 6행의 new_players 합 = 대상 기간 가입자 수
--    (140 + 80 + 16 + 107 + 64 + 19)
-- 예측: 1행 (426) / 실제: 1행 (426)
SELECT COUNT(*) AS new_players
FROM players
WHERE joined_at >= '2026-10-01'
  AND joined_at < '2026-11-24';

-- ② 기준 숫자: 재접속한 사람을 다른 길(EXISTS·DATEDIFF)로 세기
--    (76 + 40 + 9 + 56 + 30 + 10)
-- 예측: 1행 (221) / 실제: 1행 (221)
SELECT COUNT(*) AS returned_players
FROM players AS p
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND EXISTS (
    SELECT 1
    FROM logins AS l
    WHERE l.player_id = p.player_id
      AND DATEDIFF(l.login_at, p.joined_at) BETWEEN 1 AND 7
  );

-- ③ 경계값: 7일째 날에만 다시 온 사람. '<= 7일째 0시'면 빠집니다
-- 예측: 1행 (12) / 실제: 1행 (12)
SELECT COUNT(DISTINCT p.player_id) AS only_day7
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND DATEDIFF(l.login_at, p.joined_at) = 7
  AND NOT EXISTS (
    SELECT 1
    FROM logins AS k
    WHERE k.player_id = p.player_id
      AND DATEDIFF(k.login_at, p.joined_at) BETWEEN 1 AND 6
  );

-- ③ 경계값: 가입 시각부터 24시간 × 7로 재면 가입 당일 접속까지 들어갑니다
-- 예측: 1행 (421) / 실제: 1행 (421)
SELECT COUNT(DISTINCT p.player_id) AS returned_24h_window
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND l.login_at > p.joined_at
  AND l.login_at <= p.joined_at + INTERVAL 7 DAY;

-- ③ 경계값: 7일째가 데이터 끝(11월 30일)을 넘는 11월 24일 이후 가입자
-- 예측: 1행 (54) / 실제: 1행 (54)
SELECT COUNT(*) AS too_late
FROM players
WHERE joined_at >= '2026-11-24';

-- ③ 경계값: 가입 당일 밤에 시작해 자정을 넘긴 접속(3장). 시작 시각
--    기준이라 0일째 접속이지 재접속이 아닙니다
-- 예측: 1행 (11) / 실제: 1행 (11)
SELECT COUNT(*) AS cross_midnight
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND DATE(l.login_at) = DATE(p.joined_at)
  AND DATE(l.logout_at) = DATE_ADD(DATE(p.joined_at), INTERVAL 1 DAY);

-- ④ NULL: 재접속 기간의 접속 가운데 logout_at이 NULL(비정상 종료)
--    인 줄. logout_at으로 거르면 1명이 빠집니다(221 → 220)
-- 예측: 1행 (14, 221, 220) / 실제: 1행 (14, 221, 220)
SELECT SUM(l.logout_at IS NULL) AS null_logout_rows,
       COUNT(DISTINCT p.player_id) AS returned_players,
       COUNT(DISTINCT CASE WHEN l.logout_at IS NOT NULL
                           THEN p.player_id END) AS with_logout
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND l.login_at >= DATE_ADD(DATE(p.joined_at), INTERVAL 1 DAY)
  AND l.login_at < DATE_ADD(DATE(p.joined_at), INTERVAL 8 DAY);

-- ⑤ 중복: 하루 여러 번 접속. 접속 줄을 세면 사람 수의 세 배가 넘습니다
-- 예측: 1행 (804, 221) / 실제: 1행 (804, 221)
SELECT COUNT(*) AS login_rows,
       COUNT(DISTINCT p.player_id) AS players
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.joined_at >= '2026-10-01'
  AND p.joined_at < '2026-11-24'
  AND l.login_at >= DATE_ADD(DATE(p.joined_at), INTERVAL 1 DAY)
  AND l.login_at < DATE_ADD(DATE(p.joined_at), INTERVAL 8 DAY);
