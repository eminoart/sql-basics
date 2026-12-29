-- 8장 Oracle 쪽: oracle_setup.sql을 넣은 뒤 위에서부터 실행합니다.
-- FreeSQL은 문장에 커서를 두고 Run Statement(Ctrl+Enter),
-- dbfiddle은 칸 하나에 문장 하나씩 넣습니다.
-- 축소판이라 숫자가 1부(MySQL 전체 판)와 다릅니다.

-- ■ 3절 첫 실행: 표 없이 계산하기

-- 예측: 1행 / 실제: 1행 (2)
SELECT 1 + 1 AS result FROM DUAL;

-- 26ai에서는 FROM DUAL을 빼도 됩니다. 시험 보기는 옛 버전 기준입니다.
-- 예측: 1행 / 실제: 1행 (2)
SELECT 1 + 1 AS result;

-- 넣은 데이터 확인: 새싹마켓 네 표
-- 예측: 4행 / 실제: 4행
SELECT 'products' AS table_name, COUNT(*) AS row_count
FROM products
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;

-- ■ 4절 Top-N·함수·날짜: 여는 장면의 '금액 상위 3건'
-- 오류 없이 3행이 나옵니다. 맞는 3건일까요?
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
WHERE ROWNUM <= 3
ORDER BY total_amount DESC;

-- 가장 큰 금액과 대 보기
-- 예측: 1행 / 실제: 1행 (159800)
SELECT MAX(total_amount) AS max_amount
FROM orders;

-- 고치기 1: 안쪽에서 먼저 정렬하고 바깥에서 ROWNUM
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM (
    SELECT order_id, total_amount
    FROM orders
    ORDER BY total_amount DESC
)
WHERE ROWNUM <= 3;

-- 고치기 2: FETCH FIRST (Oracle 12c부터, MySQL의 LIMIT 자리)
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
FETCH FIRST 3 ROWS ONLY;

-- MySQL 습관대로 LIMIT을 쓰면
-- 결과: 오류 ORA-03049
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
LIMIT 3;

-- 함수: MySQL 이름을 그대로 쓰면
-- 결과: 오류 ORA-00904
SELECT customer_id, IFNULL(grade, '미정') AS grade_label
FROM customers
WHERE grade IS NULL;

-- NVL은 IFNULL, NVL2는 값이 있을 때와 없을 때를 따로 정합니다.
-- 예측: 1행 / 실제: 1행 (30, 미정, 등급 없음)
SELECT customer_id,
       NVL(grade, '미정') AS grade_label,
       NVL2(grade, '등급 있음', '등급 없음') AS has_grade
FROM customers
WHERE grade IS NULL;

-- 글자 잇기는 ||, 값에 따라 바꾸기는 DECODE도 됩니다.
-- 예측: 1행 / 실제: 1행 (10001, 윤서경 / 경기, 매출)
SELECT o.order_id,
       c.name || ' / ' || c.city AS buyer,
       DECODE(o.status, '완료', '매출', '매출 아님') AS sales_flag
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_id = 10001;

-- 빈 문자열은 NULL입니다(MySQL은 0글자 값).
-- 예측: 1행 / 실제: 1행 (NULL, NULL, 없음)
SELECT CASE WHEN '' IS NULL THEN 'NULL' ELSE '값' END AS empty_is,
       LENGTH('') AS empty_length,
       NVL('', '없음') AS empty_nvl
FROM DUAL;

-- 날짜 조건에 글자를 쓰면 (MySQL은 '2026-11-01'이 됨)
-- 결과: 오류 ORA-01861
SELECT COUNT(*) AS order_count
FROM orders
WHERE order_date >= '2026-11-01';

-- 날짜 리터럴 DATE '…'로 쓰면 됩니다.
-- 예측: 1행 / 실제: 1행 (15)
SELECT COUNT(*) AS order_count
FROM orders
WHERE order_date >= DATE '2026-11-01';

-- DATE에는 시각이 들어 있습니다. 글자로 바꿔 보면 보입니다.
-- 예측: 1행 / 실제: 1행 (2026-11-13 09:51:41, 2026-11-13)
SELECT TO_CHAR(txn_at, 'YYYY-MM-DD HH24:MI:SS') AS full_time,
       TO_CHAR(txn_at, 'YYYY-MM-DD') AS day_only
FROM transactions
WHERE txn_id = 4435;

-- 그래서 '그날'을 = 로 세면 0건입니다(결과는 1행, 값 0).
-- 예측: 1행 / 실제: 1행 (0)
SELECT COUNT(*) AS txn_count
FROM transactions
WHERE txn_at = DATE '2026-11-13';

-- 범위로 찾습니다(3장과 같은 꼴).
-- 예측: 1행 / 실제: 1행 (2)
SELECT COUNT(*) AS txn_count
FROM transactions
WHERE txn_at >= DATE '2026-11-13'
  AND txn_at < DATE '2026-11-14';

-- ■ 5절 조인 표기: 옛 외부 조인 (+)
-- 정보가 없을 쪽(주문)에 붙입니다. LEFT JOIN과 같은 45행.
-- 예측: 1행 / 실제: 1행 (45)
SELECT COUNT(*) AS row_count
FROM customers c, orders o
WHERE c.customer_id = o.customer_id(+);

-- 주문 쪽 조건에도 (+)를 붙여야 LEFT JOIN … ON … AND와 같습니다.
-- 예측: 1행 / 실제: 1행 (43)
SELECT COUNT(*) AS row_count
FROM customers c, orders o
WHERE c.customer_id = o.customer_id(+)
  AND o.status(+) = '완료';

-- NATURAL JOIN: 이름이 같은 열 모두로 잇습니다.
-- branches와 accounts는 branch_id와 opened_date가 같은 이름입니다.
-- 예측: 1행 / 실제: 1행 (0)
SELECT COUNT(*) AS row_count
FROM branches
NATURAL JOIN accounts;

-- USING으로 이을 열을 하나만 정합니다.
-- 예측: 1행 / 실제: 1행 (14)
SELECT COUNT(*) AS row_count
FROM branches
INNER JOIN accounts USING (branch_id);
