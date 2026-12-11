SET NAMES utf8mb4;
-- 6장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 10월과 11월에 모두 접속한 플레이어
-- 10월 접속 356명, 11월 접속 536명(4장)
-- 예측: 300명쯤 / 실제: 292행
SELECT player_id
FROM logins
WHERE login_at >= '2026-10-01'
  AND login_at < '2026-11-01'
INTERSECT
SELECT player_id
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY player_id;

-- 같은 질문을 EXISTS로(INTERSECT가 없는 옛 버전·채점 환경용)
-- 예측: 292 / 실제: 1행 (292)
SELECT COUNT(*) AS player_count
FROM players p
WHERE EXISTS (
    SELECT 1
    FROM logins l
    WHERE l.player_id = p.player_id
      AND l.login_at >= '2026-10-01'
      AND l.login_at < '2026-11-01'
)
  AND EXISTS (
      SELECT 1
      FROM logins l
      WHERE l.player_id = p.player_id
        AND l.login_at >= '2026-11-01'
        AND l.login_at < '2026-12-01'
  );

-- 문제 2. 결제 완료 금액이 플레이어 평균보다 많은 플레이어
-- 안쪽만: 플레이어별 결제 완료 금액(결제 완료한 211명)
-- 예측: 211행 / 실제: 211행
SELECT player_id,
       SUM(amount) AS total_amount
FROM purchases
WHERE status = '완료'
GROUP BY player_id;

-- 플레이어 평균은 211명의 합계를 다시 평균 낸 값이에요.
-- 예측: 100명쯤 / 실제: 62행
WITH player_totals AS (
    SELECT player_id,
           SUM(amount) AS total_amount
    FROM purchases
    WHERE status = '완료'
    GROUP BY player_id
)
SELECT player_id,
       total_amount
FROM player_totals
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM player_totals
)
ORDER BY total_amount DESC;

-- 검산: 플레이어 평균 금액과 결제 완료 매출 합(4장 4963600)
-- 예측: 1행 / 실제: 1행 (211, 23524.1706, 4963600)
WITH player_totals AS (
    SELECT player_id,
           SUM(amount) AS total_amount
    FROM purchases
    WHERE status = '완료'
    GROUP BY player_id
)
SELECT COUNT(*) AS player_count,
       AVG(total_amount) AS avg_amount,
       SUM(total_amount) AS total_amount
FROM player_totals;
