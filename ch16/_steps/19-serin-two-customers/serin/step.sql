SET NAMES utf8mb4;
-- 19단계: 161번·128번 두 고객의 첫 구매 뒤 40일까지 주문을 며칠째와 함께
-- 161번: 11일째 취소, 30일째 완료 / 128번: 첫 구매일에 완료 두 건
USE shop;

-- 예측: 8행 / 실제: 8행
SELECT o.customer_id,
       o.order_id,
       o.order_date,
       o.status,
       DATEDIFF(o.order_date, f.first_date) AS day_no
FROM orders AS o
JOIN (SELECT customer_id, MIN(order_date) AS first_date
      FROM orders
      WHERE status = '완료'
      GROUP BY customer_id) AS f
  ON f.customer_id = o.customer_id
WHERE o.customer_id IN (161, 128)
  AND o.order_date <= DATE_ADD(f.first_date, INTERVAL 40 DAY)
ORDER BY o.customer_id DESC, o.order_date, o.order_id;
