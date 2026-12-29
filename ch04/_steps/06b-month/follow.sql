SET NAMES utf8mb4;
-- 따라 풀기 중간: 월별로 나눠 셉니다. 검산: 다섯 달 합 = 2003
USE shop;

-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;
