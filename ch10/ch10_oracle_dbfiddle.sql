-- 10장 Oracle 쪽 dbfiddle 칸 나눔 판(내용은 ch10_oracle.sql과 같음)
-- dbfiddle.uk에서 Oracle 26ai를 고르고, 먼저 8장
-- oracle_setup_dbfiddle.sql의 19칸을 넣습니다. 그다음 이 파일의
-- '-- ▼ 칸 N' 줄부터 다음 표시 앞까지를 칸 하나에 붙여 넣습니다.
-- 칸 모드는 기본값(SQL*Plus 모드 아님)입니다.

-- ▼ 칸 1
-- ■ 여는 장면: 셀프 조인을 두 번 이어 시–구–동 펼치기
-- 짝 0-1
-- 예측: 24행 / 실제: 24행
SELECT s.region_name AS si_name,
       g.region_name AS gu_name,
       d.region_name AS dong_name
FROM regions d
INNER JOIN regions g ON g.region_id = d.parent_id
INNER JOIN regions s ON s.region_id = g.parent_id
ORDER BY d.region_id;

-- ▼ 칸 2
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

-- ▼ 칸 3
-- ROLLUP: 묶음 12 + 구 소계 4 + 총계 1. MySQL과 글자까지 같습니다.
-- 정렬 결과는 다릅니다: Oracle은 소계·총계 줄이 뒤에 옵니다.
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

-- ▼ 칸 4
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

-- ▼ 칸 5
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

-- ▼ 칸 6
-- 검산 2: 원본을 한 번에 더한 총계. 검산 1과 같아야 합니다.
-- 짝 1-5
-- 예측: 1행 (1363768) / 실제: 1행 (1363768)
SELECT SUM(population) AS total
FROM population
WHERE year >= 2024;

-- ▼ 칸 7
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

-- ▼ 칸 8
-- 4장에서 미룬 '두 NULL': 등급이 NULL인 묶음과 합계 줄
-- 짝 1-7
-- 예측: 6행 / 실제: 6행
SELECT grade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY ROLLUP (grade)
ORDER BY GROUPING(grade), grade;

-- ▼ 칸 9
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

-- ▼ 칸 10
-- CUBE: 묶음 12 + 구 소계 4 + 연도 소계 3 + 총계 1
-- 짝 1-9
-- 예측: 20행 / 실제: 20행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY CUBE (g.region_name, p.year)
ORDER BY GROUPING(g.region_name), g.region_name,
         GROUPING(p.year), p.year;

-- ▼ 칸 11
-- GROUPING SETS: 고른 묶음만. 구 소계 4 + 연도 소계 3
-- 짝 1-10
-- 예측: 7행 / 실제: 7행
SELECT g.region_name AS gu_name,
       p.year,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY GROUPING SETS ((g.region_name), (p.year))
ORDER BY g.region_name, p.year;

-- ▼ 칸 12
-- ■ 2절 계층형 질의: 재귀 WITH와 CONNECT BY
-- 숫자 줄 0~23. MySQL과 다른 곳은 RECURSIVE 한 낱말뿐입니다.
-- 첫 SELECT만 실행하면 1행(0), 한 바퀴마다 앞 행 + 1을 한 행 더합니다.
-- n이 23이면 새 줄이 나오지 않아 멈춥니다.
-- 짝 2-1
-- 예측: 24행 / 실제: 24행
WITH nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- ▼ 칸 13
-- Oracle에서는 CONNECT BY로도 숫자 줄을 만듭니다.
-- 짝 2-1
-- 예측: 24행 / 실제: 24행
SELECT LEVEL - 1 AS n
FROM DUAL
CONNECT BY LEVEL <= 24;

-- ▼ 칸 14
-- 시–구–동을 위에서 아래로. 시(parent_id가 NULL)에서 시작해
-- 부모 줄(PRIOR 쪽)의 region_id를 parent_id로 가진 줄을 잇습니다.
-- 단계별 행 수: 시 1 → 구 4 → 동 24, 다음 단계는 0행이라 멈춥니다.
-- 짝 2-2
-- 예측: 29행 / 실제: 29행
SELECT LEVEL AS depth,
       LPAD(' ', 2 * (LEVEL - 1)) || region_name AS name,
       SYS_CONNECT_BY_PATH(region_name, '/') AS path
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
ORDER SIBLINGS BY region_name;

-- ▼ 칸 15
-- 단계(LEVEL)마다 몇 줄인지 셉니다.
-- 짝 2-3
-- 예측: 3행 / 실제: 3행
SELECT LEVEL AS depth,
       COUNT(*) AS region_count
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
GROUP BY LEVEL
ORDER BY depth;

-- ▼ 칸 16
-- PRIOR를 반대쪽에 두면 아래에서 위로: 옹달샘동 → 솔숲구 → 푸른시
-- 짝 2-4
-- 예측: 3행 / 실제: 3행
SELECT LEVEL AS step,
       region_name
FROM regions
START WITH region_id = 304
CONNECT BY region_id = PRIOR parent_id;

-- ▼ 칸 17
-- 자식이 없는 줄(잎)만: 동
-- 짝 2-5
-- 예측: 1행 (24) / 실제: 1행 (24)
SELECT COUNT(*) AS leaf_count
FROM regions
WHERE CONNECT_BY_ISLEAF = 1
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id;

-- ▼ 칸 18
-- ■ 3절 PIVOT·UNPIVOT
-- 연도를 열로. 안쪽 SELECT에 남긴 열(gu_name)이 행이 됩니다.
-- 짝 3-1
-- 예측: 4행 / 실제: 4행
SELECT *
FROM (SELECT g.region_name AS gu_name,
             p.year,
             p.population
      FROM population p
      INNER JOIN regions d ON d.region_id = p.region_id
      INNER JOIN regions g ON g.region_id = d.parent_id)
PIVOT (SUM(population)
       FOR year IN (2024 AS y2024, 2025 AS y2025, 2026 AS y2026))
ORDER BY gu_name;

-- ▼ 칸 19
-- UNPIVOT: 열로 펼친 것을 다시 세로로. 구 4 × 연도 3
-- 짝 3-2
-- 예측: 12행 / 실제: 12행
WITH gu_year AS (
  SELECT *
  FROM (SELECT g.region_name AS gu_name,
               p.year,
               p.population
        FROM population p
        INNER JOIN regions d ON d.region_id = p.region_id
        INNER JOIN regions g ON g.region_id = d.parent_id)
  PIVOT (SUM(population)
         FOR year IN (2024 AS y2024, 2025 AS y2025, 2026 AS y2026))
)
SELECT gu_name, year, people
FROM gu_year
UNPIVOT (people
         FOR year IN (y2024 AS 2024, y2025 AS 2025, y2026 AS 2026))
ORDER BY gu_name, year;

-- ▼ 칸 20
-- ■ 4절 정규 표현식
-- 제각각 적힌 민원 주소 다섯 줄(축소판 complaints에서 옮김)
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

-- ▼ 칸 21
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

-- ▼ 칸 22
-- REGEXP_COUNT는 Oracle에만 있습니다. 숫자 덩어리 수
-- 짝 4-3
-- 예측: 1행 (2) / 실제: 1행 (2)
SELECT REGEXP_COUNT('솔숲구 오솔길동 173-23', '[0-9]+') AS chunks
FROM DUAL;
