SET NAMES utf8mb4;
-- 6단계: 상품·달별 순입금만 먼저(거래가 있는 상품·달만 나옵니다)
USE bank;

-- 예측: 15행 / 실제: 14행
SELECT a.product_type,
       DATE_FORMAT(t.txn_at, '%Y-%m') AS ym,
       COUNT(*) AS txn_count,
       SUM(CASE WHEN t.txn_type IN ('입금', '이체입금')
                THEN t.amount
                ELSE -t.amount END) AS net_amount
FROM transactions AS t
JOIN accounts AS a ON a.account_id = t.account_id
WHERE t.txn_at >= '2026-07-01'
  AND t.txn_at < '2026-12-01'
GROUP BY a.product_type, ym
ORDER BY a.product_type, ym;
