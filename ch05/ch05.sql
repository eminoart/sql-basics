SET NAMES utf8mb4;
-- 5장 완성물: 테이블 잇기(INNER JOIN·LEFT JOIN), 짝 없는 행,
-- 1:N 부풀림, 셋 이상 잇기, 다온은행 잔액 다시 구하기
-- 쿼리마다 '예측 / 실제'를 적습니다. 예측은 실행 전에 적습니다.
-- 한 행만 나오는 쿼리는 괄호 안에 실제 값을 적었습니다.

USE shop;

-- 테이블을 나누는 이유

-- 주문이 가장 많은 67번 고객의 주문 수
-- 예측: 여러 건 / 실제: 1행 (40)
SELECT COUNT(*) AS order_count
FROM orders
WHERE customer_id = 67;

-- 같은 고객의 이름·등급은 고객 표에 한 번만 적혀 있습니다.
-- 예측: 1행 / 실제: 1행 (67, 김유아, VIP)
SELECT customer_id,
       name,
       grade
FROM customers
WHERE customer_id = 67;

-- INNER JOIN과 테이블 별칭

-- 잇기 전: 주문 표의 행 수
-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS row_count
FROM orders;

-- 주문에 고객 이름·등급을 붙입니다. 앞 5행만 봅니다.
-- 예측: 5행 / 실제: 5행
SELECT o.order_id,
       o.customer_id,
       c.name,
       c.grade,
       o.total_amount
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id
LIMIT 5;

-- 잇기 뒤: 행 수. 검산: 잇기 전 2003행 → 잇기 뒤 1995행
-- 예측: 2003 / 실제: 1행 (1995)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id;

-- 8행은 어디 갔을까요? 주문 표의 고객 번호를 큰 쪽부터 봅니다.
-- 고객 표의 번호는 1~200입니다.
-- 예측: 5행 / 실제: 5행
SELECT customer_id,
       COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
ORDER BY customer_id DESC
LIMIT 5;

-- LEFT JOIN과 짝 없는 행

-- 고객 표를 모두 남기고 주문을 붙입니다. 짝 없는 쪽은 NULL입니다.
-- 12번은 주문 1건, 13번은 4건, 14번은 주문이 없습니다.
-- 예측: 6행 / 실제: 6행
SELECT c.customer_id,
       c.name,
       o.order_id,
       o.total_amount
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE c.customer_id BETWEEN 12 AND 14
ORDER BY c.customer_id, o.order_id;

-- 잇기 뒤 행 수. 검산: 고객 200행 → 잇기 뒤 2007행
-- 예측: 200 / 실제: 1행 (2007)
SELECT COUNT(*) AS row_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id;

-- 짝 없는 행 찾기: 주문이 없는 고객
-- 예측: 12행 / 실제: 12행
SELECT c.customer_id,
       c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- 거꾸로: 고객 표에 없는 번호의 주문
-- 예측: 8행 / 실제: 8행
SELECT o.order_id,
       o.customer_id,
       o.status,
       o.total_amount
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;

-- 검산: 주문한 고객 수. 200 = 188 + 12, 191 = 188 + 3
-- 예측: 191 / 실제: 1행 (188)
SELECT COUNT(DISTINCT o.customer_id) AS customer_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id;

-- 고객을 붙이면 완료 매출이 줄어듭니다.
-- 검산: 완료 주문 1803행 → 잇기 뒤 1796행
-- 예측: 104072200 / 실제: 1행 (1796, 103507700)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = '완료';

-- 빠진 몫: 고객 표에 없는 번호의 완료 주문
-- 검산: 104072200 - 103507700 = 564500
-- 예측: 1행 / 실제: 1행 (7, 564500)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS total_sales
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
  AND o.status = '완료';

-- 주문 표를 모두 남기면 완료 매출이 그대로입니다.
-- 예측: 1행 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS total_sales
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = '완료';

-- 조인 뒤 행 수 세기: 1:N과 부풀림

-- 잇기 전: 완료 주문 수
-- 예측: 1803 / 실제: 1행 (1803)
SELECT COUNT(*) AS row_count
FROM orders
WHERE status = '완료';

-- 주문 10005번에 주문상품을 붙입니다. 상품이 세 줄입니다.
-- 예측: 1행 / 실제: 3행
SELECT o.order_id,
       o.total_amount,
       oi.product_id,
       oi.quantity,
       oi.unit_price
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = 10005
ORDER BY oi.order_item_id;

-- 잇기 뒤 행 수. 검산: 완료 주문 1803행 → 잇기 뒤 3124행
-- 예측: 1803 / 실제: 1행 (3124)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- 붙인 뒤 주문 금액을 더하면 두 배가 넘습니다.
-- 예측: 104072200 / 실제: 1행 (3124, 219815200)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- 주문 한 건이 몇 줄로 되풀이됐나: 줄이 많은 주문 5건
-- 예측: 5행 / 실제: 5행
SELECT o.order_id,
       COUNT(*) AS item_rows,
       o.total_amount
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료'
GROUP BY o.order_id, o.total_amount
ORDER BY item_rows DESC, o.order_id
LIMIT 5;

