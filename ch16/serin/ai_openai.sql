SET NAMES utf8mb4;
-- 16장 세린(쇼핑) 요청서에 OpenAI가 준 쿼리입니다.
-- 요청: prompts/serin-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/serin.tsv와 대 봅니다.
USE shop;

-- 채점: 통과
-- 예측: 4행 / 실제: 4행
WITH first_purchases AS (
    SELECT
        o.customer_id,
        MIN(o.order_date) AS first_purchase_date
    FROM orders AS o
    WHERE o.status = '완료'
      AND EXISTS (
          SELECT 1
          FROM customers AS c
          WHERE c.customer_id = o.customer_id
      )
    GROUP BY o.customer_id
),
eligible_customers AS (
    SELECT
        fp.customer_id,
        DATE_FORMAT(fp.first_purchase_date, '%Y-%m') AS cohort_month,
        CASE WHEN EXISTS (
            SELECT 1
            FROM orders AS o
            WHERE o.customer_id = fp.customer_id
              AND o.status = '완료'
              AND o.order_date > fp.first_purchase_date
              AND o.order_date <= DATE_ADD(fp.first_purchase_date, INTERVAL 30 DAY)
        ) THEN 1 ELSE 0 END AS did_rebuy
    FROM first_purchases AS fp
    WHERE DATE_ADD(fp.first_purchase_date, INTERVAL 30 DAY) <= '2026-11-30'
)
SELECT
    cohort_month,
    COUNT(*) AS customers,
    SUM(did_rebuy) AS rebuy_customers,
    ROUND(SUM(did_rebuy) * 100.0 / COUNT(*), 1) AS rebuy_rate
FROM eligible_customers
GROUP BY cohort_month
ORDER BY cohort_month ASC;
