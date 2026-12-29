SET NAMES utf8mb4;
-- 따라 풀기 중간: 먼저 전체 주문 수를 셉니다.
USE shop;

-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS order_count
FROM orders;
