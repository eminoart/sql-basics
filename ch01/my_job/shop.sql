SET NAMES utf8mb4;
-- 1장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. order_items의 한 행은 무엇인가요?
-- 한 행 = 주문에 담긴 상품 1줄입니다. 주문 1건에 여러 줄이 있습니다.
-- 상품 한 줄의 금액(수량 × 단가)을 5행만 봅니다.
-- 결과: 5행
SELECT order_id,
       product_id,
       quantity,
       unit_price,
       quantity * unit_price AS line_amount
FROM order_items
LIMIT 5;

-- 문제 2. 주문에 쓰인 쿠폰 코드는 몇 가지인가요?
-- 쿠폰 네 가지에 쿠폰을 안 쓴 NULL이 한 행으로 더 나옵니다(2장).
-- 결과: 5행
SELECT DISTINCT coupon_code FROM orders;
