SET NAMES utf8mb4;
-- 6장 내 직무로 풀기: 금융(다온은행). 5장 지안의 질문
USE bank;

-- 문제 1. 고객별 잔액 합계와 거래 건수를 한 줄에
-- 안쪽만: 계좌별 거래 건수. 거래가 없는 계좌 107개는 없습니다.
-- 예측: 536행 / 실제: 429행
SELECT account_id,
       COUNT(*) AS txn_count
FROM transactions
GROUP BY account_id;

-- 거래 건수를 계좌 단위로 먼저 세고 계좌에 이어요(조인 전에 집계).
-- 예측: 286행 / 실제: 286행
WITH txn_counts AS (
    SELECT account_id,
           COUNT(*) AS txn_count
    FROM transactions
    GROUP BY account_id
)
SELECT c.customer_id,
       c.name,
       SUM(a.balance) AS total_balance,
       SUM(IFNULL(tc.txn_count, 0)) AS txn_count
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
LEFT JOIN txn_counts tc ON tc.account_id = a.account_id
GROUP BY c.customer_id, c.name
ORDER BY total_balance DESC;

-- 검산: 고객 286명, 잔액 합 2604294400(5장 13636208500이 아님),
-- 거래 건수 합 5068(거래 표 전체 행 수)
-- 예측: 1행 / 실제: 1행 (286, 2604294400, 5068)
WITH txn_counts AS (
    SELECT account_id,
           COUNT(*) AS txn_count
    FROM transactions
    GROUP BY account_id
),
customer_sums AS (
    SELECT c.customer_id,
           SUM(a.balance) AS total_balance,
           SUM(IFNULL(tc.txn_count, 0)) AS txn_count
    FROM customers c
    INNER JOIN accounts a ON a.customer_id = c.customer_id
    LEFT JOIN txn_counts tc ON tc.account_id = a.account_id
    GROUP BY c.customer_id
)
SELECT COUNT(*) AS customer_count,
       SUM(total_balance) AS total_balance,
       SUM(txn_count) AS txn_count
FROM customer_sums;

-- 문제 2. 거래가 한 번도 없는 계좌
-- 예측: 1행 / 실제: 1행 (107)
SELECT COUNT(*) AS account_count
FROM accounts a
WHERE NOT EXISTS (
    SELECT 1
    FROM transactions t
    WHERE t.account_id = a.account_id
);
