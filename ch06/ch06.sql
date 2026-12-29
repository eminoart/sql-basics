SET NAMES utf8mb4;
-- 6장 완성물: 서브쿼리(값·조건·테이블 자리), WITH, 집합 연산
-- 쿼리마다 '예측 / 실제'를 적습니다. 예측은 실행 전에 적습니다.
-- 안쪽 쿼리는 따로 적어 둔 문장에 커서를 두고 실행해 봅니다.

USE civic;

-- 여는 장면: 11월에 방문 민원이 한 건도 없는 동
-- 예측: 몇 곳은 나올 듯 / 실제: 0행
SELECT region_id,
       region_name
FROM regions
WHERE region_level = '동'
  AND region_id NOT IN (
      SELECT region_id
      FROM complaints
      WHERE channel = '방문'
        AND received_at >= '2026-11-01'
        AND received_at < '2026-12-01'
  );

-- 0행이면 안쪽부터. 괄호 안 쿼리만 따로 실행합니다.
-- 예측: 동 번호만 / 실제: 16행
SELECT region_id
FROM complaints
WHERE channel = '방문'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

-- 안쪽 결과를 세어 봅니다. 16행 가운데 동 번호가 있는 행은?
-- 예측: 16, 16 / 실제: 1행 (16, 14)
SELECT COUNT(*) AS row_count,
       COUNT(region_id) AS region_count
FROM complaints
WHERE channel = '방문'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

USE shop;

-- 값 자리: 값 하나를 돌려주는 서브쿼리

-- 안쪽만: 평균 주문 금액
-- 예측: 1행 / 실제: 1행 (56962.7059)
SELECT AVG(total_amount) AS avg_amount
FROM orders;

-- 평균 주문 금액보다 큰 주문 수. 2,003건의 절반보다 많을까요?
-- 예측: 1000쯤 / 실제: 1행 (740)
SELECT COUNT(*) AS order_count
FROM orders
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM orders
);

-- 안쪽만: 가장 비싼 가격
-- 예측: 1행 / 실제: 1행 (89000)
SELECT MAX(price) AS max_price
FROM products;

-- 가장 비싼 상품의 행. 4장 MAX는 값만, 이제 그 행을 꺼냅니다.
-- 예측: 1행 / 실제: 1행 (122, 무선 핸디 청소기, 생활, 89000)
SELECT product_id,
       product_name,
       category,
       price
FROM products
WHERE price = (
    SELECT MAX(price)
    FROM products
);

-- SELECT 자리에도 값 하나를 둘 수 있습니다. 비싼 상품 셋과 평균의 차이
-- 예측: 3행 / 실제: 3행
SELECT product_name,
       price,
       price - (SELECT AVG(price) FROM products) AS over_avg
FROM products
ORDER BY price DESC
LIMIT 3;

-- 조건 자리: IN·EXISTS와 NOT IN

-- 11월에 주문한 고객. 4장의 170명과 비교해 봅니다.
-- 예측: 170 / 실제: 1행 (167)
SELECT COUNT(*) AS customer_count
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
);

-- 주문한 적이 있는 고객: 바깥 행마다 안쪽에 짝이 있는지 봅니다.
-- 예측: 1행 / 실제: 1행 (188)
SELECT COUNT(*) AS customer_count
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);

-- 주문이 없는 고객: NOT EXISTS
-- 예측: 12 / 실제: 1행 (12)
SELECT COUNT(*) AS customer_count
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);

-- 같은 질문을 NOT IN으로. orders.customer_id에는 NULL이 없습니다.
-- 예측: 12 / 실제: 1행 (12)
SELECT COUNT(*) AS customer_count
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM orders
);

-- 같은 질문을 5장 LEFT JOIN으로
-- 예측: 12 / 실제: 1행 (12)
SELECT COUNT(*) AS customer_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- NOT IN 목록에 NULL이 하나 섞이면: 1은 참, NULL은 모름
-- 예측: 1, 1 / 실제: 1행 (1, NULL)
SELECT 101 NOT IN (102, 103) AS without_null,
       101 NOT IN (102, 103, NULL) AS with_null;

USE civic;

-- 여는 장면 고치기: NOT EXISTS는 행이 있는지만 봅니다.
-- 예측: 0보다 많음 / 실제: 15행
SELECT r.region_id,
       r.region_name
FROM regions r
WHERE r.region_level = '동'
  AND NOT EXISTS (
      SELECT 1
      FROM complaints c
      WHERE c.region_id = r.region_id
        AND c.channel = '방문'
        AND c.received_at >= '2026-11-01'
        AND c.received_at < '2026-12-01'
  );

-- 여는 장면 고치기: 또는 안쪽에서 NULL을 먼저 뺍니다.
-- 예측: 15행 / 실제: 15행
SELECT region_id,
       region_name
FROM regions
WHERE region_level = '동'
  AND region_id NOT IN (
      SELECT region_id
      FROM complaints
      WHERE channel = '방문'
        AND received_at >= '2026-11-01'
        AND received_at < '2026-12-01'
        AND region_id IS NOT NULL
  );

USE shop;

-- 테이블 자리: 인라인 뷰

-- 안쪽만: 주문별 상품 금액 합. 주문 한 건이 한 행입니다.
-- Workbench는 1,000행씩 쪽으로 나눠 보입니다(행 수는 아래에서 셉니다).
-- 예측: 2003행 / 실제: 2003행
SELECT order_id,
       SUM(quantity * unit_price) AS item_sum
FROM order_items
GROUP BY order_id;

-- 안쪽을 괄호로 싸서 FROM에 두면 행 수를 셀 수 있습니다.
-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS row_count
FROM (
    SELECT order_id,
           SUM(quantity * unit_price) AS item_sum
    FROM order_items
    GROUP BY order_id
) ol;

