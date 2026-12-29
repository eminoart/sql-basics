SET NAMES utf8mb4;
-- 1장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행합니다)
USE shop;

-- FROM 없는 SELECT. MySQL은 둘 다 됩니다.
-- 결과: 1행
SELECT 1 + 1;

-- 결과: 1행
SELECT 1 + 1 FROM DUAL;

-- 문자 값은 작은따옴표로 씁니다.
-- MySQL은 큰따옴표도 문자로 받지만, Oracle에서는 이름이 됩니다.
-- 결과: 1행
SELECT '서울', "서울";

-- 공백 있는 별칭: MySQL은 백틱(`)이나 큰따옴표로 감쌉니다.
-- 책은 별칭에 공백을 쓰지 않습니다.
-- 결과: 3행
SELECT order_id, total_amount AS `주문 금액`
FROM orders
LIMIT 3;

-- 결과: 3행
SELECT order_id, total_amount AS "주문 금액"
FROM orders
LIMIT 3;
