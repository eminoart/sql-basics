-- 10장 자주 하는 실수(MySQL): 재귀 WITH
USE civic;

-- RECURSIVE를 빠뜨리면 자기 이름(nums)을 표로 찾다가 없다고 합니다.
-- 결과: 오류 1146
WITH nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- 멈춤 조건(WHERE n < 23)을 빠뜨리면 1000번 돈 뒤 서버가 쿼리를 멈춥니다.
-- 한도는 cte_max_recursion_depth(기본 1000)입니다.
-- 결과: 오류 3636
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums
)
SELECT n
FROM nums;

-- 경로 열 너비는 첫 SELECT가 정합니다. 첫 줄 '시'(region_level 열,
-- 다섯 글자 열)에 이어 붙여 '시 > 구 > 동'(9자)이 되면 넘칩니다.
-- 결과: 오류 1406
WITH RECURSIVE tree (region_id, path) AS (
  SELECT region_id, region_level
  FROM regions
  WHERE parent_id IS NULL
  UNION ALL
  SELECT r.region_id, CONCAT(t.path, ' > ', r.region_level)
  FROM tree t
  INNER JOIN regions r ON r.parent_id = t.region_id
)
SELECT path
FROM tree;

-- 첫 SELECT에서 CAST로 넓혀 두면 됩니다.
-- 예측: 29행 / 실제: 29행
WITH RECURSIVE tree (region_id, path) AS (
  SELECT region_id, CAST(region_level AS CHAR(100))
  FROM regions
  WHERE parent_id IS NULL
  UNION ALL
  SELECT r.region_id, CONCAT(t.path, ' > ', r.region_level)
  FROM tree t
  INNER JOIN regions r ON r.parent_id = t.region_id
)
SELECT path
FROM tree;
