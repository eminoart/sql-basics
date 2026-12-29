SET NAMES utf8mb4;
-- 7장 한 쿼리, 두 방언: MySQL 쪽
-- Oracle 쪽은 주석으로만 적었습니다(Oracle 실행은 8장에서 합니다).
USE shop;

-- 순위 함수·OVER·PARTITION BY는 두 방언이 같습니다(ch07.sql 2절).
-- Oracle 문서는 윈도우 함수를 '분석 함수'라고 부릅니다.

-- 상위 N행: MySQL은 LIMIT. Oracle은 FETCH FIRST 7 ROWS ONLY.
-- 동점까지 남기는 FETCH FIRST 7 ROWS WITH TIES는 MySQL에 없습니다.
-- 시험에 나오는 ROWNUM은 정렬 전에 번호가 붙습니다(8장).
-- 예측: 7행 / 실제: 7행
SELECT product_id,
       price
FROM products
ORDER BY price DESC
LIMIT 7;

-- 그룹별 Top-N: 두 방언 모두 윈도우 함수 + 감싸기(인라인 뷰 별칭은
-- AS 없이, 6장). 분류마다 가장 비싼 상품 3개
-- 예측: 15행 / 실제: 15행
SELECT category,
       product_id,
       price,
       price_rank
FROM (
    SELECT category,
           product_id,
           price,
           RANK() OVER (PARTITION BY category
                        ORDER BY price DESC) AS price_rank
    FROM products
) rp
WHERE price_rank <= 3
ORDER BY category, price_rank, product_id;

-- 별칭 rank: MySQL은 예약어라 오류(mistakes.sql 2번), Oracle은 됩니다.
-- 두 방언에서 같이 쓰려면 rank_no처럼 다른 이름으로 씁니다.
