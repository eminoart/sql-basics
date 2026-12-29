-- 10장 MySQL 쪽: Workbench study 연결(1부와 같은 내 PC 전체 판)
-- 쿼리마다 예측을 먼저 적고 커서 문장 실행(Run Current Statement)합니다.
-- '짝 N-M'은 ch10_oracle.sql에서 같은 일을 하는 쿼리입니다.
-- 푸른시 인구는 Oracle 축소판에 맞춰 2024~2026년만 고릅니다.

-- ■ 여는 장면: 셀프 조인을 두 번 이어 시–구–동 펼치기
USE civic;

-- 짝 0-1
-- 예측: 24행 / 실제: 24행
SELECT s.region_name AS si_name,
       g.region_name AS gu_name,
       d.region_name AS dong_name
FROM regions d
INNER JOIN regions g ON g.region_id = d.parent_id
INNER JOIN regions s ON s.region_id = g.parent_id
ORDER BY d.region_id;

-- ■ 1절 소계와 총계: ROLLUP·GROUPING·CUBE·GROUPING SETS

-- 구·연도별 인구(소계 없이). 구 4 × 연도 3
-- 짝 1-1
-- 예측: 12행 / 실제: 12행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY g.region_name, p.year
ORDER BY g.region_name, p.year;

-- ROLLUP: 묶음 12 + 구 소계 4 + 총계 1. Oracle과 글자까지 같습니다.
-- 정렬 결과는 다릅니다: MySQL은 NULL이 앞이라 총계가 맨 위입니다.
-- 짝 1-2
-- 예측: 17행 / 실제: 17행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY ROLLUP (g.region_name, p.year)
ORDER BY g.region_name, p.year;

-- 4장에서 본 WITH ROLLUP 표기도 같은 결과입니다(Oracle에는 없음).
-- 짝 1-2
-- 예측: 17행 / 실제: 17행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY g.region_name, p.year WITH ROLLUP
ORDER BY g.region_name, p.year;

-- GROUPING: 소계·총계가 만든 NULL이면 1, 아니면 0
-- 정렬에도 GROUPING을 쓰면 두 DB의 줄 순서가 같아집니다.
-- 짝 1-3
-- 예측: 17행 / 실제: 17행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people,
       GROUPING(g.region_name) AS g_gu,
       GROUPING(p.year) AS g_year
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY ROLLUP (g.region_name, p.year)
ORDER BY GROUPING(g.region_name), g.region_name,
         GROUPING(p.year), p.year;

-- 검산 1: 구 소계 줄(g_gu 0, g_year 1)만 더합니다.
-- 짝 1-4
-- 예측: 1행 (1363768) / 실제: 1행 (1363768)
WITH gu_rollup AS (
  SELECT g.region_name AS gu_name,
         p.year,
         SUM(p.population) AS people,
         GROUPING(g.region_name) AS g_gu,
         GROUPING(p.year) AS g_year
  FROM population p
  INNER JOIN regions d ON d.region_id = p.region_id
  INNER JOIN regions g ON g.region_id = d.parent_id
  WHERE p.year >= 2024
  GROUP BY ROLLUP (g.region_name, p.year)
)
SELECT SUM(people) AS subtotal_sum
FROM gu_rollup
WHERE g_gu = 0
  AND g_year = 1;

-- 검산 2: 원본을 한 번에 더한 총계. 검산 1과 같아야 합니다.
-- 짝 1-5
-- 예측: 1행 (1363768) / 실제: 1행 (1363768)
SELECT SUM(population) AS total
FROM population
WHERE year >= 2024;

-- 결과를 통째로 더하면 묶음·소계·총계가 겹쳐 세 배가 됩니다.
-- 짝 1-6
-- 예측: 1행 (1363768) / 실제: 1행 (4091304)
WITH gu_rollup AS (
  SELECT g.region_name AS gu_name,
         p.year,
         SUM(p.population) AS people
  FROM population p
  INNER JOIN regions d ON d.region_id = p.region_id
  INNER JOIN regions g ON g.region_id = d.parent_id
  WHERE p.year >= 2024
  GROUP BY ROLLUP (g.region_name, p.year)
)
SELECT SUM(people) AS all_rows_sum
FROM gu_rollup;

-- 4장에서 미룬 '두 NULL': 등급이 NULL인 묶음과 합계 줄
USE shop;

-- 짝 1-7
-- 예측: 6행 / 실제: 6행
SELECT grade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY ROLLUP (grade)
ORDER BY GROUPING(grade), grade;

