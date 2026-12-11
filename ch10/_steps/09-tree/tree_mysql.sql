-- 10장 2절 시–구–동을 펼쳐 가는 중간 상태(MySQL)
USE civic;

-- 첫 SELECT만: 시 한 줄
-- 예측: 1행 / 실제: 1행 (1, 푸른시, 1, /푸른시)
SELECT region_id,
       region_name,
       1 AS depth,
       CAST(CONCAT('/', region_name) AS CHAR(200)) AS path
FROM regions
WHERE parent_id IS NULL;

-- 한 단계만 내려가기(depth < 2에서 멈춤): 시 1 + 구 4
-- 예측: 5행 / 실제: 5행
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
  WHERE t.depth < 2
)
SELECT depth,
       CONCAT(REPEAT(' ', 2 * (depth - 1)), region_name) AS name,
       path
FROM tree
ORDER BY path;
