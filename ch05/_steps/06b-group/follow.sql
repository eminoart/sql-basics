SET NAMES utf8mb4;
-- 따라 풀기 중간: 고객별로 묶어 계좌 수를 셉니다.
USE bank;

-- 검산: account_count 합 = 536, 행 수 = 300 - 14
-- 예측: 286행 / 실제: 286행
SELECT c.customer_id,
       c.name,
       COUNT(*) AS account_count
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY c.customer_id;
