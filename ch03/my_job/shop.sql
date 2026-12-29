SET NAMES utf8mb4;
-- 3장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 11월 완료 주문의 배송 기간(일). 배송 전이면 NULL
-- order_date는 DATE라 BETWEEN에 30일을 적어도 됩니다(2장).
-- 예측: 464행 / 실제: 464행
SELECT order_id,
       order_date,
       delivered_date,
       DATEDIFF(delivered_date, order_date) AS delivery_days
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY order_id;

-- 배송 전인 11월 완료 주문만
-- 예측: 모름 / 실제: 26행
SELECT order_id, order_date, delivered_date
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30'
  AND delivered_date IS NULL
ORDER BY order_id;

-- 문제 2. 11월 완료 주문에 금액 구간 라벨 붙이기
-- 예측: 464행 / 실제: 464행
SELECT order_id,
       total_amount,
       CASE
         WHEN total_amount < 30000 THEN '3만 원 미만'
         WHEN total_amount < 70000 THEN '3만~7만 원'
         ELSE '7만 원 이상'
       END AS amount_band
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY order_id;
