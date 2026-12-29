-- 12장 SQLD 실전 1회분: 결과 고르기·오류 고르기 문항 실행 파일
-- Oracle에서 8장 준비 파일을 먼저 넣은 뒤, 틀린 문항의 ■ 표시만
-- 찾아 실행합니다. 준비 파일은 FreeSQL이면 ../ch08/oracle_setup.sql,
-- dbfiddle Oracle 26ai면 ../ch08/oracle_setup_dbfiddle.sql 19칸입니다.
-- 작은 표는 WITH … FROM DUAL로 문장 안에서 만들어 새 테이블이
-- 필요 없습니다. 맨 끝 '표를 만드는 문항'(12-46~12-49)만 표를
-- 잠깐 만들고 지웁니다(FreeSQL은 로그인해야 됩니다).
-- 숫자는 축소판 기준입니다(1부 내 PC 데이터와 다릅니다).

-- ■ 12-05 식별자: 행 하나를 가려내는 더 줄일 수 없는 묶음
-- 묶음마다 '겹쳐서 남는 행 수'를 셉니다. 0이면 가려냅니다.
-- 예측: 1행 / 실제: 1행 (3, 1, 1, 1, 0, 0)
WITH harvests (player_id, plot_no, harvest_day, crop) AS (
    SELECT 7, 1, DATE '2026-11-01', '감자' FROM DUAL UNION ALL
    SELECT 7, 2, DATE '2026-11-01', '당근' FROM DUAL UNION ALL
    SELECT 7, 1, DATE '2026-11-03', '감자' FROM DUAL UNION ALL
    SELECT 9, 1, DATE '2026-11-01', '호박' FROM DUAL UNION ALL
    SELECT 9, 2, DATE '2026-11-02', '호박' FROM DUAL
)
SELECT COUNT(*) - COUNT(DISTINCT player_id) AS by_player,
       COUNT(*) - COUNT(DISTINCT player_id || '/' || plot_no)
           AS by_player_plot,
       COUNT(*) - COUNT(DISTINCT player_id || '/' || harvest_day)
           AS by_player_day,
       COUNT(*) - COUNT(DISTINCT plot_no || '/' || harvest_day)
           AS by_plot_day,
       COUNT(*) - COUNT(DISTINCT player_id || '/' || plot_no
                        || '/' || harvest_day) AS by_three,
       COUNT(*) - COUNT(DISTINCT player_id || '/' || plot_no
                        || '/' || harvest_day || '/' || crop)
           AS by_four
FROM harvests;

-- ■ 12-09 Null 속성의 이해: 금리 평균 세 가지
-- 예측: 1행 / 실제: 1행 (2.5, 1.25, 1.25)
WITH rates (account_no, interest_rate) AS (
    SELECT 'A', 3 FROM DUAL UNION ALL
    SELECT 'B', NULL FROM DUAL UNION ALL
    SELECT 'C', 2 FROM DUAL UNION ALL
    SELECT 'D', NULL FROM DUAL
)
SELECT AVG(interest_rate) AS avg_rate,
       AVG(NVL(interest_rate, 0)) AS avg_nvl,
       SUM(interest_rate) / COUNT(*) AS sum_div_all
FROM rates;

-- ■ 12-12 SELECT 문: DISTINCT와 NULL
-- (가)
-- 예측: 4행 / 실제: 4행
WITH logins (player_id, device) AS (
    SELECT 7, '폰' FROM DUAL UNION ALL
    SELECT 7, '폰' FROM DUAL UNION ALL
    SELECT 7, NULL FROM DUAL UNION ALL
    SELECT 7, NULL FROM DUAL UNION ALL
    SELECT 9, '태블릿' FROM DUAL UNION ALL
    SELECT 9, '폰' FROM DUAL
)
SELECT DISTINCT player_id, device
FROM logins;

