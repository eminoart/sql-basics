-- 여는 장면 2: 같은 쿼리를 Oracle(oracle_setup.sql을 넣은 곳)에서
-- 오류 없이 3행. 정렬 전에 번호가 매겨져 가장 큰 3건이 아닙니다.
-- 고친 쿼리는 ch08_oracle.sql에 있습니다.

-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
WHERE ROWNUM <= 3
ORDER BY total_amount DESC;
