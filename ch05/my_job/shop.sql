SET NAMES utf8mb4;
-- 5장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 상품 분류별 완료 판매 수량과 매출
-- 매출은 주문상품 한 줄의 수량 × 단가로 더합니다.
-- 예측: 5행 / 실제: 5행
SELECT p.category,
       SUM(oi.quantity) AS total_quantity,
       SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
WHERE o.status = '완료'
GROUP BY p.category
ORDER BY total_sales DESC;

-- 검산: 분류별 합 = 품목 합. 주문 표 합 104072200과 6000 차이
-- (금액이 안 맞는 주문 5건, 6장에서 찾습니다)
-- 예측: 104072200 / 실제: 1행 (4178, 104066200)
SELECT SUM(oi.quantity) AS total_quantity,
       SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- 문제 2. 고객 표에 없는 번호의 주문
-- 예측: 8행 / 실제: 8행
SELECT o.order_id,
       o.customer_id,
       o.order_date,
       o.status
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;
