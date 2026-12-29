-- 8장 시험 함정: Oracle에서 실행해 보기
-- 12장 '함정 이름표'와 같은 이름을 붙였습니다.

-- [ROWNUM 크다] ROWNUM은 1부터 매겨져 '1보다 큰' 행이 없습니다.
-- 예측: 42행 / 실제: 0행
SELECT order_id
FROM orders
WHERE ROWNUM > 1;

-- [(+) 빠뜨림] 주문 쪽 조건에 (+)가 없으면 짝 없는 고객이 빠집니다.
-- 예측: 43 / 실제: 1행 (35)
SELECT COUNT(*) AS row_count
FROM customers c, orders o
WHERE c.customer_id = o.customer_id(+)
  AND o.status = '완료';

-- [NVL2 순서] 값이 있으면 둘째, NULL이면 셋째 인자
-- 예측: 2행 / 실제: 2행
SELECT NVL2(grade, '등급 있음', '등급 없음') AS has_grade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY NVL2(grade, '등급 있음', '등급 없음')
ORDER BY has_grade;

-- [DECODE 기본값] 마지막 인자를 빼면 맞는 값이 없을 때 NULL
-- 예측: 1행 / 실제: 1행 (43, 37)
SELECT COUNT(*) AS all_orders,
       COUNT(DECODE(status, '완료', '매출')) AS sales_orders
FROM orders;

-- [USING 한정자] USING으로 이은 열에는 표 별칭을 붙이지 않습니다.
-- 결과: 오류 ORA-25154
SELECT b.branch_id, a.account_id
FROM branches b
INNER JOIN accounts a USING (branch_id);

-- [안 묶은 열] GROUP BY에 없는 열을 SELECT에 (4장과 같은 오류)
-- 결과: 오류 ORA-00979
SELECT status, order_date, COUNT(*) AS order_count
FROM orders
GROUP BY status;
