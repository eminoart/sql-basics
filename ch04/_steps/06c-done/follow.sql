SET NAMES utf8mb4;
-- 따라 풀기 중간: 완료 주문 수 열을 하나 더합니다.
USE shop;

-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(CASE WHEN status = '완료' THEN 1 ELSE 0 END) AS completed
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;
