SET NAMES utf8mb4;
-- 세린(쇼핑) 최종 쿼리: 첫 구매 월별 30일 안 재구매율(코호트)
-- 과제 문장·출력 명세는 serin/README.md
USE shop;

-- 예측: 4행 / 실제: 4행
WITH done AS (
  -- 고객 표에 있는 고객의 완료 주문만
  SELECT o.order_id, o.customer_id, o.order_date
  FROM orders AS o
  JOIN customers AS c ON c.customer_id = o.customer_id
  WHERE o.status = '완료'
),
first_buy AS (
  -- 이 기간(2026-07-01~) 안 첫 완료 주문. 평생 첫 구매와 다를 수 있음
  SELECT customer_id, MIN(order_date) AS first_date
  FROM done
  GROUP BY customer_id
),
rebuy AS (
  -- 첫 구매 다음 날부터 30일째까지 완료 주문이 있으면 1
  SELECT f.customer_id,
         f.first_date,
         MAX(CASE WHEN d.order_date > f.first_date
                   AND d.order_date
                       <= DATE_ADD(f.first_date, INTERVAL 30 DAY)
                  THEN 1 ELSE 0 END) AS rebought
  FROM first_buy AS f
  JOIN done AS d ON d.customer_id = f.customer_id
  GROUP BY f.customer_id, f.first_date
)
SELECT DATE_FORMAT(first_date, '%Y-%m') AS cohort_month,
       COUNT(*) AS customers,
       SUM(rebought) AS rebuy_customers,
       ROUND(100 * SUM(rebought) / COUNT(*), 1) AS rebuy_rate
FROM rebuy
-- 30일을 다 지켜볼 수 있는 고객만(데이터 끝 2026-11-30)
WHERE DATE_ADD(first_date, INTERVAL 30 DAY) <= '2026-11-30'
GROUP BY cohort_month
ORDER BY cohort_month;
