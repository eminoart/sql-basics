SET NAMES utf8mb4;
-- 1장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행해요)
USE shop;

-- FROM 없는 SELECT. MySQL은 둘 다 돼요.
-- 결과: 1행
SELECT 1 + 1;

-- 결과: 1행
SELECT 1 + 1 FROM DUAL;

-- 문자 값은 작은따옴표로 써요.
-- MySQL은 큰따옴표도 문자로 받지만, Oracle에서는 이름이 돼요.
-- 결과: 1행
SELECT '서울', "서울";

-- 공백 있는 별칭: MySQL은 백틱(`)이나 큰따옴표로 감싸요.
-- 책은 별칭에 공백을 쓰지 않아요.
-- 결과: 3행
SELECT order_id, total_amount AS `주문 금액`
FROM orders
LIMIT 3;

-- 결과: 3행
SELECT order_id, total_amount AS "주문 금액"
FROM orders
LIMIT 3;
