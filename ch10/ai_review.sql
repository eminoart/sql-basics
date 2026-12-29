SET NAMES utf8mb4;
-- AI 검수: "MySQL 8.4에서 다온은행 지점별·월별 거래 금액의 소계와
-- 총계를 지점·월의 모든 조합으로 구해 줘."
-- 테이블: branches(branch_id, branch_name, region, opened_date),
-- accounts(account_id, customer_id, branch_id, product_type,
-- interest_rate, opened_date, closed_date, balance),
-- transactions(txn_id, account_id, txn_at, txn_type, amount,
-- balance_after, transfer_id, channel)
-- AI 쿼리는 받은 그대로입니다(Gemini 쪽은 줄 끝 공백만 지움, 원문은
-- ai_response.md). 기준 답: 지점 8 × 월 5 = 40 + 지점 소계 8
-- + 월 소계 5 + 총계 1 = 54행, 총계 1,443,459,000.
USE bank;

-- OpenAI gpt-6.2-sol 응답(2026-12-10, 원문 그대로)
-- CUBE 없이 UNION ALL 네 덩어리. 달력(months)을 만들어 지점과
-- CROSS JOIN, LEFT JOIN + COALESCE로 거래 없는 칸을 0으로 채웁니다.
-- 조회 기간(params)엔 예시로 2025년을 넣고, 두 날짜는 직접 정하라고
-- 했습니다(원문 끝). 그대로면 데이터(2026년 7~11월) 밖이라 모든 칸이 0.
-- 8 × 12 + 8 + 12 + 1 = 117행, 마지막 '전체 총계' 줄도 0.
-- 예측: 54행 / 실제: 117행
WITH RECURSIVE
params AS (
    -- 조회 기간: 시작월 포함, 종료월 미포함 (아래는 2025년 전체)
    SELECT CAST('2025-01-01' AS DATE) AS start_month,
           CAST('2026-01-01' AS DATE) AS end_month
),
months AS (
    SELECT start_month AS month_start
    FROM params
    WHERE start_month < end_month

    UNION ALL

    SELECT m.month_start + INTERVAL 1 MONTH
    FROM months AS m
    CROSS JOIN params AS p
    WHERE m.month_start + INTERVAL 1 MONTH < p.end_month
),
txn_by_branch_month AS (
    SELECT
        a.branch_id,
        CAST(DATE_FORMAT(t.txn_at, '%Y-%m-01') AS DATE) AS month_start,
        SUM(t.amount) AS total_amount
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    CROSS JOIN params AS p
    WHERE t.txn_at >= p.start_month
      AND t.txn_at <  p.end_month
    GROUP BY a.branch_id, month_start
),
branch_month AS (
    SELECT
        b.branch_id,
        m.month_start,
        COALESCE(t.total_amount, 0) AS total_amount
    FROM branches AS b
    CROSS JOIN months AS m
    LEFT JOIN txn_by_branch_month AS t
        ON  t.branch_id = b.branch_id
        AND t.month_start = m.month_start
),
report AS (
    SELECT 1 AS sort_order, '지점·월별' AS row_type,
           branch_id, month_start, total_amount
    FROM branch_month

    UNION ALL

    SELECT 2, '지점별 소계', branch_id, NULL, SUM(total_amount)
    FROM branch_month
    GROUP BY branch_id

    UNION ALL

    SELECT 3, '월별 소계', NULL, month_start, SUM(total_amount)
    FROM branch_month
    GROUP BY month_start

    UNION ALL

    SELECT 4, '전체 총계', NULL, NULL, COALESCE(SUM(total_amount), 0)
    FROM branch_month
)
SELECT
    r.row_type,
    r.branch_id,
    b.branch_name,
    r.month_start,
    r.total_amount
FROM report AS r
LEFT JOIN branches AS b ON b.branch_id = r.branch_id
ORDER BY r.sort_order, r.branch_id, r.month_start;

