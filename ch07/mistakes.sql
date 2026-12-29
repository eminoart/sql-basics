SET NAMES utf8mb4;
-- 7장 자주 하는 실수: 1·2번은 오류, 3~5번은 오류 없이 틀립니다.
USE game;

-- 1. [오류] 순위 별칭을 WHERE에. WHERE는 순위를 붙이기 전에
-- 실행돼서 아직 그 이름이 없습니다.
-- 예측: 3행 / 결과: 오류 1054
SELECT player_id,
       ROW_NUMBER() OVER (ORDER BY exp DESC) AS row_no
FROM players
WHERE row_no <= 3;

-- 고치기: 감싸 바깥 WHERE에서 거릅니다.
-- 예측: 3행 / 실제: 3행
WITH ranked AS (
    SELECT player_id,
           ROW_NUMBER() OVER (ORDER BY exp DESC) AS row_no
    FROM players
)
SELECT player_id,
       row_no
FROM ranked
WHERE row_no <= 3;

-- 2. [오류] 별칭을 rank로. RANK는 MySQL 8.0부터 예약어입니다.
-- 예측: 600행 / 결과: 오류 1064
SELECT player_id,
       RANK() OVER (ORDER BY exp DESC) AS rank
FROM players;

-- 고치기: 예약어가 아닌 이름(rank_no)으로
-- 예측: 600행 / 실제: 600행
SELECT player_id,
       RANK() OVER (ORDER BY exp DESC) AS rank_no
FROM players;

USE shop;

-- 3. [오류 없이 틀림] 비싼 상품 7개를 LIMIT으로. 7번째 가격 39900원이
-- 두 개라 하나가 빠지고, 어느 쪽이 빠질지도 정해지지 않습니다.
-- 예측: 7행 / 실제: 7행
SELECT product_id,
       price
FROM products
ORDER BY price DESC
LIMIT 7;

-- 고치기: RANK로 7위까지. 같은 가격은 함께 남습니다.
-- 예측: 7행 / 실제: 8행
WITH ranked AS (
    SELECT product_id,
           price,
           RANK() OVER (ORDER BY price DESC) AS rank_no
    FROM products
)
SELECT product_id,
       price,
       rank_no
FROM ranked
WHERE rank_no <= 7
ORDER BY rank_no, product_id;

-- 4. [오류 없이 틀림] 누적을 구하려다 OVER 안에 ORDER BY를 빠뜨림.
-- 모든 행에 다섯 달 합계가 붙습니다.
-- 예측: 5행 / 실제: 5행
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
           SUM(total_amount) AS total_sales
    FROM orders
    WHERE status = '완료'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT order_month,
       total_sales,
       SUM(total_sales) OVER () AS running_sales
FROM monthly
ORDER BY order_month;

-- 5. [오류 없이 틀림] 주문 한 건씩 누적하려는데 정렬 열이 날짜뿐.
-- 같은 날 주문은 같은 누적을 받아요(ORDER BY의 기본 범위).
-- 예측: 7행 / 실제: 7행
SELECT order_id,
       total_amount,
       SUM(total_amount) OVER (ORDER BY order_date) AS running_sales
FROM orders
WHERE status = '완료'
  AND order_date = '2026-11-30'
ORDER BY order_id;

-- 고치기: 정렬 기준에 order_id를 더해 행마다 순서를 정합니다.
-- 예측: 7행 / 실제: 7행
SELECT order_id,
       total_amount,
       SUM(total_amount) OVER (ORDER BY order_date, order_id)
         AS running_sales
FROM orders
WHERE status = '완료'
  AND order_date = '2026-11-30'
ORDER BY order_id;
