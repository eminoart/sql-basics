SET NAMES utf8mb4;
-- 세린 과제 ㉮ 사전 점검: 첫 구매(완료 주문)
-- 월별 코호트의 인원과 30일 안 재구매자 수가 0명이나 전원이 아닌가
USE shop;

-- 코호트별 인원·30일 안 재구매자(11월 코호트도 그대로 보임)
-- 예측: 5행 / 실제: 5행
WITH done AS (
  SELECT o.order_id, o.customer_id, o.order_date
  FROM orders AS o
  JOIN customers AS c ON c.customer_id = o.customer_id
  WHERE o.status = '완료'
),
first_buy AS (
  SELECT customer_id, MIN(order_date) AS first_date
  FROM done
  GROUP BY customer_id
)
SELECT DATE_FORMAT(f.first_date, '%Y-%m') AS cohort_month,
       COUNT(*) AS customers,
       SUM(EXISTS (
         SELECT 1 FROM done AS d
         WHERE d.customer_id = f.customer_id
           AND d.order_date > f.first_date
           AND d.order_date <= DATE_ADD(f.first_date, INTERVAL 30 DAY)
       )) AS rebuy_30,
       MIN(f.first_date) AS first_day,
       MAX(f.first_date) AS last_day
FROM first_buy AS f
GROUP BY cohort_month
ORDER BY cohort_month;

-- 가입일이 데이터 시작(2026-07-01) 전인 고객이 코호트마다 몇 명인가
-- (데이터에 보이는 '첫 구매'가 진짜 첫 구매가 아닐 수 있음)
-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(f.first_date, '%Y-%m') AS cohort_month,
       SUM(c.join_date < '2026-07-01') AS joined_before,
       SUM(c.join_date >= '2026-07-01') AS joined_in_period
FROM (SELECT customer_id, MIN(order_date) AS first_date
      FROM orders
      WHERE status = '완료'
      GROUP BY customer_id) AS f
JOIN customers AS c ON c.customer_id = f.customer_id
GROUP BY cohort_month
ORDER BY cohort_month;
