SET NAMES utf8mb4;
-- 따라 풀기 출발점: 5장의 부푼 쿼리. 주문상품을 붙인 뒤 더했습니다.
-- 완료 주문 1,803건이 주문상품 줄 수만큼 되풀이됩니다.
USE shop;

-- 예측: 1803, 104072200 / 실제: 1행 (3124, 219815200)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';
