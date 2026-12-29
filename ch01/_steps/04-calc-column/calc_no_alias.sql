SET NAMES utf8mb4;
-- 4단계 중간: 계산 열에 아직 별칭이 없습니다.
-- 결과 열 이름이 식 그대로(quantity * unit_price) 나옵니다.
USE shop;

-- 결과: 5행
SELECT order_item_id,
       order_id,
       quantity,
       unit_price,
       quantity * unit_price
FROM order_items
LIMIT 5;
