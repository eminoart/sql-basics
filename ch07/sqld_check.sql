SET NAMES utf8mb4;
-- 7장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.
USE game;

-- 문제 7-01. 같은 6행에 ROW_NUMBER·RANK·DENSE_RANK
-- 15레벨 상위 6명(15950이 둘, 15750이 둘)
-- ROW_NUMBER는 동점끼리 어느 쪽이 먼저일지 정해지지 않습니다.
-- 예측: 6행 / 실제: 6행
SELECT player_id,
       exp,
       ROW_NUMBER() OVER (ORDER BY exp DESC) AS row_no,
       RANK() OVER (ORDER BY exp DESC) AS rank_no,
       DENSE_RANK() OVER (ORDER BY exp DESC) AS dense_no
FROM players
WHERE level = 15
  AND exp >= 15460
ORDER BY exp DESC, player_id;

-- 문제 7-02. Top N 쿼리: 가장 비싼 상품 3개
-- MySQL은 정렬한 뒤 LIMIT으로 자릅니다. 시험의 Oracle ROWNUM은
-- 정렬 전에 번호가 붙어, 같은 층에 ORDER BY를 두면 결과가 다릅니다
-- (8장에서 Oracle로 실행해 확인).
USE shop;

-- 예측: 3행 / 실제: 3행
SELECT product_id,
       price
FROM products
ORDER BY price DESC
LIMIT 3;
