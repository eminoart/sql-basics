SET NAMES utf8mb4;
-- 4장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 결제 수단별 완료 주문 수와 매출
-- 예측: 3행 / 실제: 3행
SELECT pay_method,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY pay_method
ORDER BY pay_method;

-- 검산: 세 수단의 합이 완료 전체와 같아야 합니다.
-- 예측: 1803, 104072200 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- 문제 2. 완료 주문이 100건 이상인 쿠폰
-- 처음 시도: 쿠폰을 안 쓴 주문(NULL)도 한 그룹이 됩니다.
-- 예측: 쿠폰 몇 개 / 실제: 3행
SELECT coupon_code,
       COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
GROUP BY coupon_code
HAVING COUNT(*) >= 100
ORDER BY order_count DESC;

-- 쿠폰을 쓴 주문만 남기고 묶습니다.
-- 예측: 2행 / 실제: 2행
SELECT coupon_code,
       COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
GROUP BY coupon_code
HAVING COUNT(*) >= 100
ORDER BY order_count DESC;
