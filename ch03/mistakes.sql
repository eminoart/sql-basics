SET NAMES utf8mb4;
-- 3장 자주 하는 실수: 5번만 오류가 나고 나머지는 오류 없이 틀립니다.

-- 1. [오류 없이 틀림] 시각이 든 열에 날짜만 적은 BETWEEN
-- '2026-11-30'은 30일 0시 한 점이라 그날 낮 접속이 빠집니다.
USE game;

-- 예측: 159행 / 실제: 0행
SELECT player_id, login_at
FROM logins
WHERE login_at BETWEEN '2026-11-30' AND '2026-11-30';

-- 2. [오류 없이 틀림] CASE 조건 순서. 위에서부터 처음 참인
-- WHEN 하나만 써서, 8만 원 주문도 '3만~7만 원'이 됩니다.
USE shop;

-- 예측: 9행 / 실제: 9행
SELECT order_id,
       total_amount,
       CASE
         WHEN total_amount >= 30000 THEN '3만~7만 원'
         WHEN total_amount >= 70000 THEN '7만 원 이상'
         ELSE '3만 원 미만'
       END AS amount_band
FROM orders
WHERE order_date = '2026-11-30'
ORDER BY order_id;

-- 3. [오류 없이 틀림] CONCAT에 NULL이 하나라도 끼면 결과가 NULL
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       CONCAT(name, '(', grade, ')') AS name_grade
FROM customers
ORDER BY grade, customer_id
LIMIT 7;

-- 4. [오류 없이 틀림] MySQL에서 ||는 잇기가 아니라 OR입니다.
-- 글자를 숫자로 바꿔 견줘 0(Workbench 화면은 false)이 나오고
-- 경고가 붙습니다. 경고는 바로 이어 SHOW WARNINGS;로 확인합니다.
-- 예측: 3행 / 실제: 3행
SELECT customer_id,
       name || '님' AS greeting
FROM customers
ORDER BY customer_id
LIMIT 3;

-- 5. [오류] 함수 이름과 괄호 사이를 띄우면 다른 함수로 읽습니다.
-- 예측: 5행 / 결과: 오류 1630
SELECT customer_id,
       SUBSTRING (name, 1, 1) AS family_name
FROM customers
ORDER BY customer_id
LIMIT 5;

-- 6. [오류 없이 틀림] 분은 %i입니다. %m은 월이라 '시:월'이 됩니다.
USE game;

-- 예측: 5행 / 실제: 5행
SELECT login_at,
       DATE_FORMAT(login_at, '%H:%m') AS wrong_time,
       DATE_FORMAT(login_at, '%H:%i') AS right_time
FROM logins
WHERE login_at >= '2026-11-30'
  AND login_at < '2026-12-01'
ORDER BY login_at DESC
LIMIT 5;
