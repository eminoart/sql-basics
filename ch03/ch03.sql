SET NAMES utf8mb4;
-- 3장 완성물: 값 다듬기, 날짜 꺼내기, NULL 바꾸기, CASE 구간,
-- 별빛농장 11월 접속 범위와 시간대
-- 쿼리마다 '예측 / 실제' 행 수를 적습니다. 예측은 실행 전에 적습니다.

USE shop;

-- 글자와 숫자 다듬기

-- 공백만 든 칸(' ')은 빈 문자열('')과 다른 값입니다.
-- TRIM으로 앞뒤 공백을 지우면 같아집니다.
-- 1이 참, 0이 거짓입니다(Workbench 화면은 true/false).
-- 예측: 1행 / 실제: 1행
SELECT ' ' = '' AS is_same,
       TRIM(' ') = '' AS is_same_after_trim;

-- 성만 꺼내고, 이름 뒤에 '님'을 붙입니다.
-- 예측: 5행 / 실제: 5행
SELECT customer_id,
       name,
       SUBSTRING(name, 1, 1) AS family_name,
       CONCAT(name, '님') AS greeting
FROM customers
ORDER BY customer_id
LIMIT 5;

-- 글자 수는 CHAR_LENGTH, LENGTH는 바이트 수입니다.
-- 예측: 8행 / 실제: 8행
SELECT product_name,
       CHAR_LENGTH(product_name) AS char_count,
       LENGTH(product_name) AS byte_count
FROM products
WHERE category = '디지털'
ORDER BY product_id;

-- 띄어쓰기 없이 찾기: 상품 이름의 공백을 지우고 비교합니다.
-- 예측: 1행 / 실제: 1행
SELECT product_id, product_name, price
FROM products
WHERE REPLACE(product_name, ' ', '') LIKE '%핸디청소기%';

-- 10% 할인가를 천 원 단위로: 반올림(ROUND)과 버림(TRUNCATE)
-- 예측: 8행 / 실제: 8행
SELECT product_name,
       price,
       ROUND(price * 0.9, -3) AS sale_round,
       TRUNCATE(price * 0.9, -3) AS sale_truncate
FROM products
WHERE category = '디지털'
ORDER BY product_id;

-- 날짜 꺼내고 계산하기

-- 주문 번호 500번마다 하나씩: 연·월·요일과 '연-월' 글자
-- 예측: 5행 / 실제: 5행
SELECT order_date,
       YEAR(order_date) AS order_year,
       MONTH(order_date) AS order_month,
       DAYNAME(order_date) AS day_name,
       DATE_FORMAT(order_date, '%Y-%m') AS order_ym
FROM orders
WHERE order_id IN (10001, 10500, 11000, 11500, 12000)
ORDER BY order_id;

-- 배송까지 걸린 날 수와 반품 기한(주문 뒤 7일, 이 책의 규칙)
-- 배송 전이면 delivered_date가 NULL이라 날 수도 NULL입니다.
-- 예측: 8행 / 실제: 8행
SELECT order_date,
       delivered_date,
       DATEDIFF(delivered_date, order_date) AS delivery_days,
       DATE_ADD(order_date, INTERVAL 7 DAY) AS return_deadline
FROM orders
WHERE order_date = '2026-11-27'
ORDER BY order_id
LIMIT 8;

-- 형 변환과 NULL 함수

-- 등급이 NULL이면 '미정'으로 보여 줍니다. 저장된 값은 그대로입니다.
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       name,
       grade,
       IFNULL(grade, '미정') AS grade_label
FROM customers
ORDER BY grade, customer_id
LIMIT 7;

-- COALESCE는 괄호 안에서 NULL이 아닌 첫 값을 돌려줍니다.
-- 예측: 8행 / 실제: 8행
SELECT order_id,
       coupon_code,
       COALESCE(coupon_code, '쿠폰 없음') AS coupon_label
FROM orders
WHERE order_date = '2026-11-27'
ORDER BY order_id
LIMIT 8;

-- 글자를 숫자·날짜로: 따옴표 안의 '12'는 글자입니다.
-- 예측: 1행 / 실제: 1행
SELECT '12' + 1 AS auto_cast,
       CAST('12' AS SIGNED) + 1 AS with_cast,
       CAST('2026-11-30' AS DATE) AS to_date;

-- 하늘의 미처리 민원: NULL 183 + 빈 문자열 38 = 221
-- NULLIF로 ''를 NULL로 바꾸면 조건 하나로 묶입니다.
USE civic;

-- 예측: 221행 / 실제: 221행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE NULLIF(processed_date, '') IS NULL
ORDER BY complaint_id;

-- CASE로 구간 나누기
USE shop;

