SET NAMES utf8mb4;
-- 7장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. 10071번 계좌의 거래를 순서대로 누적해 잔액 열과 맞춰 보기
-- 입금·이체입금은 더하고 출금·이체출금은 뺍니다. 이 계좌는 첫 거래
-- 전 잔액이 0이라 누적이 balance_after와 같아야 합니다.
-- 예측: 40행 / 실제: 40행
SELECT txn_id,
       txn_type,
       amount,
       balance_after,
       SUM(CASE WHEN txn_type IN ('입금', '이체입금') THEN amount
                ELSE -amount END)
         OVER (ORDER BY txn_at, txn_id) AS running_balance
FROM transactions
WHERE account_id = 10071
ORDER BY txn_at, txn_id;

-- 검산: 누적과 balance_after가 다른 행 수
-- 예측: 0 / 실제: 1행 (40, 0)
WITH running AS (
    SELECT balance_after,
           SUM(CASE WHEN txn_type IN ('입금', '이체입금') THEN amount
                    ELSE -amount END)
             OVER (ORDER BY txn_at, txn_id) AS running_balance
    FROM transactions
    WHERE account_id = 10071
)
SELECT COUNT(*) AS txn_count,
       SUM(CASE WHEN running_balance <> balance_after
                THEN 1 ELSE 0 END) AS mismatch_count
FROM running;

-- 문제 2. 지점별 마감 잔액 합계와 순위
-- 검산: 8곳 합 = 마감 잔액 합계 2604294400(4장)
-- 예측: 8행 / 실제: 8행
WITH branch_balances AS (
    SELECT b.branch_name,
           SUM(a.balance) AS total_balance
    FROM accounts a
    INNER JOIN branches b ON b.branch_id = a.branch_id
    GROUP BY b.branch_name
)
SELECT branch_name,
       total_balance,
       RANK() OVER (ORDER BY total_balance DESC) AS balance_rank
FROM branch_balances
ORDER BY balance_rank;