-- 위 쿼리에서 params 두 날짜만 데이터 기간으로 바꿔 보면
-- ('2026-07-01', '2026-12-01'. 나머지는 그대로)
-- 기준 답과 54행 모두 같습니다(지점·월·금액). 총계 1,443,459,000.
-- 예측: 54행 / 실제: 54행
WITH RECURSIVE
params AS (
    -- 조회 기간: 시작월 포함, 종료월 미포함 (아래는 2025년 전체)
    SELECT CAST('2026-07-01' AS DATE) AS start_month,
           CAST('2026-12-01' AS DATE) AS end_month
),
months AS (
    SELECT start_month AS month_start
    FROM params
    WHERE start_month < end_month

    UNION ALL

    SELECT m.month_start + INTERVAL 1 MONTH
    FROM months AS m
    CROSS JOIN params AS p
    WHERE m.month_start + INTERVAL 1 MONTH < p.end_month
),
txn_by_branch_month AS (
    SELECT
        a.branch_id,
        CAST(DATE_FORMAT(t.txn_at, '%Y-%m-01') AS DATE) AS month_start,
        SUM(t.amount) AS total_amount
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    CROSS JOIN params AS p
    WHERE t.txn_at >= p.start_month
      AND t.txn_at <  p.end_month
    GROUP BY a.branch_id, month_start
),
branch_month AS (
    SELECT
        b.branch_id,
        m.month_start,
        COALESCE(t.total_amount, 0) AS total_amount
    FROM branches AS b
    CROSS JOIN months AS m
    LEFT JOIN txn_by_branch_month AS t
        ON  t.branch_id = b.branch_id
        AND t.month_start = m.month_start
),
report AS (
    SELECT 1 AS sort_order, '지점·월별' AS row_type,
           branch_id, month_start, total_amount
    FROM branch_month

    UNION ALL

    SELECT 2, '지점별 소계', branch_id, NULL, SUM(total_amount)
    FROM branch_month
    GROUP BY branch_id

    UNION ALL

    SELECT 3, '월별 소계', NULL, month_start, SUM(total_amount)
    FROM branch_month
    GROUP BY month_start

    UNION ALL

    SELECT 4, '전체 총계', NULL, NULL, COALESCE(SUM(total_amount), 0)
    FROM branch_month
)
SELECT
    r.row_type,
    r.branch_id,
    b.branch_name,
    r.month_start,
    r.total_amount
FROM report AS r
LEFT JOIN branches AS b ON b.branch_id = r.branch_id
ORDER BY r.sort_order, r.branch_id, r.month_start;

-- Google gemini-3.8-flash 응답(2026-12-10, 원문 그대로)
-- WITH ROLLUP(지점 소계·총계)에 월 소계를 UNION ALL로 더했습니다.
-- 기준 답과 54행 모두 같습니다(지점·월·금액). 총계 1,443,459,000.
-- 마지막 ORDER BY는 UNION 전체에 걸립니다: ROLLUP 쪽에서 나온
-- '전체(총계)' 줄이 월 소계 다섯 줄 뒤, 맨 끝(54번째)에 옵니다.
-- 거래 없는 칸을 0으로 채우지는 않습니다(팁으로만 말함).
-- 예측: 54행 / 실제: 54행
WITH monthly_branch_txn AS (
    -- 1. 지점별, 월별 기본 집계
    SELECT
        b.branch_id,
        b.branch_name,
        DATE_FORMAT(t.txn_at, '%Y-%m') AS txn_month,
        SUM(t.amount) AS total_amount,
        COUNT(t.txn_id) AS txn_count
    FROM branches b
    JOIN accounts a ON b.branch_id = a.branch_id
    JOIN transactions t ON a.account_id = t.account_id
    GROUP BY b.branch_id, b.branch_name, DATE_FORMAT(t.txn_at, '%Y-%m')
)
-- 2. [지점-월별 상세] + [지점별 소계] + [전체 총계]
SELECT
    IF(GROUPING(branch_name) = 1, '전체(총계)', branch_name) AS branch_name,
    IF(GROUPING(txn_month) = 1, '소계', txn_month) AS txn_month,
    SUM(total_amount) AS total_amount,
    SUM(txn_count) AS txn_count
FROM monthly_branch_txn
GROUP BY branch_name, txn_month WITH ROLLUP

UNION ALL

-- 3. [월별 소계] (모든 지점 합산)
SELECT
    '소계' AS branch_name,
    txn_month,
    SUM(total_amount) AS total_amount,
    SUM(txn_count) AS txn_count
FROM monthly_branch_txn
GROUP BY txn_month

