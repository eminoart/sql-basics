SET NAMES utf8mb4;
-- 지안(금융) 최종 쿼리: 상품별 월별 순입금과 누적 순입금
-- 과제 문장·출력 명세는 jian/README.md
USE bank;

-- 예측: 15행 / 실제: 15행
WITH months AS (
  SELECT '2026-07' AS ym, '2026-07-31' AS month_end
  UNION ALL SELECT '2026-08', '2026-08-31'
  UNION ALL SELECT '2026-09', '2026-09-30'
  UNION ALL SELECT '2026-10', '2026-10-31'
  UNION ALL SELECT '2026-11', '2026-11-30'
),
open_accounts AS (
  -- 그달 말일에 열려 있던 계좌(해지일이 말일 뒤이거나 없음)
  SELECT a.product_type, m.ym, COUNT(*) AS open_accounts
  FROM accounts AS a
  JOIN months AS m
    ON a.opened_date <= m.month_end
   AND (a.closed_date IS NULL OR a.closed_date > m.month_end)
  GROUP BY a.product_type, m.ym
),
monthly_net AS (
  SELECT a.product_type,
         DATE_FORMAT(t.txn_at, '%Y-%m') AS ym,
         SUM(CASE WHEN t.txn_type IN ('입금', '이체입금')
                  THEN t.amount
                  ELSE -t.amount END) AS net_amount
  FROM transactions AS t
  JOIN accounts AS a ON a.account_id = t.account_id
  WHERE t.txn_at >= '2026-07-01'
    AND t.txn_at < '2026-12-01'
  GROUP BY a.product_type, ym
)
SELECT o.product_type,
       o.ym,
       o.open_accounts,
       COALESCE(n.net_amount, 0) AS net_amount,
       SUM(COALESCE(n.net_amount, 0)) OVER (
         PARTITION BY o.product_type ORDER BY o.ym
       ) AS cumulative_net
FROM open_accounts AS o
LEFT JOIN monthly_net AS n
  ON n.product_type = o.product_type
 AND n.ym = o.ym
ORDER BY o.product_type, o.ym;
