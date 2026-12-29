SET NAMES utf8mb4;
-- 16장 지안(금융) 요청서에 Gemini가 준 쿼리입니다.
-- 요청: prompts/jian-prompt.txt
-- 응답 원문: ai_response.md (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/jian.tsv와 대 봅니다.
USE bank;

-- 채점: 통과
-- 예측: 15행 / 실제: 15행
WITH RECURSIVE months AS (
    -- 2026년 7월부터 11월까지의 월 목록 및 해당 월의 기준 일자 생성
    SELECT 
        '2026-07' AS ym,
        LAST_DAY('2026-07-01') AS month_end,
        TIMESTAMP('2026-07-01 00:00:00') AS start_dt,
        TIMESTAMP('2026-08-01 00:00:00') AS next_start_dt
    UNION ALL
    SELECT 
        DATE_FORMAT(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH), '%Y-%m'),
        LAST_DAY(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH)),
        TIMESTAMP(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH)),
        TIMESTAMP(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 2 MONTH))
    FROM months
    WHERE ym < '2026-11'
),
products AS (
    -- 3가지 상품 종류 고정
    SELECT '입출금' AS product_type
    UNION ALL
    SELECT '적금'
    UNION ALL
    SELECT '예금'
),
base AS (
    -- 상품과 월의 모든 조합 (총 15개 행)
    SELECT 
        p.product_type,
        m.ym,
        m.month_end,
        m.start_dt,
        m.next_start_dt
    FROM products p
    CROSS JOIN months m
),
monthly_open_accounts AS (
    -- 월말 기준 활성 계좌 수 집계
    SELECT 
        b.product_type,
        b.ym,
        COUNT(a.account_id) AS open_accounts
    FROM base b
    LEFT JOIN accounts a 
        ON b.product_type = a.product_type
       AND a.opened_date <= b.month_end
       AND (a.closed_date IS NULL OR a.closed_date > b.month_end)
    GROUP BY b.product_type, b.ym
),
monthly_net_amounts AS (
    -- 상품별/월별 순입금(들어온 돈 - 나간 돈) 집계
    SELECT 
        a.product_type,
        DATE_FORMAT(t.txn_at, '%Y-%m') AS ym,
        SUM(CASE 
            WHEN t.txn_type IN ('입금', '이체입금') THEN t.amount
            WHEN t.txn_type IN ('출금', '이체출금') THEN -t.amount
            ELSE 0 
        END) AS net_amount
    FROM transactions t
    JOIN accounts a 
        ON t.account_id = a.account_id
    WHERE t.txn_at >= '2026-07-01 00:00:00'
      AND t.txn_at < '2026-12-01 00:00:00'
    GROUP BY a.product_type, DATE_FORMAT(t.txn_at, '%Y-%m')
)
SELECT 
    b.product_type,
    b.ym,
    COALESCE(oa.open_accounts, 0) AS open_accounts,
    COALESCE(na.net_amount, 0) AS net_amount,
    SUM(COALESCE(na.net_amount, 0)) OVER (
        PARTITION BY b.product_type 
        ORDER BY b.ym
    ) AS cumulative_net
FROM base b
JOIN monthly_open_accounts oa 
    ON b.product_type = oa.product_type 
   AND b.ym = oa.ym
LEFT JOIN monthly_net_amounts na 
    ON b.product_type = na.product_type 
   AND b.ym = na.ym
ORDER BY 
    b.product_type ASC, 
    b.ym ASC;
