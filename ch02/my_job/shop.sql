SET NAMES utf8mb4;
-- 2장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 11월 완료 주문 가운데 쿠폰을 쓰지 않은 주문
-- 예측: 464행보다 적음 / 실제: 315행
SELECT order_id, order_date, coupon_code, total_amount
FROM orders
WHERE coupon_code IS NULL
  AND status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30';

-- 문제 2. 11월 완료 주문. 문제 1과 견주면 쿠폰을 쓴 주문은
-- 464 - 315 = 149건이에요.
-- 예측: 464행 / 실제: 464행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30';
