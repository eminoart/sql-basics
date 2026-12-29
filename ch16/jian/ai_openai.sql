SET NAMES utf8mb4;
-- 16장 지안(금융) 요청서에 OpenAI가 준 쿼리입니다.
-- 요청: prompts/jian-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/jian.tsv와 대 봅니다.
USE bank;

-- 채점: 통과
-- 예측: 15행 / 실제: 15행
WITH RECURSIVE months (month_start) AS (
    SELECT DATE '2026-07-01'
    UNION ALL
    SELECT month_start + INTERVAL 1 MONTH
    FROM months
    WHERE month_start < DATE '2026-11-01'
),
products (product_type) AS (
    SELECT '입출금'
    UNION ALL SELECT '적금'
    UNION ALL SELECT '예금'
),
product_months AS (
    SELECT p.product_type, m.month_start, LAST_DAY(m.month_start) AS month_end
    FROM products AS p
    CROSS JOIN months AS m
),
monthly_accounts AS (
    SELECT
        pm.product_type,
        pm.month_start,
        COUNT(a.account_id) AS open_accounts
    FROM product_months AS pm
    LEFT JOIN accounts AS a
        ON a.product_type = pm.product_type
       AND a.opened_date <= pm.month_end
       AND (a.closed_date IS NULL OR a.closed_date > pm.month_end)
    GROUP BY pm.product_type, pm.month_start
),
monthly_transactions AS (
    SELECT
        a.product_type,
        m.month_start,
        SUM(
            CASE
                WHEN t.txn_type IN ('입금', '이체입금')
                    THEN CAST(t.amount AS DECIMAL(65, 0))
                WHEN t.txn_type IN ('출금', '이체출금')
                    THEN -CAST(t.amount AS DECIMAL(65, 0))
                ELSE 0
            END
        ) AS net_amount
    FROM months AS m
    JOIN transactions AS t
        ON t.txn_at >= m.month_start
       AND t.txn_at <  m.month_start + INTERVAL 1 MONTH
    JOIN accounts AS a
        ON a.account_id = t.account_id
    GROUP BY a.product_type, m.month_start
)
SELECT
    ma.product_type,
    DATE_FORMAT(ma.month_start, '%Y-%m') AS ym,
    ma.open_accounts,
    COALESCE(mt.net_amount, 0) AS net_amount,
    SUM(COALESCE(mt.net_amount, 0)) OVER (
        PARTITION BY ma.product_type
        ORDER BY ma.month_start
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net
FROM monthly_accounts AS ma
LEFT JOIN monthly_transactions AS mt
    ON mt.product_type = ma.product_type
   AND mt.month_start = ma.month_start
ORDER BY ma.product_type, ma.month_start;