-- GROUPING으로 두 NULL을 가려 이름을 붙입니다.
-- 짝 1-8
-- 예측: 6행 / 실제: 6행
SELECT CASE WHEN GROUPING(grade) = 1 THEN '합계'
            WHEN grade IS NULL THEN '등급 없음'
            ELSE grade
       END AS grade_label,
       COUNT(*) AS customer_count
FROM customers
GROUP BY ROLLUP (grade)
ORDER BY GROUPING(grade), grade;

-- CUBE는 문법은 읽지만 HeatWave(보조 엔진) 전용이라 내 PC는 3889입니다.
USE civic;

-- 결과: 오류 3889
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY CUBE (g.region_name, p.year);

-- CUBE = ROLLUP 결과 + 연도 소계. UNION ALL로 이어 붙입니다.
-- 짝 1-9
-- 예측: 20행 / 실제: 20행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY ROLLUP (g.region_name, p.year)
UNION ALL
SELECT NULL,
       p.year,
       SUM(p.population)
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY p.year
ORDER BY gu_name, year;

-- GROUPING SETS는 8.4가 모르는 문법이라 1064(문법 오류)입니다.
-- 결과: 오류 1064
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY GROUPING SETS ((g.region_name), (p.year));

-- 고른 묶음마다 SELECT 하나씩 UNION ALL. 구 소계 4 + 연도 소계 3
-- 짝 1-10
-- 예측: 7행 / 실제: 7행
SELECT g.region_name AS gu_name,
       NULL AS year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY g.region_name
UNION ALL
SELECT NULL,
       p.year,
       SUM(p.population)
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY p.year
ORDER BY gu_name, year;

-- ■ 2절 계층형 질의: 재귀 WITH와 CONNECT BY

-- 숫자 줄 0~23. 재귀 WITH에는 RECURSIVE를 붙입니다.
-- 첫 SELECT만 실행하면 1행(0), 한 바퀴마다 앞 행 + 1을 한 행 더합니다.
-- n이 23이면 새 줄이 나오지 않아 멈춥니다.
-- 짝 2-1
-- 예측: 24행 / 실제: 24행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- 시–구–동을 위에서 아래로. 시(parent_id가 NULL)에서 시작해
-- 앞 단계 줄(부모)의 region_id를 parent_id로 가진 줄을 이어 붙입니다.
-- 단계별 행 수: 시 1 → 구 4 → 동 24, 다음 단계는 0행이라 멈춥니다.
-- depth(단계)와 path(경로)는 직접 만듭니다.
-- path 열 너비는 첫 SELECT가 정해서 CAST로 넓혀 둡니다.
-- 짝 2-2
-- 예측: 29행 / 실제: 29행
WITH RECURSIVE tree (region_id, region_name, depth, path) AS (
  SELECT region_id,
         region_name,
         1,
         CAST(CONCAT('/', region_name) AS CHAR(200))
  FROM regions
  WHERE parent_id IS NULL
  UNION ALL
  SELECT r.region_id,
         r.region_name,
         t.depth + 1,
         CONCAT(t.path, '/', r.region_name)
  FROM tree t
  INNER JOIN regions r ON r.parent_id = t.region_id
)
SELECT depth,
       CONCAT(REPEAT(' ', 2 * (depth - 1)), region_name) AS name,
       path
FROM tree
ORDER BY path;

-- 단계(depth)마다 몇 줄인지 셉니다.
-- 짝 2-3
-- 예측: 3행 / 실제: 3행
WITH RECURSIVE tree (region_id, depth) AS (
  SELECT region_id, 1
  FROM regions
  WHERE parent_id IS NULL
  UNION ALL
  SELECT r.region_id, t.depth + 1
  FROM tree t
  INNER JOIN regions r ON r.parent_id = t.region_id
)
SELECT depth,
       COUNT(*) AS region_count
FROM tree
GROUP BY depth
ORDER BY depth;

-- 잇는 방향을 바꾸면 아래에서 위로: 옹달샘동 → 솔숲구 → 푸른시
-- 짝 2-4
-- 예측: 3행 / 실제: 3행
WITH RECURSIVE up (region_id, region_name, parent_id, step) AS (
  SELECT region_id, region_name, parent_id, 1
  FROM regions
  WHERE region_id = 304
  UNION ALL
  SELECT r.region_id, r.region_name, r.parent_id, u.step + 1
  FROM up u
  INNER JOIN regions r ON r.region_id = u.parent_id
)
SELECT step,
       region_name
