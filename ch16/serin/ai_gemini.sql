SET NAMES utf8mb4;
-- 16장 세린(쇼핑) 요청서에 Gemini가 준 쿼리입니다.
-- 요청: prompts/serin-prompt.txt
-- 응답 원문: ai_response.md (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/serin.tsv와 대 봅니다.
USE shop;

-- 채점: 통과
-- 예측: 4행 / 실제: 4행
WITH customer_first_orders AS (
    -- 1. 고객별 첫 구매일 산출 및 30일 관찰 가능 고객만 필터링
    SELECT 
        o.customer_id,
        MIN(o.order_date) AS first_order_date
    FROM orders o
    INNER JOIN customers c 
        ON o.customer_id = c.customer_id
    WHERE o.status = '완료'
    GROUP BY o.customer_id
    -- 첫 구매일 + 30일이 2026-11-30 이하인 고객만 포함 (30일 관찰 기간 확보)
    HAVING DATE_ADD(MIN(o.order_date), INTERVAL 30 DAY) <= '2026-11-30'
),
cohort_base AS (
    -- 2. 첫 구매 후 30일 이내 재구매 여부(0 또는 1) 확인
    SELECT 
        fo.customer_id,
        fo.first_order_date,
        CASE 
            WHEN EXISTS (
                SELECT 1 
                FROM orders r
                WHERE r.customer_id = fo.customer_id
                  AND r.status = '완료'
                  AND r.order_date BETWEEN DATE_ADD(fo.first_order_date, INTERVAL 1 DAY) 
                                       AND DATE_ADD(fo.first_order_date, INTERVAL 30 DAY)
            ) THEN 1 
            ELSE 0 
        END AS has_rebought
    FROM customer_first_orders fo
)
-- 3. 첫 구매 월별 집계 및 재구매율 계산
SELECT 
    DATE_FORMAT(first_order_date, '%Y-%m') AS cohort_month,
    COUNT(*) AS customers,
    SUM(has_rebought) AS rebuy_customers,
    ROUND(SUM(has_rebought) * 100.0 / COUNT(*), 1) AS rebuy_rate
FROM cohort_base
GROUP BY DATE_FORMAT(first_order_date, '%Y-%m')
ORDER BY cohort_month ASC;
