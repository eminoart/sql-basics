SET NAMES utf8mb4;
-- 5장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행합니다)
USE shop;

-- 테이블 별칭의 AS: MySQL은 받고 Oracle은 오류(ORA-03048)입니다.
-- 이 책은 두 방언이 같도록 FROM orders o처럼 AS 없이 씁니다.
-- 예측: 1995 / 실제: 1행 (1995)
SELECT COUNT(*) AS row_count
FROM orders AS o
INNER JOIN customers AS c ON c.customer_id = o.customer_id;

-- 양쪽 짝 없는 행까지 다: MySQL 8.4 문법에는 FULL OUTER JOIN이
-- 없습니다(6장 UNION으로 흉내). 되면 1995 + 12 + 8 = 2015행.
-- 예측: 오류 / 결과: 오류 1064
SELECT COUNT(*) AS row_count
FROM customers c
FULL OUTER JOIN orders o ON o.customer_id = c.customer_id;

-- 함정: 별칭 없이 FULL JOIN이라 쓰면 FULL이 customers의 별칭으로
-- 읽혀 INNER JOIN처럼 실행됩니다. 오류 없이 경고 4119만 남습니다.
-- 예측: 2015 / 실제: 1행 (1995)
SELECT COUNT(*) AS row_count
FROM customers
FULL JOIN orders USING (customer_id);

-- 옛 외부 조인 표기 (+): Oracle만 받습니다. MySQL은 문법 오류입니다.
-- Oracle: WHERE o.customer_id(+) = c.customer_id
-- 예측: 오류 / 결과: 오류 1064
SELECT COUNT(*) AS row_count
FROM customers c, orders o
WHERE o.customer_id(+) = c.customer_id;
