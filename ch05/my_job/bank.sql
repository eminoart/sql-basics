SET NAMES utf8mb4;
-- 5장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. 계좌가 없는 고객
-- 예측: 14행 / 실제: 14행
SELECT c.customer_id,
       c.name
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
WHERE a.account_id IS NULL
ORDER BY c.customer_id;

-- 문제 2. 지점별 계좌 수와 마감 잔액 합
-- 예측: 8행 / 실제: 8행
SELECT b.branch_id,
       b.branch_name,
       COUNT(*) AS account_count,
       SUM(a.balance) AS total_balance
FROM branches b
INNER JOIN accounts a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY b.branch_id;

-- 검산: 지점을 붙여도 계좌 수와 잔액 합이 그대로입니다.
-- 예측: 1행 / 실제: 1행 (536, 2604294400)
SELECT COUNT(*) AS account_count,
       SUM(a.balance) AS total_balance
FROM branches b
INNER JOIN accounts a ON a.branch_id = b.branch_id;
