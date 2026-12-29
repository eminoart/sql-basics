SET NAMES utf8mb4;
-- 2장 완성물: 조건 조회, NULL 찾기, 상위 N개
-- 쿼리마다 '예측 / 실제' 행 수를 적습니다. 예측은 실행 전에 적습니다.

USE shop;

-- WHERE는 체: 비교 연산

-- 예측: 141행 / 실제: 141행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status = '취소';

-- 예측: 59행 / 실제: 59행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status = '환불';

-- 완료 주문은 1,000행이 넘습니다. 상태 줄은 'OK, 1000 records
-- retrieved'이고 다음 쪽 버튼이 켜집니다(1,000행보다 많다는 뜻).
-- 그래서 검산으로 구합니다: 2,003 - 141 - 59 = 1,803 (4장에서 셉니다)
-- 예측: 1,803행 / 화면: 1000 + 다음 쪽 / 실제: 1,803행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status = '완료';

-- 완료가 아닌 주문은 141 + 59 입니다.
-- 예측: 200행 / 실제: 200행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status <> '완료';

-- 30만 원 이상인 주문
-- 예측: 몇 건 안 될 듯 / 실제: 3행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE total_amount >= 300000;

-- AND·OR·NOT과 괄호

-- 취소나 환불된 주문 가운데 카드로 낸 것
-- 예측: 200행보다 적음 / 실제: 106행
SELECT order_id, status, pay_method, total_amount
FROM orders
WHERE (status = '취소' OR status = '환불')
  AND pay_method = '카드';

-- NOT으로 '완료가 아닌' 주문
-- 예측: 200행 / 실제: 200행
SELECT order_id, status, total_amount
FROM orders
WHERE NOT status = '완료';

-- BETWEEN·IN·LIKE

-- 11월 완료 주문. order_date는 DATE라 11월 30일도 들어갑니다.
-- 예측: 464행 / 실제: 464행
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30';

-- IN으로 쓰면 OR를 괄호로 묶을 일이 없습니다.
-- 예측: 106행 / 실제: 106행
SELECT order_id, status, pay_method, total_amount
FROM orders
WHERE status IN ('취소', '환불')
  AND pay_method = '카드';

-- 이름에 '청소기'가 들어간 상품
-- 예측: 한두 개 / 실제: 1행
SELECT product_id, product_name, price
FROM products
WHERE product_name LIKE '%청소기%';

-- NULL은 '모름': IS NULL

-- 예측: 5행 / 실제: 5행
SELECT customer_id, name, grade
FROM customers
WHERE grade IS NULL;

-- 예측: 195행 / 실제: 195행
SELECT customer_id, name, grade
FROM customers
WHERE grade IS NOT NULL;

-- 3값 논리: 'VIP다' + 'VIP가 아니다' + '모름'
-- 예측: 몇 명 안 될 듯 / 실제: 12행
SELECT customer_id, name, grade
FROM customers
WHERE grade = 'VIP';

-- 예측: 200 - 12 = 188행 / 실제: 183행
SELECT customer_id, name, grade
FROM customers
WHERE grade <> 'VIP';

-- 12 + 183 + 5 = 200. 등급이 NULL인 5명은 위 두 결과
-- 어디에도 없습니다. NULL과 비교하면 참도 거짓도 아닌 '모름'입니다.
-- VIP가 아닌 고객을 빠짐없이 뽑으려면 NULL도 함께 묻습니다.
-- 예측: 188행 / 실제: 188행
SELECT customer_id, name, grade
FROM customers
WHERE grade <> 'VIP' OR grade IS NULL;

-- ORDER BY와 상위 N개

-- 금액이 가장 큰 주문 5건. 첫 행이 408,500원입니다.
-- 예측: 5행 / 실제: 5행
SELECT order_id, order_date, status, total_amount
FROM orders
ORDER BY total_amount DESC
LIMIT 5;

-- 여러 열로 정렬: 최근 날짜 먼저, 같은 날이면 금액 큰 순
-- 예측: 5행 / 실제: 5행
SELECT order_id, order_date, total_amount
FROM orders
ORDER BY order_date DESC, total_amount DESC
LIMIT 5;

-- NULL의 자리: MySQL은 오름차순에서 NULL을 맨 앞에 둡니다.
-- 예측: 7행 / 실제: 7행
SELECT customer_id, name, grade
FROM customers
ORDER BY grade, customer_id
LIMIT 7;

-- 따라 풀기: 11월에 완료된 주문 가운데 금액이 큰 5건

-- 예측: 5행 / 실제: 5행
SELECT order_id, order_date, total_amount
FROM orders
WHERE status = '완료'
  AND order_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY total_amount DESC
LIMIT 5;
