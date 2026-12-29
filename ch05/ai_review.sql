SET NAMES utf8mb4;
-- 5장 AI 검수: "새싹마켓 상품 분류별 완료 매출을 구해 줘."
-- 테이블: orders(…), order_items(…), products(…) (ai_response.md)
USE shop;

-- OpenAI gpt-6.2-sol 응답(2026-12-10, 원문 그대로)
-- 예측: 5행 / 실제: 0행
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS completed_sales
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY p.category
ORDER BY completed_sales DESC;

-- 0행인 까닭: 이 데이터의 상태값을 봅니다.
-- 예측: 3행 / 실제: 3행
SELECT DISTINCT status
FROM orders
ORDER BY status;

-- 상태값만 '완료'로 고칩니다. 나머지는 응답 그대로입니다.
-- 예측: 5행 / 실제: 5행
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS completed_sales
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.status = '완료'
GROUP BY p.category
ORDER BY completed_sales DESC;

-- 검산 1: 분류별 합을 한 번에. 위 다섯 값의 합과 같아야 합니다.
-- 33188300 + 23614000 + 20843000 + 17783000 + 8637900
-- 예측: 1행 / 실제: 1행 (3124, 104066200)
SELECT COUNT(*) AS row_count,
       SUM(oi.quantity * oi.unit_price) AS completed_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- 검산 2: 주문 표만 더한 완료 매출. 품목 합과 6000 차이입니다.
-- 부풀린 값(219815200)은 아닙니다. 6000은 6장에서 찾습니다.
-- 예측: 1행 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- Gemini(gemini-3.8-flash)도 수량 × 단가를 더했고 상태값은
-- IN ('배송완료', '구매확정')이라 역시 0행입니다(README 참고).