-- DISTINCT로 덮어도 맞지 않습니다(4장 자주 하는 실수).
-- 금액이 같은 다른 주문까지 한 번만 더해집니다.
-- 예측: 104072200 / 실제: 1행 (44150800)
SELECT SUM(DISTINCT o.total_amount) AS total_sales
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = '완료';

-- total_amount는 주문 표 한 행의 값입니다.
-- 주문상품이 필요 없으면 붙이지 않습니다.
-- 예측: 1행 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS row_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- 셋 이상 잇기

-- 주문–주문상품–상품: 상품 이름과 분류를 붙입니다. 앞 5행만.
-- 예측: 5행 / 실제: 5행
SELECT o.order_id,
       p.product_name,
       p.category,
       oi.quantity
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
WHERE o.status = '완료'
ORDER BY o.order_id, oi.order_item_id
LIMIT 5;

-- 검산: 주문상품 한 줄에 상품은 하나라 행 수가 그대로입니다.
-- 주문+주문상품 3124행 → 상품까지 3124행
-- 예측: 3124 / 실제: 1행 (3124)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
WHERE o.status = '완료';

-- 고객까지 넷을 이으면 고객 표에 없는 번호의 상품 줄이 빠집니다.
-- 검산: 3124행 → 3107행
-- 예측: 3124 / 실제: 1행 (3107)
SELECT COUNT(*) AS row_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
WHERE o.status = '완료';

-- 다온은행: 거래까지 붙였더니 잔액이 몇 배로
USE bank;

-- 지안의 첫 쿼리: 고객·계좌·거래를 다 잇고 고객별 잔액 합계
-- 예측: 286행 / 실제: 271행
SELECT c.customer_id,
       c.name,
       SUM(a.balance) AS total_balance
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
INNER JOIN transactions t ON t.account_id = a.account_id
GROUP BY c.customer_id, c.name
ORDER BY c.customer_id;

-- 같은 잇기로 잔액을 모두 더하면
-- 예측: 1행 / 실제: 1행 (13636208500)
SELECT SUM(a.balance) AS total_balance
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
INNER JOIN transactions t ON t.account_id = a.account_id;

-- 세린의 검산: 계좌 표만 더한 마감 잔액
-- 예측: 1행 / 실제: 1행 (536, 2604294400)
SELECT COUNT(*) AS account_count,
       SUM(balance) AS total_balance
FROM accounts;

-- 행 수 확인: 계좌 536행 → 셋을 이은 뒤 몇 행, 계좌·고객은 몇
-- 예측: 536 / 실제: 1행 (5068, 429, 271)
SELECT COUNT(*) AS row_count,
       COUNT(DISTINCT a.account_id) AS account_count,
       COUNT(DISTINCT c.customer_id) AS customer_count
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
INNER JOIN transactions t ON t.account_id = a.account_id;

-- 계좌마다 거래가 몇 줄인가: 고객 1~4번
-- 잔액이 거래 줄 수만큼 되풀이됩니다. 0줄이면 INNER JOIN에서 빠집니다.
-- 예측: 7행 / 실제: 7행
SELECT a.customer_id,
       a.account_id,
       a.balance,
       COUNT(t.txn_id) AS txn_rows
FROM accounts a
LEFT JOIN transactions t ON t.account_id = a.account_id
WHERE a.customer_id <= 4
GROUP BY a.customer_id, a.account_id, a.balance
ORDER BY a.account_id;

-- 빠진 몫: 거래가 없는 계좌
-- 예측: 1행 / 실제: 1행 (107, 1114140000)
SELECT COUNT(*) AS account_count,
       SUM(a.balance) AS total_balance
FROM accounts a
LEFT JOIN transactions t ON t.account_id = a.account_id
WHERE t.txn_id IS NULL;

-- 따라 풀기 완성: 거래 표를 빼고 고객·계좌만 잇습니다.
-- 예측: 286행 / 실제: 286행
SELECT c.customer_id,
       c.name,
       COUNT(*) AS account_count,
       SUM(a.balance) AS total_balance
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY c.customer_id;

-- 검산: 잇기 뒤 행 수와 합. 계좌 536행 → 잇기 뒤 536행
-- 예측: 1행 / 실제: 1행 (536, 286, 2604294400)
SELECT COUNT(*) AS row_count,
       COUNT(DISTINCT c.customer_id) AS customer_count,
       SUM(a.balance) AS total_balance
FROM customers c
INNER JOIN accounts a ON a.customer_id = c.customer_id;

-- 검산: 계좌가 없는 고객. 300 = 286 + 14
-- 예측: 1행 / 실제: 1행 (14)
SELECT COUNT(*) AS customer_count
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
WHERE a.account_id IS NULL;
