SET NAMES utf8mb4;
-- 여는 장면 1: 지안이 수험서의 Top-N 예제를 MySQL에 그대로 넣음
-- (Workbench, 1부와 같은 shop 연결)
USE shop;

-- 결과: 오류 1054
SELECT order_id, total_amount
FROM orders
WHERE ROWNUM <= 3
ORDER BY total_amount DESC;
