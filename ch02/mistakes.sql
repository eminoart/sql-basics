SET NAMES utf8mb4;
-- 2장 자주 하는 실수: 5번만 오류가 나고 나머지는 오류 없이 틀립니다.
USE shop;

-- 1. [오류 없이 틀림] = NULL 은 늘 '모름'이라 아무 행도 안 남습니다.
-- 예측: 5행 / 실제: 0행
SELECT customer_id, name, grade
FROM customers
WHERE grade = NULL;

-- 2. [오류 없이 틀림] <> 'VIP' 는 등급이 NULL인 5명을 빠뜨립니다.
-- 예측: 188행 / 실제: 183행
SELECT customer_id, name, grade
FROM customers
WHERE grade <> 'VIP';

-- 3. [오류 없이 틀림] 괄호를 빠뜨림. AND가 OR보다 먼저 묶여
-- '취소 전부' 또는 '환불이면서 카드'로 읽힙니다.
-- 예측: 106행 / 실제: 173행
SELECT order_id, status, pay_method, total_amount
FROM orders
WHERE status = '취소' OR status = '환불' AND pay_method = '카드';

-- 4. [오류 없이 틀림] 작은따옴표 별칭은 글자 상수라 정렬이 안 됩니다.
-- 순서는 보장되지 않습니다(지금은 우연히 주문 번호 순).
-- 예측: 5행 / 실제: 5행
SELECT order_id, total_amount AS '금액'
FROM orders
ORDER BY '금액' DESC
LIMIT 5;

-- 5. [오류] 문자 값에 따옴표를 빠뜨리면 열 이름으로 읽습니다.
-- 예측: 1,803행 / 결과: 오류 1054
SELECT order_id, status
FROM orders
WHERE status = 완료;

-- 6. [오류 없이 틀림] 큰따옴표 별칭도 MySQL에서는 글자 값이라
-- 정렬이 안 됩니다(지금은 우연히 주문 번호 순). 별칭은 따옴표 없이.
-- 예측: 5행 / 실제: 5행
SELECT order_id, total_amount AS "금액"
FROM orders
ORDER BY "금액" DESC
LIMIT 5;
