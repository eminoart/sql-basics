SET NAMES utf8mb4;
-- 5장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 아이템 이름별 결제 완료 매출
-- 예측: 30행 / 실제: 30행
SELECT i.item_name,
       COUNT(*) AS purchase_count,
       SUM(p.amount) AS total_sales
FROM purchases p
INNER JOIN items i ON i.item_id = p.item_id
WHERE p.status = '완료'
GROUP BY i.item_name
ORDER BY total_sales DESC, i.item_name;

-- 검산: 아이템을 붙여도 결제 완료 건수와 매출이 그대로입니다.
-- 예측: 1행 / 실제: 1행 (920, 4963600)
SELECT COUNT(*) AS purchase_count,
       SUM(p.amount) AS total_sales
FROM purchases p
INNER JOIN items i ON i.item_id = p.item_id
WHERE p.status = '완료';

-- 문제 2. 11월에 한 번도 접속하지 않은 플레이어 수
-- 11월 조건을 ON에 둡니다. 검산: 600 - 536 = 64
-- 예측: 1행 / 실제: 1행 (64)
SELECT COUNT(*) AS player_count
FROM players p
LEFT JOIN logins l ON l.player_id = p.player_id
  AND l.login_at >= '2026-11-01'
  AND l.login_at < '2026-12-01'
WHERE l.login_id IS NULL;

-- 함정: 11월 조건을 WHERE에 두면 짝 없는 행이 먼저 걸러집니다.
-- 예측: 64 / 실제: 1행 (0)
SELECT COUNT(*) AS player_count
FROM players p
LEFT JOIN logins l ON l.player_id = p.player_id
WHERE l.login_at >= '2026-11-01'
  AND l.login_at < '2026-12-01'
  AND l.login_id IS NULL;