-- 주문별로 먼저 묶은 뒤 주문 표와 잇습니다. 행이 부풀지 않습니다.
-- 예측: 1803, 104072200, ? / 실제: 1행 (1803, 104072200, 104066200)
SELECT COUNT(*) AS order_count,
       SUM(o.total_amount) AS total_sales,
       SUM(ol.item_sum) AS item_sales
FROM orders o
INNER JOIN (
    SELECT order_id,
           SUM(quantity * unit_price) AS item_sum
    FROM order_items
    GROUP BY order_id
) ol ON ol.order_id = o.order_id
WHERE o.status = '완료';

-- 같은 쿼리를 WITH로: 안쪽을 앞으로 꺼내 이름을 붙입니다.
-- 예측: 1행 / 실제: 1행 (1803, 104072200, 104066200)
WITH order_lines AS (
    SELECT order_id,
           SUM(quantity * unit_price) AS item_sum
    FROM order_items
    GROUP BY order_id
)
SELECT COUNT(*) AS order_count,
       SUM(o.total_amount) AS total_sales,
       SUM(ol.item_sum) AS item_sales
FROM orders o
INNER JOIN order_lines ol ON ol.order_id = o.order_id
WHERE o.status = '완료';

-- 집합 연산: 10월 주문 고객과 11월 주문 고객
-- 10월 주문 370건, 11월 주문 519건(4장 따라 풀기)
-- 정렬은 맨 끝 ORDER BY 한 번으로 전체에 겁니다.

-- UNION: 둘을 합치고 겹친 행은 하나로
-- 예측: 370 + 519 / 실제: 185행
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
UNION
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
ORDER BY customer_id;

-- UNION ALL: 겹친 행도 그대로
-- 예측: 889행 / 실제: 889행
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
UNION ALL
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
ORDER BY customer_id;

-- INTERSECT: 두 달 모두 주문한 고객
-- 예측: 185행보다 적음 / 실제: 132행
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
INTERSECT
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
ORDER BY customer_id;

-- EXCEPT: 10월엔 주문했지만 11월엔 안 한 고객
-- 예측: 몇십 명 / 실제: 15행
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
EXCEPT
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
ORDER BY customer_id;

-- 순서를 바꾸면: 11월엔 주문했지만 10월엔 안 한 고객
-- 예측: 15행 / 실제: 38행
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
EXCEPT
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
ORDER BY customer_id;

-- FULL OUTER JOIN 흉내: 고객 쪽 짝 없는 행 + 주문 쪽 짝 없는 행
-- LEFT JOIN 2007행, RIGHT JOIN 2003행. 겹친 1995행은 UNION이 하나로.
-- 예측: 2007 + 2003 / 실제: 1행 (2015)
SELECT COUNT(*) AS row_count
FROM (
    SELECT c.customer_id, o.order_id
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    UNION
    SELECT c.customer_id, o.order_id
    FROM customers c
    RIGHT JOIN orders o ON o.customer_id = c.customer_id
) fo;

-- UNION ALL로 바꾸면 겹친 1995행이 두 번씩 남습니다.
-- 예측: 2015 / 실제: 1행 (4010)
SELECT COUNT(*) AS row_count
FROM (
    SELECT c.customer_id, o.order_id
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    UNION ALL
    SELECT c.customer_id, o.order_id
    FROM customers c
    RIGHT JOIN orders o ON o.customer_id = c.customer_id
) fo;

-- 짝 없는 행만 보기: 주문 없는 고객 12 + 고객 표에 없는 번호의 주문 8
-- 예측: 20행 / 실제: 20행
SELECT c.customer_id,
       o.customer_id AS order_customer,
       o.order_id
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
UNION ALL
SELECT c.customer_id,
       o.customer_id AS order_customer,
       o.order_id
FROM customers c
RIGHT JOIN orders o ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 따라 풀기: 완료 주문의 고객별 매출과 산 상품 줄 수를 한 줄에
-- 단계마다의 쿼리는 _steps/ 폴더에 있습니다.

-- 예측: 190행 / 실제: 190행
WITH line_counts AS (
    SELECT order_id,
           COUNT(*) AS line_count
    FROM order_items
    GROUP BY order_id
),
done_orders AS (
    SELECT o.customer_id,
           o.total_amount,
           lc.line_count
    FROM orders o
    INNER JOIN line_counts lc ON lc.order_id = o.order_id
    WHERE o.status = '완료'
)
SELECT customer_id,
       SUM(total_amount) AS total_sales,
       SUM(line_count) AS line_count
FROM done_orders
GROUP BY customer_id
ORDER BY total_sales DESC;

-- 검산: 마지막 SELECT만 바꿉니다. 매출 104072200(5장 219815200 아님),
-- 상품 줄 수 합 = 완료 주문에 붙은 주문상품 행 수(3124)
-- 예측: 1행 / 실제: 1행 (190, 104072200, 3124)
WITH line_counts AS (
    SELECT order_id,
           COUNT(*) AS line_count
    FROM order_items
    GROUP BY order_id
),
done_orders AS (
    SELECT o.customer_id,
           o.total_amount,
           lc.line_count
    FROM orders o
    INNER JOIN line_counts lc ON lc.order_id = o.order_id
    WHERE o.status = '완료'
),
customer_sales AS (
    SELECT customer_id,
           SUM(total_amount) AS total_sales,
           SUM(line_count) AS line_count
    FROM done_orders
    GROUP BY customer_id
)
SELECT COUNT(*) AS customer_count,
       SUM(total_sales) AS total_sales,
       SUM(line_count) AS line_count
FROM customer_sales;

-- WITH는 자기 자신을 부를 수도 있습니다(WITH RECURSIVE, 10장).
