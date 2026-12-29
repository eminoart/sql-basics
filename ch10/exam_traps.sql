-- 10장 시험 함정: Oracle에서 실행해 보기
-- 12장 '함정 이름표'와 같은 이름을 붙였습니다.

-- [ROLLUP 행 수] 인자 순서를 바꾸면 소계가 달라집니다.
-- (구, 연도)는 17행. (연도, 구)는 묶음 12 + 연도 소계 3 + 총계 1
-- 예측: 17행 / 실제: 16행
SELECT p.year,
       g.region_name AS gu_name,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY ROLLUP (p.year, g.region_name);

-- [CUBE 행 수] CUBE는 모든 조합이라 인자 순서와 상관없습니다.
-- 예측: 20행 / 실제: 20행
SELECT p.year,
       g.region_name AS gu_name,
       SUM(p.population) AS people
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE p.year >= 2024
GROUP BY CUBE (p.year, g.region_name);

-- [소계 NULL 구분] 결과에서 grade가 NULL인 줄은 둘입니다.
-- 등급 없는 묶음(GROUPING 0)과 합계 줄(GROUPING 1)
-- 예측: 1행 (1) / 실제: 1행 (2)
SELECT COUNT(*) AS null_rows
FROM (SELECT grade,
             COUNT(*) AS customer_count
      FROM customers
      GROUP BY ROLLUP (grade))
WHERE grade IS NULL;

-- [PRIOR 방향] PRIOR가 붙은 쪽이 부모 행입니다(바로 위 출력 행 아님).
-- PRIOR region_id = parent_id: 솔숲구에서 아래로(구 1 + 동 6)
-- 예측: 7행 / 실제: 7행
SELECT LEVEL AS step,
       region_name
FROM regions
START WITH region_id = 30
CONNECT BY PRIOR region_id = parent_id;

-- region_id = PRIOR parent_id: 솔숲구에서 위로(솔숲구, 푸른시)
-- 예측: 7행 / 실제: 2행
SELECT LEVEL AS step,
       region_name
FROM regions
START WITH region_id = 30
CONNECT BY region_id = PRIOR parent_id;

-- [CONNECT BY 가지치기] WHERE는 줄만 빼고, 아래 동은 남깁니다.
-- 예측: 22행 / 실제: 28행
SELECT LEVEL AS depth,
       region_name
FROM regions
WHERE region_name <> '솔숲구'
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id;

-- CONNECT BY에 둔 조건은 그 줄 아래 가지까지 자릅니다.
-- 예측: 28행 / 실제: 22행
SELECT LEVEL AS depth,
       region_name
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
       AND region_name <> '솔숲구';

-- [계층 정렬 덮어쓰기] ORDER BY는 위아래 순서를 덮어씁니다.
-- 첫 줄이 푸른시가 아니라 이름이 가장 앞선 동입니다.
-- 예측: 1행 (1, 푸른시) / 실제: 1행 (3, 갈대동)
SELECT LEVEL AS depth,
       region_name
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
ORDER BY region_name
FETCH FIRST 1 ROW ONLY;

-- ORDER SIBLINGS BY는 같은 부모 아래에서만 정렬합니다.
-- 예측: 1행 (1, 푸른시) / 실제: 1행 (1, 푸른시)
SELECT LEVEL AS depth,
       region_name
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
ORDER SIBLINGS BY region_name
FETCH FIRST 1 ROW ONLY;

-- [PIVOT 남은 열] PIVOT에 쓰지 않은 열은 모두 행을 나눕니다.
-- region_id가 남아 구 4행이 아니라 동 24행
-- 예측: 4행 / 실제: 24행
SELECT *
FROM (SELECT g.region_name AS gu_name,
             p.region_id,
             p.year,
             p.population
      FROM population p
      INNER JOIN regions d ON d.region_id = p.region_id
      INNER JOIN regions g ON g.region_id = d.parent_id)
PIVOT (SUM(population)
       FOR year IN (2024 AS y2024, 2025 AS y2025, 2026 AS y2026));

-- [UNPIVOT NULL 제외] 축소판에 없는 2023년 열은 모두 NULL입니다.
-- UNPIVOT은 NULL 줄을 빼요: 구 4 × 연도 4가 아니라 12
-- 예측: 16행 / 실제: 12행
WITH gu_year AS (
  SELECT *
  FROM (SELECT g.region_name AS gu_name,
               p.year,
               p.population
        FROM population p
        INNER JOIN regions d ON d.region_id = p.region_id
        INNER JOIN regions g ON g.region_id = d.parent_id)
  PIVOT (SUM(population)
         FOR year IN (2023 AS y2023, 2024 AS y2024,
                      2025 AS y2025, 2026 AS y2026))
)
SELECT gu_name, year, people
FROM gu_year
UNPIVOT (people
         FOR year IN (y2023 AS 2023, y2024 AS 2024,
                      y2025 AS 2025, y2026 AS 2026));

-- INCLUDE NULLS를 붙이면 NULL 줄도 남습니다.
-- 예측: 16행 / 실제: 16행
WITH gu_year AS (
  SELECT *
  FROM (SELECT g.region_name AS gu_name,
               p.year,
               p.population
        FROM population p
        INNER JOIN regions d ON d.region_id = p.region_id
        INNER JOIN regions g ON g.region_id = d.parent_id)
  PIVOT (SUM(population)
         FOR year IN (2023 AS y2023, 2024 AS y2024,
                      2025 AS y2025, 2026 AS y2026))
)
SELECT gu_name, year, people
FROM gu_year
UNPIVOT INCLUDE NULLS
        (people
         FOR year IN (y2023 AS 2023, y2024 AS 2024,
                      y2025 AS 2025, y2026 AS 2026));

-- [정규식 덩어리 세기] [0-9]는 숫자 하나, [0-9]+는 이어진 덩어리
-- 예측: 1행 (2, 2) / 실제: 1행 (5, 2)
SELECT REGEXP_COUNT('173-23', '[0-9]') AS digits,
       REGEXP_COUNT('173-23', '[0-9]+') AS chunks
FROM DUAL;