-- (나)
-- 예측: 1행 / 실제: 1행 (2)
WITH logins (player_id, device) AS (
    SELECT 7, '폰' FROM DUAL UNION ALL
    SELECT 7, '폰' FROM DUAL UNION ALL
    SELECT 7, NULL FROM DUAL UNION ALL
    SELECT 7, NULL FROM DUAL UNION ALL
    SELECT 9, '태블릿' FROM DUAL UNION ALL
    SELECT 9, '폰' FROM DUAL
)
SELECT COUNT(DISTINCT device) AS device_kinds
FROM logins;

-- ■ 12-13 SELECT 문: 오류가 나는 것
-- ①
-- 예측: 40행 / 실제: 40행
SELECT product_name AS "상품 이름"
FROM products;

-- ②
-- 예측: 40행 / 실제: 40행
SELECT price * 2 AS double_price
FROM products
ORDER BY double_price;

-- ③
-- 예측: 40행 / 실제: 40행
SELECT p.product_name
FROM products p;

-- ④
-- 결과: 오류 ORA-00904
SELECT price * 2 AS double_price
FROM products
WHERE double_price > 50000;

-- ■ 12-14 함수: 글자 함수와 빈 문자열
-- 예측: 1행 / 실제: 1행 (농장, 2, 씨앗, NULL)
SELECT SUBSTR('별빛농장-2026', 3, 2) AS r1,
       LENGTH(TRIM('  씨앗  ')) AS r2,
       '씨앗' || NULL AS r3,
       LENGTH('') AS r4
FROM DUAL;

-- ■ 12-15 함수: 음수의 반올림·버림·올림·내림
-- 예측: 1행 / 실제: 1행 (-3, -2, -2, -3)
SELECT ROUND(-2.5) AS r1,
       TRUNC(-2.5) AS r2,
       CEIL(-2.5) AS r3,
       FLOOR(-2.5) AS r4
FROM DUAL;

-- ■ 12-16 함수: 날짜 계산(해지한 계좌 10078)
-- 예측: 1행 / 실제: 1행 (155, 2025-07-10, 01:00)
SELECT closed_date - opened_date AS days_open,
       TO_CHAR(opened_date + 7, 'YYYY-MM-DD') AS week_later,
       TO_CHAR(opened_date + 1 / 24, 'HH24:MI') AS hour_later
FROM accounts
WHERE account_id = 10078;

-- ■ 12-17 함수: NULLIF·NVL과 등급 NULL
-- 예측: 1행 / 실제: 1행 (23, 14)
SELECT COUNT(NULLIF(grade, '실버')) AS not_silver,
       SUM(CASE WHEN NVL(grade, '일반') = '일반'
                THEN 1 ELSE 0 END) AS basic_count
FROM customers;

-- ■ 12-18 함수: CASE는 처음 맞는 WHEN에서 멈춥니다
-- 예측: 2행 / 실제: 2행
SELECT CASE WHEN price >= 30000 THEN '중'
            WHEN price >= 50000 THEN '고'
            ELSE '저'
       END AS price_band,
       COUNT(*) AS product_count
FROM products
GROUP BY CASE WHEN price >= 30000 THEN '중'
              WHEN price >= 50000 THEN '고'
              ELSE '저'
         END
ORDER BY price_band;

-- ■ 12-19 WHERE 절: 같지 않음과 NULL
-- (가)
-- 예측: 1행 / 실제: 1행 (6)
SELECT COUNT(*) AS row_count
FROM orders
WHERE coupon_code <> 'WELCOME10';

-- (나)
-- 예측: 1행 / 실제: 1행 (0)
SELECT COUNT(*) AS row_count
FROM orders
WHERE coupon_code NOT IN ('WELCOME10', NULL);

