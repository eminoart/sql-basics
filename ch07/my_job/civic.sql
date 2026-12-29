SET NAMES utf8mb4;
-- 7장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. 구별 민원 수와 순위
-- 민원은 동 번호로 적혀 있어 동의 parent_id로 구를 찾습니다.
-- 지역을 모르는 민원 269건은 빠집니다(6장: 2131건).
-- 예측: 4행 / 실제: 4행
WITH gu_counts AS (
    SELECT g.region_name AS gu_name,
           COUNT(*) AS complaint_count
    FROM complaints c
    INNER JOIN regions d ON d.region_id = c.region_id
    INNER JOIN regions g ON g.region_id = d.parent_id
    GROUP BY g.region_name
)
SELECT gu_name,
       complaint_count,
       RANK() OVER (ORDER BY complaint_count DESC) AS complaint_rank
FROM gu_counts
ORDER BY complaint_rank;

-- 문제 2. 2026년 동별 인구와 전년 대비 증감
-- 전년 값은 다섯 해 전체에서 LAG로 붙인 뒤, 바깥에서 2026년만 고릅니다.
-- 검산: 증감 합 = 460342 - 454440 = 5902
-- 예측: 24행 / 실제: 24행
WITH yearly AS (
    SELECT r.region_name,
           p.region_id,
           p.year,
           p.population,
           p.population - LAG(p.population) OVER (
               PARTITION BY p.region_id ORDER BY p.year
           ) AS population_change
    FROM population p
    INNER JOIN regions r ON r.region_id = p.region_id
)
SELECT region_name,
       population,
       population_change
FROM yearly
WHERE year = 2026
ORDER BY region_id;

-- 검산: 2026년 인구 합과 증감 합
-- 예측: 1행 / 실제: 1행 (460342, 5902)
WITH yearly AS (
    SELECT year,
           population,
           population - LAG(population) OVER (
               PARTITION BY region_id ORDER BY year
           ) AS population_change
    FROM population
)
SELECT SUM(population) AS total_population,
       SUM(population_change) AS total_change
FROM yearly
WHERE year = 2026;
