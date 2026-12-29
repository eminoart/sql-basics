SET NAMES utf8mb4;
-- 따라 풀기 중간: 주문별 상품 줄 수를 먼저 셉니다(WITH 첫 단계).
-- 행 수는 마지막 SELECT를 COUNT(*)로 바꿔 셉니다.
USE shop;

-- 이 단계만 실행: 주문 한 건이 한 행
-- 예측: 2003 / 실제: 1행 (2003)
WITH line_counts AS (
    SELECT order_id,
           COUNT(*) AS line_count
    FROM order_items
    GROUP BY order_id
)
SELECT COUNT(*) AS row_count
FROM line_counts;
