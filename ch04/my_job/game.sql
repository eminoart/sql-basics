SET NAMES utf8mb4;
-- 4장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 11월 접속 건수와 접속한 플레이어 수
-- 3장에서 고친 범위: 12월 1일 0시 '미만'까지
-- 예측: 1행 / 실제: 1행 (4204, 536)
SELECT COUNT(*) AS login_count,
       COUNT(DISTINCT player_id) AS player_count
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01';

-- 3장 처음 시도(BETWEEN 날짜)로 세면 30일 0시 뒤가 빠집니다.
-- 예측: 4204보다 적음 / 실제: 1행 (4045, 534)
SELECT COUNT(*) AS login_count,
       COUNT(DISTINCT player_id) AS player_count
FROM logins
WHERE login_at BETWEEN '2026-11-01' AND '2026-11-30';

-- 일별 접속 수. 검산: login_count 30일 합 = 4204
-- player_count는 더해도 536이 안 됩니다(여러 날 온 사람이 겹칩니다).
-- 예측: 30행 / 실제: 30행
SELECT DATE(login_at) AS login_date,
       COUNT(*) AS login_count,
       COUNT(DISTINCT player_id) AS player_count
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
GROUP BY DATE(login_at)
ORDER BY login_date;

-- 문제 2. 아이템별 결제 완료 매출. 검산: total_sales 합 = 4963600
-- 예측: 30행(아이템 30가지) / 실제: 30행
SELECT item_id,
       COUNT(*) AS purchase_count,
       SUM(amount) AS total_sales
FROM purchases
WHERE status = '완료'
GROUP BY item_id
ORDER BY total_sales DESC;

-- 검산: 결제 완료 전체
-- 예측: 1행 / 실제: 1행 (920, 4963600, 211)
SELECT COUNT(*) AS purchase_count,
       SUM(amount) AS total_sales,
       COUNT(DISTINCT player_id) AS player_count
FROM purchases
WHERE status = '완료';

-- 환불까지 넣으면 결제한 사람이 둘 늘어납니다(환불만 한 사람).
-- 예측: 211 / 실제: 1행 (948, 213)
SELECT COUNT(*) AS purchase_count,
       COUNT(DISTINCT player_id) AS player_count
FROM purchases;
