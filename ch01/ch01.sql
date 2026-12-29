SET NAMES utf8mb4;
-- 1장 완성물: 새싹마켓 테이블 둘러보기
-- 쿼리 위 '결과: N행'은 출력 창에 나오는 행 수입니다.

USE shop;

-- 네 테이블 훑기 (LIMIT 5: 5행만 엿봅니다. 순서는 2장)

-- products 한 행 = 상품 1가지 (기본 키 product_id)
-- 결과: 5행
SELECT * FROM products LIMIT 5;

-- customers 한 행 = 고객 1명 (기본 키 customer_id)
-- 결과: 5행
SELECT * FROM customers LIMIT 5;

-- orders 한 행 = 주문 1건 (기본 키 order_id)
-- 결과: 5행
SELECT * FROM orders LIMIT 5;

-- order_items 한 행 = 주문에 담긴 상품 1줄 (주문 1건에 여러 줄)
-- 결과: 5행
SELECT * FROM order_items LIMIT 5;

-- 행 수: 주문 2,003행, 주문상품 3,467행은 0장 check_env.sql
-- 결과에서 이미 확인했습니다. 그래서 전체를 열지 않고 LIMIT로 훑습니다.
-- 전체를 열면 상태 줄이 'OK, 1000 records retrieved'이고 다음 쪽
-- 버튼이 켜집니다. 1,000행보다 많다는 뜻입니다(정확한 수는 4장).

-- 원하는 열만 꺼내기

-- 결과: 5행
SELECT order_id, order_date, status, total_amount
FROM orders
LIMIT 5;

-- 계산 열과 별칭: 주문상품 한 줄의 금액

-- 결과: 5행
SELECT order_item_id,
       order_id,
       quantity,
       unit_price,
       quantity * unit_price AS line_amount
FROM order_items
LIMIT 5;

-- DISTINCT: 겹치는 값을 한 번씩만

-- 결과: 3행
SELECT DISTINCT status FROM orders;

-- 결과: 9행
SELECT DISTINCT city FROM customers;
