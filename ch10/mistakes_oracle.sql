-- 10장 자주 하는 실수(Oracle): MySQL 표기를 그대로 옮길 때

-- MySQL의 WITH RECURSIVE를 그대로 넣으면 오류입니다.
-- 결과: 오류 ORA-02000
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- Oracle 재귀 WITH는 이름 뒤 열 목록 (n)이 꼭 있어야 합니다.
-- 결과: 오류 ORA-32039
WITH nums AS (
  SELECT 0 AS n
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- MySQL의 WITH ROLLUP 표기는 Oracle에 없습니다. ROLLUP (…)으로 씁니다.
-- 결과: 오류 ORA-03048
SELECT grade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY grade WITH ROLLUP;
