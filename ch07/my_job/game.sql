SET NAMES utf8mb4;
-- 7장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 11월 일별 접속 건수와 그날까지의 누적
-- 날마다 먼저 센 뒤(GROUP BY) 누적합니다. 검산: 마지막 누적 = 4204(3장)
-- 예측: 30행 / 실제: 30행
WITH daily AS (
    SELECT DATE(login_at) AS login_date,
           COUNT(*) AS login_count
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
    GROUP BY DATE(login_at)
)
SELECT login_date,
       login_count,
       SUM(login_count) OVER (ORDER BY login_date) AS running_count
FROM daily
ORDER BY login_date;

-- 문제 2. 플랫폼별 결제 완료 금액과 순위
-- 검산: 세 플랫폼 합 = 결제 완료 매출 4963600(4장)
-- 예측: 3행 / 실제: 3행
WITH platform_sales AS (
    SELECT p.platform,
           SUM(pu.amount) AS total_sales
    FROM purchases pu
    INNER JOIN players p ON p.player_id = pu.player_id
    WHERE pu.status = '완료'
    GROUP BY p.platform
)
SELECT platform,
       total_sales,
       RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM platform_sales
ORDER BY sales_rank;