-- 11월 30일 주문에 금액 구간 라벨을 붙입니다.
-- 예측: 9행 / 실제: 9행
SELECT order_id,
       total_amount,
       CASE
         WHEN total_amount < 30000 THEN '3만 원 미만'
         WHEN total_amount < 70000 THEN '3만~7만 원'
         ELSE '7만 원 이상'
       END AS amount_band
FROM orders
WHERE order_date = '2026-11-30'
ORDER BY order_id;

-- 경계값: 30000원과 70000원은 첫 WHEN에 걸릴까요?
-- 0이면 거짓이라 다음 WHEN으로 내려갑니다(Workbench 화면은 false).
-- 예측: 1행 / 실제: 1행
SELECT 30000 < 30000 AS first_when,
       70000 < 70000 AS second_when;

-- 단순형 CASE: 값 하나를 차례로 견줍니다.
-- 예측: 9행 / 실제: 9행
SELECT order_id,
       status,
       CASE status
         WHEN '완료' THEN '매출'
         ELSE '매출 아님'
       END AS sales_flag
FROM orders
WHERE order_date = '2026-11-30'
ORDER BY order_id;

-- 따라 풀기: 별빛농장 11월 접속에 날짜와 시간대 붙이기
USE game;

-- 도윤의 첫 쿼리. 1,000행이 넘어 상태 줄은 'OK, 1000 records
-- retrieved'이고 다음 쪽 버튼이 켜집니다. 몇 행인지는 4장에서 셉니다.
-- 예측: 11월 전부 / 화면: 1000 + 다음 쪽 / 실제: 4,045행
SELECT player_id, login_at
FROM logins
WHERE login_at BETWEEN '2026-11-01' AND '2026-11-30';

-- 같은 범위에서 가장 늦은 접속 5건. 11월 30일이 보이나요?
-- Workbench는 login_at 칸에 날짜만 보여 줍니다.
-- 시각은 DATE_FORMAT으로 글자로 바꾼 login_time에서 읽습니다.
-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time
FROM logins
WHERE login_at BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY login_at DESC
LIMIT 5;

-- 11월 30일 하루만 같은 방식으로 뽑으면?
-- '2026-11-30'은 그날 0시 0분 0초 한 점입니다.
-- 예측: 159행 / 실제: 0행
SELECT player_id, login_at
FROM logins
WHERE login_at BETWEEN '2026-11-30' AND '2026-11-30';

-- 이상~미만으로: 30일 0시 이상, 12월 1일 0시 미만
-- 예측: 159행 / 실제: 159행
SELECT player_id, login_at
FROM logins
WHERE login_at >= '2026-11-30'
  AND login_at < '2026-12-01';

-- 열을 DATE()로 감싸도 답은 같습니다(17장에서 느린 까닭을 봅니다).
-- 예측: 159행 / 실제: 159행
SELECT player_id, login_at
FROM logins
WHERE DATE(login_at) = '2026-11-30';

-- 11월 전체를 이상~미만으로. 가장 늦은 접속이 30일 밤입니다.
-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY login_at DESC
LIMIT 5;

-- 완성: 11월 접속 전부에 날짜와 시간대를 붙입니다.
-- 1,000행이 넘습니다. 몇 행인지, 날마다 몇 명인지는 4장에서 셉니다.
-- 예측: 4,045행보다 많음 / 화면: 1000 + 다음 쪽 / 실제: 4,204행
SELECT player_id,
       login_at,
       DATE(login_at) AS login_day,
       CASE
         WHEN HOUR(login_at) < 6 THEN '새벽'
         WHEN HOUR(login_at) < 18 THEN '낮'
         WHEN HOUR(login_at) < 22 THEN '저녁'
         ELSE '밤'
       END AS time_band
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
ORDER BY login_at;

-- 검산: 경계 시각 세 개. 10월 31일 23:59:59는 11월이 아닙니다.
-- 자정을 넘긴 접속은 접속한 시각(login_at)의 날짜로 봅니다.
-- 예측: 3행 / 실제: 3행
SELECT DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time,
       logout_at,
       DATE(login_at) AS login_day,
       CASE
         WHEN HOUR(login_at) < 6 THEN '새벽'
         WHEN HOUR(login_at) < 18 THEN '낮'
         WHEN HOUR(login_at) < 22 THEN '저녁'
         ELSE '밤'
       END AS time_band
FROM logins
WHERE login_at IN ('2026-10-31 23:59:59',
                   '2026-11-01 00:00:00',
                   '2026-11-30 23:59:59')
ORDER BY login_at;

-- 검산: 위 세 시각 가운데 11월 범위에 드는 것은 두 개입니다.
-- 예측: 2행 / 실제: 2행
SELECT login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time,
       logout_at
FROM logins
WHERE login_at IN ('2026-10-31 23:59:59',
                   '2026-11-01 00:00:00',
                   '2026-11-30 23:59:59')
  AND login_at >= '2026-11-01'
  AND login_at < '2026-12-01';
