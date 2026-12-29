SET NAMES utf8mb4;
-- 5장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.
USE shop;

-- 문제 5-01. 고객 200명(주문 없는 12명), 주문 2003건(고객 표에
-- 없는 번호 8건)일 때 (1) 주문 INNER JOIN 고객
-- 예측: 1행 / 실제: 1행 (1995)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id;

-- (2) 고객 LEFT JOIN 주문
-- 예측: 1행 / 실제: 1행 (2007)
SELECT COUNT(*) AS row_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id;

-- (3) 주문 LEFT JOIN 고객
-- 예측: 1행 / 실제: 1행 (2003)
SELECT COUNT(*) AS row_count
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id;

-- 문제 5-02. 표준 조인 설명 확인
-- (가) LEFT OUTER JOIN과 LEFT JOIN은 같다: OUTER는 생략할 수 있습니다.
-- 예측: 1행 / 실제: 1행 (2007)
SELECT COUNT(*) AS row_count
FROM customers c
LEFT OUTER JOIN orders o ON o.customer_id = c.customer_id;

-- (나) LEFT JOIN 뒤 WHERE에 오른쪽 표 조건: INNER JOIN과 같아짐
-- 예측: 1행 / 실제: 1행 (1796)
SELECT COUNT(*) AS row_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = '완료';

-- (다) 같은 조건을 ON에 두면 짝 없는 고객이 남음
-- 1796 + 완료 주문이 없는 고객 13
-- 예측: 1행 / 실제: 1행 (1809)
SELECT COUNT(*) AS row_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
  AND o.status = '완료';

-- (라) NATURAL JOIN은 이름이 같은 열을 모두 골라 잇습니다.
-- customers와 orders에 같은 이름은 customer_id 하나라 (1)과 같습니다.
-- 예측: 1행 / 실제: 1행 (1995)
SELECT COUNT(*) AS row_count
FROM customers
NATURAL JOIN orders;
