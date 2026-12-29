SET NAMES utf8mb4;
-- 따라 풀기 중간: 완료 주문에 줄 수를 잇습니다(WITH 둘째 단계).
-- 주문 한 건에 짝이 한 행뿐이라 행 수가 1,803 그대로입니다.
USE shop;

-- 이 단계만 실행: 행 수, 매출 합, 상품 줄 수 합
-- 예측: 1803, 104072200, ? / 실제: 1행 (1803, 104072200, 3124)
WITH line_counts AS (
    SELECT order_id,
           COUNT(*) AS line_count
    FROM order_items
    GROUP BY order_id
),
done_orders AS (
    SELECT o.customer_id,
           o.total_amount,
           lc.line_count
    FROM orders o
    INNER JOIN line_counts lc ON lc.order_id = o.order_id
    WHERE o.status = '완료'
)
SELECT COUNT(*) AS row_count,
       SUM(total_amount) AS total_sales,
       SUM(line_count) AS line_count
FROM done_orders;