-- ■ 12-20 WHERE 절: LIKE의 _와 %
-- (가)
-- 예측: 1행 / 실제: 1행 (3)
WITH codes (code) AS (
    SELECT 'NOV11' FROM DUAL UNION ALL
    SELECT 'NOV_11' FROM DUAL UNION ALL
    SELECT 'NOVX11' FROM DUAL UNION ALL
    SELECT 'NOV1' FROM DUAL UNION ALL
    SELECT 'N0V11' FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM codes
WHERE code LIKE 'NOV_1%';

-- (나)
-- 예측: 1행 / 실제: 1행 (4)
WITH codes (code) AS (
    SELECT 'NOV11' FROM DUAL UNION ALL
    SELECT 'NOV_11' FROM DUAL UNION ALL
    SELECT 'NOVX11' FROM DUAL UNION ALL
    SELECT 'NOV1' FROM DUAL UNION ALL
    SELECT 'N0V11' FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM codes
WHERE code LIKE 'NOV%1';

-- ■ 12-21 WHERE 절: AND가 OR보다 먼저
-- 예측: 1행 / 실제: 1행 (10)
SELECT COUNT(*) AS row_count
FROM products
WHERE category = '도서'
   OR category = '식품'
  AND price >= 20000;

-- 해설 확인: 괄호로 묶으면(2만 원 이상 도서·식품)
-- 예측: 1행 / 실제: 1행 (3)
SELECT COUNT(*) AS row_count
FROM products
WHERE (category = '도서' OR category = '식품')
  AND price >= 20000;

-- ■ 12-22 GROUP BY, HAVING 절: 같지 않음으로 거른 뒤 그룹 조건
-- 예측: 1행 / 실제: 1행 (경기, 2)
WITH members (customer_id, city, grade) AS (
    SELECT 1, '경기', '실버' FROM DUAL UNION ALL
    SELECT 2, '경기', 'VIP' FROM DUAL UNION ALL
    SELECT 3, '경기', '일반' FROM DUAL UNION ALL
    SELECT 4, '서울', '골드' FROM DUAL UNION ALL
    SELECT 5, '서울', NULL FROM DUAL UNION ALL
    SELECT 6, '서울', '일반' FROM DUAL
)
SELECT city,
       COUNT(*) AS member_count
FROM members
WHERE grade <> '일반'
GROUP BY city
HAVING COUNT(*) >= 2
ORDER BY city;

-- ■ 12-23 GROUP BY, HAVING 절: Oracle에서 오류가 나는 것
-- ①
-- 결과: 오류 ORA-00937
SELECT category, MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;

-- ②
-- 예측: 1행 / 실제: 1행 (32925)
SELECT MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;

-- ③
-- 예측: 1행 / 실제: 1행 (40)
SELECT COUNT(*) AS product_count
FROM products
HAVING COUNT(*) > 10;

-- ④
-- 예측: 2행 / 실제: 2행
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category
HAVING MAX(price) > 50000;

-- ■ 12-24 GROUP BY, HAVING 절: 맞는 행이 없을 때 집계
-- (가)
-- 예측: 1행 / 실제: 1행 (0, NULL)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품';

-- (나)
-- 예측: 0행 / 실제: 0행
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품'
GROUP BY status;

-- ■ 12-25 ORDER BY 절: 내림차순과 NULL
-- 예측: 3행 / 실제: 3행
SELECT account_id, interest_rate
FROM accounts
ORDER BY interest_rate DESC, account_id
FETCH FIRST 3 ROWS ONLY;

-- ■ 12-26 ORDER BY 절: 오류가 나는 것
-- ①
-- 예측: 5행 / 실제: 5행
SELECT category, COUNT(*) AS cnt
FROM products
GROUP BY category
ORDER BY cnt;

-- ②
-- 예측: 5행 / 실제: 5행
SELECT category, COUNT(*)
FROM products
GROUP BY category
ORDER BY 2 DESC;

-- ③
-- 예측: 40행 / 실제: 40행
SELECT product_name
FROM products
ORDER BY price;

-- ④
-- 결과: 오류 ORA-00979
SELECT category, COUNT(*)
FROM products
GROUP BY category
ORDER BY price;

-- ■ 12-27 조인: 범위로 잇는 조인(비등가 조인)
-- 예측: 1행 / 실제: 1행 (39)
WITH bands (band, low_price, high_price) AS (
    SELECT '저', 0, 19999 FROM DUAL UNION ALL
    SELECT '중', 20000, 39999 FROM DUAL UNION ALL
    SELECT '고', 40000, 59999 FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM products p
INNER JOIN bands b
        ON p.price BETWEEN b.low_price AND b.high_price;

-- ■ 12-28 조인: 1:N으로 이은 뒤 합계
-- 예측: 1행 / 실제: 1행 (4, 516800)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS amount_sum
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = 10021;

-- ■ 12-29 표준 조인: ON에 둔 조건과 FULL OUTER JOIN
-- (가)
-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(*) AS row_count
FROM branches b
LEFT OUTER JOIN accounts a
             ON a.branch_id = b.branch_id
            AND a.product_type = '예금';

-- (나)
-- 예측: 1행 / 실제: 1행 (17)
SELECT COUNT(*) AS row_count
FROM branches b
FULL OUTER JOIN accounts a
             ON a.branch_id = b.branch_id;

-- ■ 12-30 표준 조인: 오류가 나는 것
-- ①
-- 예측: 1행 / 실제: 1행 (112)
SELECT COUNT(*) AS row_count
FROM branches
CROSS JOIN accounts;

-- ②
-- 결과: 오류 ORA-03048
SELECT b.branch_name, a.account_id
FROM branches b
CROSS JOIN accounts a ON a.branch_id = b.branch_id;

-- ③
-- 예측: 14행 / 실제: 14행
SELECT branch_name, account_id
FROM branches
INNER JOIN accounts USING (branch_id);

-- ④
-- 예측: 17행 / 실제: 17행
SELECT b.branch_name, a.account_id
FROM branches b
LEFT OUTER JOIN accounts a ON a.branch_id = b.branch_id;

-- ■ 12-31 서브쿼리: 자기 분류 평균보다 비싼 아이템(상관 서브쿼리)
-- (가)
-- 예측: 1행 / 실제: 1행 (2)
WITH items (item_name, category, price) AS (
    SELECT '당근 씨앗', '씨앗', 100 FROM DUAL UNION ALL
    SELECT '감자 씨앗', '씨앗', 300 FROM DUAL UNION ALL
    SELECT '기본 비료', '비료', 1000 FROM DUAL UNION ALL
    SELECT '고급 비료', '비료', 2000 FROM DUAL UNION ALL
    SELECT '특급 비료', '비료', 3000 FROM DUAL UNION ALL
    SELECT '황금 물뿌리개', '도구', 5000 FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM items i
WHERE i.price > (SELECT AVG(s.price)
                 FROM items s
                 WHERE s.category = i.category);

-- (나) 분류를 잇지 않으면(전체 평균)
-- 예측: 1행 / 실제: 1행 (3)
WITH items (item_name, category, price) AS (
    SELECT '당근 씨앗', '씨앗', 100 FROM DUAL UNION ALL
    SELECT '감자 씨앗', '씨앗', 300 FROM DUAL UNION ALL
    SELECT '기본 비료', '비료', 1000 FROM DUAL UNION ALL
    SELECT '고급 비료', '비료', 2000 FROM DUAL UNION ALL
    SELECT '특급 비료', '비료', 3000 FROM DUAL UNION ALL
    SELECT '황금 물뿌리개', '도구', 5000 FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM items i
WHERE i.price > (SELECT AVG(s.price)
                 FROM items s);

-- ■ 12-32 서브쿼리: 오류가 나는 것
-- ①
-- 예측: 1행 / 실제: 1행 (무선 핸디 청소기)
SELECT product_name
FROM products
WHERE price = (SELECT MAX(price) FROM products);

-- ②
-- 예측: 6행 / 실제: 6행
SELECT product_name
FROM products
WHERE price IN (SELECT MAX(price)
                FROM products
                GROUP BY category);

-- ③
-- 결과: 오류 ORA-01427
SELECT product_name
FROM products
WHERE price = (SELECT MAX(price)
               FROM products
               GROUP BY category);

-- ④
-- 예측: 17행 / 실제: 17행
SELECT product_name
FROM products
WHERE price > ALL (SELECT price
                   FROM products
                   WHERE category = '도서');

-- ■ 12-33 집합 연산자: 중복과 NULL
-- (가) MINUS
-- 예측: 2행 / 실제: 2행
WITH oct (coupon_code) AS (
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'VIPONLY' FROM DUAL
),
nov (coupon_code) AS (
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'NOV11' FROM DUAL
)
SELECT coupon_code FROM oct
MINUS
SELECT coupon_code FROM nov;

-- (나) INTERSECT
-- 예측: 2행 / 실제: 2행
WITH oct (coupon_code) AS (
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'VIPONLY' FROM DUAL
),
nov (coupon_code) AS (
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'NOV11' FROM DUAL
)
SELECT coupon_code FROM oct
INTERSECT
SELECT coupon_code FROM nov;

-- (다) UNION ALL
-- 예측: 8행 / 실제: 8행
WITH oct (coupon_code) AS (
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'WELCOME10' FROM DUAL UNION ALL
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'VIPONLY' FROM DUAL
),
nov (coupon_code) AS (
    SELECT 'FALL2026' FROM DUAL UNION ALL
    SELECT NULL FROM DUAL UNION ALL
    SELECT 'NOV11' FROM DUAL
)
SELECT coupon_code FROM oct
UNION ALL
SELECT coupon_code FROM nov;

-- ■ 12-34 집합 연산자: 오류가 나는 것
-- ①
-- 예측: 42행 / 실제: 42행
SELECT customer_id FROM customers
UNION
SELECT customer_id FROM orders
ORDER BY customer_id;

-- ②
-- 예측: 10행 / 실제: 10행
SELECT city AS place FROM customers
UNION
SELECT region FROM branches
ORDER BY place;

-- ③
-- 예측: 4행 / 실제: 4행
SELECT customer_id FROM customers
MINUS
SELECT customer_id FROM orders;

-- ④
-- 결과: 오류 ORA-01789
SELECT customer_id, name FROM customers
UNION
SELECT customer_id FROM orders;

-- ■ 12-35 그룹 함수: ROLLUP이 만드는 행 수
-- 예측: 1행 / 실제: 1행 (10)
SELECT COUNT(*) AS row_count
FROM (SELECT pay_method, status, COUNT(*) AS order_count
      FROM orders
      GROUP BY ROLLUP (pay_method, status));

-- 해설 확인: CUBE였다면
-- 예측: 1행 / 실제: 1행 (13)
SELECT COUNT(*) AS row_count
FROM (SELECT pay_method, status, COUNT(*) AS order_count
      FROM orders
      GROUP BY CUBE (pay_method, status));

-- ■ 12-36 그룹 함수: CUBE와 GROUPING SETS의 행 수
-- (가)
-- 예측: 1행 / 실제: 1행 (14)
SELECT COUNT(*) AS row_count
FROM (SELECT b.region, a.product_type, COUNT(*) AS account_count
      FROM accounts a
      INNER JOIN branches b ON b.branch_id = a.branch_id
      GROUP BY CUBE (b.region, a.product_type));

-- (나)
-- 예측: 1행 / 실제: 1행 (7)
SELECT COUNT(*) AS row_count
FROM (SELECT b.region, a.product_type, COUNT(*) AS account_count
      FROM accounts a
      INNER JOIN branches b ON b.branch_id = a.branch_id
      GROUP BY GROUPING SETS (b.region, a.product_type));

-- 해설 확인: 총계 ()까지 넣으면
-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(*) AS row_count
FROM (SELECT b.region, a.product_type, COUNT(*) AS account_count
      FROM accounts a
      INNER JOIN branches b ON b.branch_id = a.branch_id
      GROUP BY GROUPING SETS (b.region, a.product_type, ()));

-- ■ 12-37 윈도우 함수: ORDER BY만 쓴 누적 합과 같은 날
-- 예측: 4행 / 실제: 4행
WITH sales (sale_day, amount) AS (
    SELECT DATE '2026-11-01', 1000 FROM DUAL UNION ALL
    SELECT DATE '2026-11-02', 500 FROM DUAL UNION ALL
    SELECT DATE '2026-11-02', 300 FROM DUAL UNION ALL
    SELECT DATE '2026-11-03', 200 FROM DUAL
)
SELECT sale_day,
       amount,
       SUM(amount) OVER (ORDER BY sale_day) AS running_sum
FROM sales
ORDER BY sale_day, amount DESC;

-- 해설 확인: 한 줄씩 더하려면 같은 날 안의 순서(amount DESC)까지
-- OVER의 ORDER BY에 적고 ROWS. 순서 열이 없으면 같은 날 두 행을
-- 더하는 차례가 정해지지 않습니다(Oracle 문서: nondeterministic).
-- 예측: 4행 / 실제: 4행
WITH sales (sale_day, amount) AS (
    SELECT DATE '2026-11-01', 1000 FROM DUAL UNION ALL
    SELECT DATE '2026-11-02', 500 FROM DUAL UNION ALL
    SELECT DATE '2026-11-02', 300 FROM DUAL UNION ALL
    SELECT DATE '2026-11-03', 200 FROM DUAL
)
SELECT sale_day,
       amount,
       SUM(amount) OVER (ORDER BY sale_day, amount DESC
                         ROWS BETWEEN UNBOUNDED PRECEDING
                                  AND CURRENT ROW) AS running_sum
FROM sales
ORDER BY sale_day, amount DESC;

-- ■ 12-38 윈도우 함수: LAG로 앞 거래와 잔액 차이
-- 예측: 4행 / 실제: 4행
SELECT txn_id,
       balance_after,
       balance_after - LAG(balance_after)
           OVER (ORDER BY txn_at) AS diff
FROM transactions
WHERE account_id = 10017
ORDER BY txn_at;

-- ■ 12-39 Top N 쿼리: ONLY, WITH TIES, ROWNUM(주문 43건)
-- (가)
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount
FETCH FIRST 3 ROWS ONLY;

-- (나)
-- 예측: 4행 / 실제: 4행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount
FETCH FIRST 3 ROWS WITH TIES;

-- (다) ROWNUM은 15,800원 조건을 통과한 행에만 매겨집니다.
-- 예측: 2행 / 실제: 2행
SELECT order_id, total_amount
FROM (SELECT order_id, total_amount
      FROM orders
      ORDER BY total_amount)
WHERE ROWNUM <= 3
  AND total_amount = 15800;

-- ■ 12-40 계층형 질의와 셀프 조인: PRIOR의 방향
-- (가)
-- 예측: 7행 / 실제: 7행
SELECT LEVEL, region_name
FROM regions
START WITH region_id = 20
CONNECT BY PRIOR region_id = parent_id;

-- (나)
-- 예측: 3행 / 실제: 3행
SELECT LEVEL, region_name
FROM regions
START WITH region_id = 203
CONNECT BY region_id = PRIOR parent_id;

-- ■ 12-41 계층형 질의와 셀프 조인: 셀프 조인, CONNECT BY 조건
-- (가)
-- 예측: 1행 / 실제: 1행 (28)
SELECT COUNT(*) AS row_count
FROM regions c
INNER JOIN regions p ON p.region_id = c.parent_id;

-- (나)
-- 예측: 1행 / 실제: 1행 (1)
SELECT COUNT(*) AS row_count
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
       AND region_level <> '구';

-- 해설 확인: (가)를 LEFT JOIN으로
-- 예측: 1행 / 실제: 1행 (29)
SELECT COUNT(*) AS row_count
FROM regions c
LEFT OUTER JOIN regions p ON p.region_id = c.parent_id;

-- 해설 확인: (나)의 조건을 WHERE로 옮기면
-- 예측: 1행 / 실제: 1행 (25)
SELECT COUNT(*) AS row_count
FROM regions
WHERE region_level <> '구'
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id;

-- ■ 12-42 PIVOT 절과 UNPIVOT절: 남은 열이 행을 나눕니다
-- (가)
-- 예측: 6행 / 실제: 6행
SELECT *
FROM (SELECT region_id, year, population
      FROM population
      WHERE region_id BETWEEN 201 AND 206)
PIVOT (SUM(population) FOR year IN (2024, 2025, 2026))
ORDER BY region_id;

-- (나)
-- 예측: 18행 / 실제: 18행
SELECT *
FROM (SELECT region_id, year, population, households
      FROM population
      WHERE region_id BETWEEN 201 AND 206)
PIVOT (SUM(population) FOR year IN (2024, 2025, 2026))
ORDER BY region_id, households;

-- ■ 12-43 PIVOT 절과 UNPIVOT절: UNPIVOT과 NULL
-- (가)
-- 예측: 4행 / 실제: 4행
WITH crops (player_id, spring, summer, fall) AS (
    SELECT 7, 3, NULL, 5 FROM DUAL UNION ALL
    SELECT 9, NULL, 2, 4 FROM DUAL
)
SELECT player_id, season, harvest
FROM crops
UNPIVOT (harvest FOR season IN (spring, summer, fall))
ORDER BY player_id, season;

-- (나)
-- 예측: 6행 / 실제: 6행
WITH crops (player_id, spring, summer, fall) AS (
    SELECT 7, 3, NULL, 5 FROM DUAL UNION ALL
    SELECT 9, NULL, 2, 4 FROM DUAL
)
SELECT player_id, season, harvest
FROM crops
UNPIVOT INCLUDE NULLS
    (harvest FOR season IN (spring, summer, fall))
ORDER BY player_id, season;

-- ■ 12-44 정규 표현식: REGEXP_SUBSTR·REGEXP_COUNT·REGEXP_REPLACE
-- 예측: 1행 / 실제: 1행 (NOV, 2, FALL-NOV)
SELECT REGEXP_SUBSTR('FALL2026-NOV11', '[A-Z]+', 1, 2) AS r1,
       REGEXP_COUNT('FALL2026-NOV11', '[0-9]+') AS r2,
       REGEXP_REPLACE('FALL2026-NOV11', '[0-9]', '') AS r3
FROM DUAL;

-- ============================================================
-- 표를 만드는 문항(12-46~12-49)
-- 트랜잭션·제약조건은 표가 있어야 확인됩니다. ■ 묶음마다 표를 새로
-- 만들고 끝에서 지웁니다. 묶음 안 문장을 위에서부터 차례로 실행합니다.
-- 첫 DROP은 앞서 지우지 못한 표가 있을 때를 위한 것입니다.
-- ============================================================

-- ■ 12-46 DML: MERGE
-- 예측: 0행 / 실제: 0행
DROP TABLE IF EXISTS exam_cart;

-- 예측: 0행 / 실제: 0행
CREATE TABLE exam_cart (
  product_id  NUMBER(10)  PRIMARY KEY,
  quantity    NUMBER(5)   NOT NULL
);

-- 예측: 2행 / 실제: 2행
INSERT INTO exam_cart (product_id, quantity)
SELECT 101, 1 FROM DUAL UNION ALL
SELECT 110, 2 FROM DUAL;

-- 예측: 2행 / 실제: 2행
MERGE INTO exam_cart c
USING (SELECT 110 AS product_id, 3 AS quantity FROM DUAL
       UNION ALL
       SELECT 125, 1 FROM DUAL) s
   ON (c.product_id = s.product_id)
 WHEN MATCHED THEN
      UPDATE SET c.quantity = c.quantity + s.quantity
 WHEN NOT MATCHED THEN
      INSERT (product_id, quantity)
      VALUES (s.product_id, s.quantity);

-- 예측: 1행 / 실제: 1행 (3, 7)
SELECT COUNT(*) AS row_count,
       SUM(quantity) AS quantity_sum
FROM exam_cart;

-- 예측: 0행 / 실제: 0행
DROP TABLE exam_cart;

-- ■ 12-47 TCL: SAVEPOINT와 ROLLBACK TO
-- 예측: 0행 / 실제: 0행
DROP TABLE IF EXISTS exam_tcl;

-- 예측: 0행 / 실제: 0행
CREATE TABLE exam_tcl (n NUMBER(5));

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_tcl VALUES (1);

-- 예측: 0행 / 실제: 0행
SAVEPOINT sp_a;

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_tcl VALUES (2);

-- 예측: 0행 / 실제: 0행
SAVEPOINT sp_b;

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_tcl VALUES (3);

-- 예측: 0행 / 실제: 0행
ROLLBACK TO SAVEPOINT sp_a;

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_tcl VALUES (4);

-- 예측: 0행 / 실제: 0행
COMMIT;

-- 예측: 1행 / 실제: 1행 (2, 5)
SELECT COUNT(*) AS row_count,
       SUM(n) AS n_sum
FROM exam_tcl;

-- 예측: 0행 / 실제: 0행
DROP TABLE exam_tcl;

-- ■ 12-48 TCL: DDL을 실행한 뒤 ROLLBACK
-- 예측: 0행 / 실제: 0행
DROP TABLE IF EXISTS exam_ddl;

-- 예측: 0행 / 실제: 0행
DROP TABLE IF EXISTS exam_tmp;

-- 예측: 0행 / 실제: 0행
CREATE TABLE exam_ddl (n NUMBER(5));

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_ddl VALUES (10);

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_ddl VALUES (20);

-- 예측: 0행 / 실제: 0행
CREATE TABLE exam_tmp (x NUMBER(5));

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_ddl VALUES (30);

-- 예측: 0행 / 실제: 0행
ROLLBACK;

-- 예측: 1행 / 실제: 1행 (2, 30)
SELECT COUNT(*) AS row_count,
       SUM(n) AS n_sum
FROM exam_ddl;

-- 예측: 0행 / 실제: 0행
DROP TABLE exam_ddl;

-- 예측: 0행 / 실제: 0행
DROP TABLE exam_tmp;

-- ■ 12-49 DDL: 제약조건과 NULL(①부터 차례로 실행)
-- 예측: 0행 / 실제: 0행
DROP TABLE IF EXISTS exam_member;

-- 예측: 0행 / 실제: 0행
CREATE TABLE exam_member (
  member_id  NUMBER(5)          PRIMARY KEY,
  nickname   VARCHAR2(10 CHAR)  UNIQUE,
  age        NUMBER(3)          CHECK (age >= 14)
);

-- 예측: 1행 / 실제: 1행
INSERT INTO exam_member VALUES (1, '토끼', 20);

-- ①
-- 예측: 1행 / 실제: 1행
INSERT INTO exam_member VALUES (2, NULL, 30);

-- ②
-- 예측: 1행 / 실제: 1행
INSERT INTO exam_member VALUES (3, NULL, NULL);

-- ③
-- 예측: 1행 / 실제: 1행
INSERT INTO exam_member VALUES (4, '곰', 14);

-- ④
-- 결과: 오류 ORA-01400
INSERT INTO exam_member VALUES (NULL, '여우', 15);

-- 예측: 1행 / 실제: 1행 (4)
SELECT COUNT(*) AS row_count
FROM exam_member;

-- 예측: 0행 / 실제: 0행
DROP TABLE exam_member;
