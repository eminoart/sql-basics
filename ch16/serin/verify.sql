SET NAMES utf8mb4;
-- 세린(쇼핑) 검증 다섯 가지: answer.sql 결과를 무엇에 대 봤나
USE shop;

-- ① 행 수: 7~10월 코호트 4행. 11월 코호트는 30일이 안 차서 빠집니다
-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(first_date, '%Y-%m') AS cohort_month,
       COUNT(*) AS customers
FROM (SELECT o.customer_id, MIN(o.order_date) AS first_date
      FROM orders AS o
      JOIN customers AS c ON c.customer_id = o.customer_id
      WHERE o.status = '완료'
      GROUP BY o.customer_id) AS f
GROUP BY cohort_month
ORDER BY cohort_month;

-- ② 기준 숫자: customers 합 184 + 11월 코호트 3 = 완료 주문이 있는
--    고객 표 고객 수
-- 예측: 1행 (187) / 실제: 1행 (187)
SELECT COUNT(DISTINCT o.customer_id) AS customers_with_done
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.status = '완료';

-- ② 기준 숫자: 첫 주문(상태 무관)이 완료가 아닌 고객. 상태를 안 거르면
--    이 13명의 첫 구매 날짜가 달라집니다
-- 예측: 1행 (188, 13) / 실제: 1행 (188, 13)
SELECT COUNT(*) AS customers_any,
       SUM(NOT EXISTS (
         SELECT 1 FROM orders AS x
         WHERE x.customer_id = f.customer_id
           AND x.order_date = f.first_any
           AND x.status = '완료')) AS first_not_done
FROM (SELECT o.customer_id, MIN(o.order_date) AS first_any
      FROM orders AS o
      JOIN customers AS c ON c.customer_id = o.customer_id
      GROUP BY o.customer_id) AS f;

-- ③ 경계값: 30일째 날 주문을 넣나('<=')·빼나('<'). 128명 → 127명
-- 예측: 1행 (184, 128, 127) / 실제: 1행 (184, 128, 127)
WITH f AS (
  SELECT o.customer_id, MIN(o.order_date) AS first_date
  FROM orders AS o
  JOIN customers AS c ON c.customer_id = o.customer_id
  WHERE o.status = '완료'
  GROUP BY o.customer_id
)
SELECT COUNT(*) AS customers,
       SUM(EXISTS (
         SELECT 1 FROM orders AS x
         WHERE x.customer_id = f.customer_id
           AND x.status = '완료'
           AND x.order_date > f.first_date
           AND x.order_date <= DATE_ADD(f.first_date, INTERVAL 30 DAY)
       )) AS within_30,
       SUM(EXISTS (
         SELECT 1 FROM orders AS x
         WHERE x.customer_id = f.customer_id
           AND x.status = '완료'
           AND x.order_date > f.first_date
           AND x.order_date < DATE_ADD(f.first_date, INTERVAL 30 DAY)
       )) AS before_30
FROM f
WHERE DATE_ADD(f.first_date, INTERVAL 30 DAY) <= '2026-11-30';

-- ④ NULL: 고객 표에 없는 번호(901~903)의 완료 주문. LEFT JOIN이면
--    이름이 NULL인 고객 3명이 코호트에 들어갑니다(5장)
-- 예측: 1행 (7, 3) / 실제: 1행 (7, 3)
SELECT COUNT(*) AS orders_no_customer,
       COUNT(DISTINCT o.customer_id) AS customer_ids
FROM orders AS o
LEFT JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.status = '완료'
  AND c.customer_id IS NULL;

-- ⑤ 중복: 첫 구매일에 완료 주문이 둘 이상인 고객. 같은 날 두 번째
--    주문을 재구매로 세면 안 됩니다
-- 예측: 1행 (5) / 실제: 1행 (5)
SELECT COUNT(*) AS same_day_twice
FROM (SELECT o.customer_id, MIN(o.order_date) AS first_date
      FROM orders AS o
      JOIN customers AS c ON c.customer_id = o.customer_id
      WHERE o.status = '완료'
      GROUP BY o.customer_id) AS f
WHERE (SELECT COUNT(*) FROM orders AS x
       WHERE x.customer_id = f.customer_id
         AND x.status = '완료'
         AND x.order_date = f.first_date) >= 2;
