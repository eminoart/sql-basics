SET NAMES utf8mb4;
-- 6단계 중간: 완료 주문만 남겨요.
USE shop;

-- 1,000행이 넘어 상태 줄은 'OK, 1000 records retrieved'이고
-- 다음 쪽 버튼이 켜져요. 1절의 검산(2,003 - 141 - 59)으로 1,803이에요.
-- 예측: 1,803행 / 화면: 1000 + 다음 쪽 / 실제: 1,803행
SELECT order_id, order_date, total_amount
FROM orders
WHERE status = '완료';
