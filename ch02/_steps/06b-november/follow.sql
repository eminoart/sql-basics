SET NAMES utf8mb4;
-- 6단계 중간: 11월로 좁힙니다.
USE shop;

-- 예측: 464행 / 실제: 464행
SELECT order_id, order_date, total_amount
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30';
