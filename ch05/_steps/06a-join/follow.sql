SET NAMES utf8mb4;
-- 따라 풀기 중간: 고객과 계좌만 잇고 행 수부터 셉니다.
USE bank;

-- 검산: 계좌 536행 → 잇기 뒤 536행
-- 예측: 536 / 실제: 1행 (536)
SELECT COUNT(*) AS row_count
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id;