FROM up
ORDER BY step;

-- 자식이 없는 줄(잎)만: 동
-- 짝 2-5
-- 예측: 1행 (24) / 실제: 1행 (24)
SELECT COUNT(*) AS leaf_count
FROM regions r
WHERE NOT EXISTS (SELECT 1
                  FROM regions c
                  WHERE c.parent_id = r.region_id);

-- ■ 3절 PIVOT·UNPIVOT

-- 연도를 열로. 4장 조건부 집계 그대로입니다.
-- 짝 3-1
-- 예측: 4행 / 실제: 4행
SELECT g.region_name AS gu_name,
       SUM(CASE WHEN p.year = 2024 THEN p.population ELSE 0 END)
         AS y2024,
       SUM(CASE WHEN p.year = 2025 THEN p.population ELSE 0 END)
         AS y2025,
       SUM(CASE WHEN p.year = 2026 THEN p.population ELSE 0 END)
         AS y2026
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
GROUP BY g.region_name
ORDER BY gu_name;

-- 다시 세로로: 열마다 SELECT 하나씩 UNION ALL. 구 4 × 연도 3
-- 짝 3-2
-- 예측: 12행 / 실제: 12행
WITH gu_year AS (
  SELECT g.region_name AS gu_name,
         SUM(CASE WHEN p.year = 2024 THEN p.population ELSE 0 END)
           AS y2024,
         SUM(CASE WHEN p.year = 2025 THEN p.population ELSE 0 END)
           AS y2025,
         SUM(CASE WHEN p.year = 2026 THEN p.population ELSE 0 END)
           AS y2026
  FROM population p
  INNER JOIN regions d ON d.region_id = p.region_id
  INNER JOIN regions g ON g.region_id = d.parent_id
  GROUP BY g.region_name
)
SELECT gu_name, 2024 AS year, y2024 AS people FROM gu_year
UNION ALL
SELECT gu_name, 2025, y2025 FROM gu_year
UNION ALL
SELECT gu_name, 2026, y2026 FROM gu_year
ORDER BY gu_name, year;

-- ■ 4절 정규 표현식

-- 제각각 적힌 민원 주소 다섯 줄(Oracle 쪽과 같은 글자)
-- 번지(숫자-숫자)를 꺼내고, 이어진 공백을 하나로 줄입니다.
-- 짝 4-1
-- 예측: 5행 / 실제: 5행
WITH addr (complaint_id, address) AS (
  SELECT 2188, '솔숲구 오솔길동 173-23' FROM DUAL UNION ALL
  SELECT 2189, '푸른시 바람구 돌개 278-3' FROM DUAL UNION ALL
  SELECT 2190, '푸른시햇빛구달빛동' FROM DUAL UNION ALL
  SELECT 2192, '산새동 51-8' FROM DUAL UNION ALL
  SELECT 2204, ' 바람구  바람개비동' FROM DUAL
)
SELECT complaint_id,
       REGEXP_SUBSTR(address, '[0-9]+-[0-9]+') AS lot_no,
       REGEXP_REPLACE(TRIM(address), ' {2,}', ' ') AS clean_address
FROM addr
ORDER BY complaint_id;

-- 번지로 끝나는 주소만 셉니다.
-- 짝 4-2
-- 예측: 1행 (3) / 실제: 1행 (3)
WITH addr (complaint_id, address) AS (
  SELECT 2188, '솔숲구 오솔길동 173-23' FROM DUAL UNION ALL
  SELECT 2189, '푸른시 바람구 돌개 278-3' FROM DUAL UNION ALL
  SELECT 2190, '푸른시햇빛구달빛동' FROM DUAL UNION ALL
  SELECT 2192, '산새동 51-8' FROM DUAL UNION ALL
  SELECT 2204, ' 바람구  바람개비동' FROM DUAL
)
SELECT COUNT(*) AS lot_count
FROM addr
WHERE REGEXP_LIKE(address, '[0-9]+-[0-9]+$');

-- 같은 조건을 민원 2,400건 전체에(내 PC 전체 판에만 있는 표)
-- 예측: 1행 / 실제: 1행 (1740)
SELECT COUNT(*) AS lot_count
FROM complaints
WHERE REGEXP_LIKE(address, '[0-9]+-[0-9]+$');

-- REGEXP_COUNT는 MySQL 8.4에 없습니다.
-- 짝 4-3
-- 결과: 오류 1305
SELECT REGEXP_COUNT('솔숲구 오솔길동 173-23', '[0-9]+') AS chunks;
