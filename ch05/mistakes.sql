SET NAMES utf8mb4;
-- 5장 자주 하는 실수: 4번은 오류, 나머지는 오류 없이 틀립니다.
USE shop;

-- 1. [오류 없이 틀림] 주문상품을 붙인 뒤 주문 금액을 더함.
-- 주문 한 건이 상품 줄 수만큼 되풀이됩니다.
-- 예측: 104072200 / 실제: 1행 (219815200)
SELECT SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- 2. [오류 없이 틀림] LEFT JOIN 뒤 WHERE에 오른쪽 표 조건.
-- 고객 200명을 다 보려 했는데 완료 주문이 없는 고객이 사라집니다.
-- 예측: 200행 / 실제: 187행
SELECT c.customer_id,
       COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = '완료'
GROUP BY c.customer_id
ORDER BY c.customer_id;

-- 고치기: 조건을 ON으로 옮기면 짝 없는 고객이 0건으로 남습니다.
-- 예측: 200행 / 실제: 200행
SELECT c.customer_id,
       COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
  AND o.status = '완료'
GROUP BY c.customer_id
ORDER BY c.customer_id;

-- 3. [오류 없이 틀림] INNER JOIN이 짝 없는 주문을 버림.
-- 고객 표에 없는 번호의 완료 주문 7건이 빠집니다.
-- 예측: 104072200 / 실제: 1행 (103507700)
SELECT SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = '완료';

-- 4. [오류] 두 표에 다 있는 열을 접두어 없이 씀.
-- 예측: 1995행 / 결과: 오류 1052
SELECT customer_id,
       o.order_id
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id;

-- 5. [오류 없이 틀림] ON을 빠뜨림. MySQL은 오류 없이
-- 모든 고객과 모든 주문을 짝짓습니다(200 × 2003).
-- 예측: 1995 / 실제: 1행 (400600)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN customers c;