-- 가독성을 위한 정렬
ORDER BY
    CASE
        WHEN branch_name = '전체(총계)' THEN 3
        WHEN branch_name = '소계' THEN 2
        ELSE 1
    END,
    branch_name,
    CASE WHEN txn_month = '소계' THEN '9999-99' ELSE txn_month END;

-- Gemini 쿼리의 ROLLUP 부분만(WITH와 첫 SELECT, 그대로) 떼어 보면
-- 월 소계 5줄이 없는 49행입니다. UNION ALL이 그 5줄을 채웠습니다.
-- 예측: 49행 / 실제: 49행
WITH monthly_branch_txn AS (
    -- 1. 지점별, 월별 기본 집계
    SELECT
        b.branch_id,
        b.branch_name,
        DATE_FORMAT(t.txn_at, '%Y-%m') AS txn_month,
        SUM(t.amount) AS total_amount,
        COUNT(t.txn_id) AS txn_count
    FROM branches b
    JOIN accounts a ON b.branch_id = a.branch_id
    JOIN transactions t ON a.account_id = t.account_id
    GROUP BY b.branch_id, b.branch_name, DATE_FORMAT(t.txn_at, '%Y-%m')
)
-- 2. [지점-월별 상세] + [지점별 소계] + [전체 총계]
SELECT
    IF(GROUPING(branch_name) = 1, '전체(총계)', branch_name) AS branch_name,
    IF(GROUPING(txn_month) = 1, '소계', txn_month) AS txn_month,
    SUM(total_amount) AS total_amount,
    SUM(txn_count) AS txn_count
FROM monthly_branch_txn
GROUP BY branch_name, txn_month WITH ROLLUP;

-- 대조용 기준 답(test/ai_baseline_mysql.sql과 같음)
-- 예측: 54행 / 실제: 54행
SELECT b.branch_name,
       DATE_FORMAT(t.txn_at, '%Y-%m') AS txn_month,
       SUM(t.amount) AS total_amount
FROM transactions t
INNER JOIN accounts a ON a.account_id = t.account_id
INNER JOIN branches b ON b.branch_id = a.branch_id
GROUP BY ROLLUP (b.branch_name, DATE_FORMAT(t.txn_at, '%Y-%m'))
UNION ALL
SELECT NULL,
       DATE_FORMAT(t.txn_at, '%Y-%m'),
       SUM(t.amount)
FROM transactions t
GROUP BY DATE_FORMAT(t.txn_at, '%Y-%m');

-- 총계(위 결과의 총계 줄과 같아야 함)
-- 예측: 1행 / 실제: 1행 (1443459000)
SELECT SUM(amount) AS total_amount
FROM transactions;

-- 거래 기간: OpenAI가 예시로 넣은 2025년에는 거래가 한 건도 없습니다.
-- 예측: 1행 / 실제: 1행 (2026-07-01 04:09:55, 2026-11-30 21:02:21, 0)
SELECT MIN(txn_at) AS first_at,
       MAX(txn_at) AS last_at,
       SUM(txn_at >= '2025-01-01'
           AND txn_at < '2026-01-01') AS rows_2025
FROM transactions;

-- 거래가 있는 (지점, 월) 짝: 8 × 5 = 40 모두 있습니다.
-- 빈 칸이 없으니 Gemini가 0을 채우지 않아도 결과가 같습니다.
-- 빈 칸이 생기면 Gemini 쪽은 그 줄이 빠지고 OpenAI 쪽(0 채움)이 맞습니다.
-- 예측: 1행 / 실제: 1행 (40)
SELECT COUNT(DISTINCT a.branch_id,
                      DATE_FORMAT(t.txn_at, '%Y-%m')) AS pair_count
FROM transactions t
INNER JOIN accounts a ON a.account_id = t.account_id;

-- 금액 부호: 모두 양수이고 이체출금·이체입금 합이 같습니다.
-- 두 AI(와 기준 답)의 합계는 순거래액이 아니라 거래 금액의 합입니다.
-- OpenAI는 응답 끝에 이 점을 밝혔고 Gemini는 말하지 않았습니다.
-- 예측: 4행 / 실제: 4행
SELECT txn_type,
       COUNT(*) AS txn_count,
       MIN(amount) AS min_amount,
       SUM(amount) AS total_amount
FROM transactions
GROUP BY txn_type
ORDER BY txn_type;
