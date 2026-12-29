SET NAMES utf8mb4;
-- 6단계 중간: 금액 큰 순으로 세웁니다. 행 수는 그대로입니다.
USE shop;

-- 예측: 464행 / 실제: 464행
SELECT order_id, order_date, total_amount
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY total_amount DESC;
